import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';
import 'italian_food_dictionary.dart';

class USDAService {
  static const String _baseUrl =
      'https://api.nal.usda.gov/fdc/v1';

  String get _apiKey => dotenv.env['USDA_API_KEY'] ?? '';

  /// Cerca nutrienti per nome italiano
  Future<Nutrients?> searchNutrients(String italianName) async {
    try {
      // Traduce in inglese
      final englishQuery = ItalianFoodDictionary.translate(italianName);

      final uri = Uri.parse('$_baseUrl/foods/search').replace(
        queryParameters: {
          'query': englishQuery,
          'api_key': _apiKey,
          'pageSize': '5',
          'dataType': 'Foundation,SR Legacy', // Solo alimenti base
        },
      );

      final response = await http.get(uri);
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      final foods = data['foods'] as List?;
      if (foods == null || foods.isEmpty) return null;

      // Prendi il primo risultato
      final food = foods.first;
      final nutrients = food['foodNutrients'] as List?;
      if (nutrients == null) return null;

      return _parseNutrients(nutrients);
    } catch (e) {
      return null;
    }
  }

  Nutrients _parseNutrients(List nutrients) {
    double calories = 0;
    double proteins = 0;
    double carbs = 0;
    double fats = 0;
    double fiber = 0;

    for (final n in nutrients) {
      final id = n['nutrientId'] as int?;
      final value = (n['value'] as num?)?.toDouble() ?? 0;

      switch (id) {
        case 1008: calories = value; break; // Energy kcal
        case 2047: calories = value; break; // Energy kcal (alternativo)
        case 1003: proteins = value; break; // Protein
        case 1005: carbs = value;    break; // Carbohydrate
        case 1004: fats = value;     break; // Total fat
        case 1079: fiber = value;    break; // Fiber
      }
    }

    // Se calorie ancora 0, calcola da macros
    if (calories == 0) {
      calories = (proteins * 4) + (carbs * 4) + (fats * 9);
    }

    return Nutrients(
      calories: calories,
      proteins: proteins,
      carbs: carbs,
      fats: fats,
      fiber: fiber,
    );
  }
}