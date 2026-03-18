import 'food_item.dart';
import 'recipe_step.dart';

class Recipe {
  final String id;
  final String name;
  final String description;
  final int prepTime;
  final int servings;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;
  final Nutrients totalNutrients;
  final List<String> tags;
  final DateTime createdAt;

  Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.prepTime,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.totalNutrients,
    required this.tags,
    required this.createdAt,
  });

  factory Recipe.fromMap(Map<String, dynamic> map, String id) {
    return Recipe(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      prepTime: map['prepTime'] ?? 0,
      servings: map['servings'] ?? 1,
      ingredients: (map['ingredients'] as List<dynamic>? ?? [])
          .map((i) => RecipeIngredient.fromMap(
              (i as Map).cast<String, dynamic>()))
          .toList(),
      steps: (map['steps'] as List<dynamic>? ?? [])
          .map((s) => RecipeStep.fromMap((s as Map).cast<String, dynamic>()))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order)),
      totalNutrients: Nutrients.fromMap(
          (map['totalNutrients'] as Map?)?.cast<String, dynamic>() ?? {}),
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: _parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'prepTime': prepTime,
      'servings': servings,
      'ingredients': ingredients.map((i) => i.toMap()).toList(),
      'steps': steps.map((s) => s.toMap()).toList(),
      'totalNutrients': totalNutrients.toMap(),
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
  }
}

class RecipeIngredient {
  final String foodName;
  final double quantity;
  final String unit;

  RecipeIngredient({
    required this.foodName,
    required this.quantity,
    required this.unit,
  });

  factory RecipeIngredient.fromMap(Map<String, dynamic> map) {
    return RecipeIngredient(
      foodName: map['foodName'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'g',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'foodName': foodName,
      'quantity': quantity,
      'unit': unit,
    };
  }
}
