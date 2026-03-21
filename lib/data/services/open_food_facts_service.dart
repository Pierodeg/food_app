// ignore_for_file: curly_braces_in_flow_control_structures

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';
import 'expiry_database.dart';
import 'inran_database.dart';
import 'usda_service.dart';

class OpenFoodFactsService {
  static const String _baseUrl = 'https://world.openfoodfacts.org';

  // Cerca per barcode — invariato
  Future<FoodItem?> searchByBarcode(String barcode) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/v0/product/$barcode.json?lc=it'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1) {
          return _mapToFoodItem(data['product']);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Cerca per nome — gerarchia: INRAN → USDA → Open Food Facts
  Future<List<FoodItem>> searchByName(String name) async {
    final unit = ExpiryDatabase.getSuggestedUnit(name);
    final category = ExpiryDatabase.getSuggestedCategory(name);
    final expiry = ExpiryDatabase.getExpiryDate(name, category);

    // 1. Cerca nel database INRAN locale (istantaneo, offline)
    final inranNutrients = InranDatabase.getNutrients(name);
    if (inranNutrients != null) {
      return [
        FoodItem(
          id: 'inran_${name.toLowerCase().replaceAll(' ', '_')}',
          name: name,
          quantity: 100,
          unit: unit,
          category: category,
          nutrients: inranNutrients,
          expiryDate: expiry,
          addedAt: DateTime.now(),
        ),
      ];
    }

    // 2. Cerca su USDA tramite dizionario italiano→inglese
    try {
      final usdaService = USDAService();
      final usdaNutrients = await usdaService.searchNutrients(name);
      if (usdaNutrients != null &&
          usdaNutrients.calories > 0) {
        return [
          FoodItem(
            id: 'usda_${name.toLowerCase().replaceAll(' ', '_')}',
            name: name,
            quantity: 100,
            unit: unit,
            category: category,
            nutrients: usdaNutrients,
            expiryDate: expiry,
            addedAt: DateTime.now(),
          ),
        ];
      }
    } catch (_) {}

    // 3. Fallback Open Food Facts (prodotti confezionati)
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/cgi/search.pl?search_terms=${Uri.encodeComponent(name)}&json=true&page_size=10&lc=it&cc=it&sort_by=unique_scans_n',
        ),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final products = data['products'] as List<dynamic>? ?? [];
        final results = products
            .map((p) => _mapToFoodItem(p))
            .whereType<FoodItem>()
            .where((f) => f.name.length > 2 && f.nutrients.calories > 0)
            .toList();
        if (results.isNotEmpty) return results;
      }
    } catch (_) {}

    return [];
  }

  FoodItem? _mapToFoodItem(Map<String, dynamic> product) {
    try {
      final nutriments = product['nutriments'] ?? {};
      final name = product['product_name_it'] ??
          product['product_name'] ??
          product['generic_name_it'] ??
          product['generic_name'] ??
          '';

      if (name.toString().trim().isEmpty) return null;

      final categoriesIt =
          product['categories_hierarchy'] as List<dynamic>?;
      String category = 'Altro';
      if (categoriesIt != null && categoriesIt.isNotEmpty) {
        category = _mapCategory(categoriesIt.last.toString());
      }

      // Parsa la quantità del packaging (es. "500 g", "1 kg", "250 ml")
      double parsedQuantity = 100;
      String parsedUnit = 'g';
      final quantityStr = product['quantity']?.toString();
      if (quantityStr != null && quantityStr.isNotEmpty) {
        final qRegex = RegExp(
            r'(\d+(?:[.,]\d+)?)\s*(g|kg|ml|l|cl)',
            caseSensitive: false);
        final qMatch = qRegex.firstMatch(quantityStr);
        if (qMatch != null) {
          parsedQuantity =
              double.tryParse(qMatch.group(1)!.replaceAll(',', '.')) ?? 100;
          parsedUnit = qMatch.group(2)!.toLowerCase();
          if (parsedUnit == 'cl') {
            parsedQuantity *= 10;
            parsedUnit = 'ml';
          }
        }
      }

      return FoodItem(
        id: '',
        name: name.toString().trim(),
        quantity: parsedQuantity,
        unit: parsedUnit,
        category: category,
        nutrients: Nutrients(
          calories: (nutriments['energy-kcal_100g'] ?? 0).toDouble(),
          proteins: (nutriments['proteins_100g'] ?? 0).toDouble(),
          carbs: (nutriments['carbohydrates_100g'] ?? 0).toDouble(),
          fats: (nutriments['fat_100g'] ?? 0).toDouble(),
          fiber: (nutriments['fiber_100g'] ?? 0).toDouble(),
        ),
        barcode: product['code'],
        addedAt: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  String _mapCategory(String tag) {
    final t = tag.toLowerCase();
    if (t.contains('meat') || t.contains('carne') ||
        t.contains('beef') || t.contains('pork') ||
        t.contains('chicken')) return 'Carne';
    if (t.contains('fish') || t.contains('pesce') ||
        t.contains('seafood')) return 'Pesce';
    if (t.contains('vegetable') || t.contains('verdura')) return 'Verdure';
    if (t.contains('fruit') || t.contains('frutta')) return 'Frutta';
    if (t.contains('cereal') || t.contains('pasta') ||
        t.contains('bread') || t.contains('pane') ||
        t.contains('riso')) return 'Cereali';
    if (t.contains('dairy') || t.contains('latte') ||
        t.contains('cheese') || t.contains('yogurt')) return 'Latticini';
    if (t.contains('legume') || t.contains('bean') ||
        t.contains('fagioli')) return 'Legumi';
    if (t.contains('spice') || t.contains('spezie')) return 'Spezie';
    return 'Altro';
  }
}