import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/food_item.dart';

class PantryRepository {
  final String _userId;
  final _uuid = const Uuid();

  PantryRepository(this._userId);

  Box<String> get _box => Hive.box<String>('pantry_$_userId');

  List<FoodItem> _getItems() {
    return _box.keys
        .map((key) {
          final json = _box.get(key as String);
          if (json == null) return null;
          final map = jsonDecode(json) as Map<String, dynamic>;
          return FoodItem.fromMap(map, key);
        })
        .whereType<FoodItem>()
        .toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
  }

  Stream<List<FoodItem>> watchPantry() async* {
    yield _getItems();
    await for (final _ in _box.watch()) {
      yield _getItems();
    }
  }

  Future<List<FoodItem>> getPantryItems() async => _getItems();

  double _toGrams(double quantity, String unit) {
    switch (unit.toLowerCase()) {
      case 'kg':
        return quantity * 1000;
      case 'l':
        return quantity * 1000;
      default:
        return quantity;
    }
  }

  Future<void> addFoodItem(FoodItem item) async {
    final existing = _getItems().where(
      (e) => e.name.toLowerCase().trim() == item.name.toLowerCase().trim(),
    );

    if (existing.isNotEmpty) {
      final dup = existing.first;
      final existingGrams = _toGrams(dup.quantity, dup.unit);
      final newGrams = _toGrams(item.quantity, item.unit);
      final totalGrams = existingGrams + newGrams;

      double finalQty;
      if (dup.unit == 'kg' || dup.unit == 'l') {
        finalQty = totalGrams / 1000;
      } else {
        finalQty = totalGrams;
      }

      await updateFoodQuantity(dup.id, finalQty);
    } else {
      final id = _uuid.v4();
      final newItem = FoodItem(
        id: id,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        category: item.category,
        nutrients: item.nutrients,
        barcode: item.barcode,
        expiryDate: item.expiryDate,
        addedAt: item.addedAt,
      );
      await _box.put(id, jsonEncode(newItem.toMap()));
    }
  }

  Future<void> updateFoodItem(FoodItem item) async {
    await _box.put(item.id, jsonEncode(item.toMap()));
  }

  Future<void> updateFoodQuantity(String id, double quantity) async {
    final json = _box.get(id);
    if (json == null) return;
    final map = jsonDecode(json) as Map<String, dynamic>;
    map['quantity'] = quantity;
    await _box.put(id, jsonEncode(map));
  }

  Future<void> deleteFoodItem(String id) async {
    await _box.delete(id);
  }

  List<FoodItem> getSuggestions(FoodItem item, List<FoodItem> pantry) {
    const pairings = {
      'Carne': ['Verdure', 'Cereali', 'Spezie'],
      'Verdure': ['Carne', 'Legumi', 'Formaggi'],
      'Formaggi': ['Verdure', 'Frutta', 'Cereali'],
      'Legumi': ['Verdure', 'Cereali', 'Spezie'],
      'Cereali': ['Carne', 'Verdure', 'Legumi'],
      'Frutta': ['Formaggi', 'Latticini'],
      'Pesce': ['Verdure', 'Cereali', 'Spezie'],
    };

    final compatibleCategories = pairings[item.category] ?? [];
    return pantry
        .where(
          (f) => f.id != item.id && compatibleCategories.contains(f.category),
        )
        .toList();
  }
}
