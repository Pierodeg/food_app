import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/recipe.dart';

class RecipeRepository {
  final String _userId;
  final _uuid = const Uuid();

  RecipeRepository(this._userId);

  Box<String> get _box => Hive.box<String>('recipes_$_userId');

  List<Recipe> _getItems() {
    return _box.keys
        .map((key) {
          final json = _box.get(key as String);
          if (json == null) return null;
          final map = jsonDecode(json) as Map<String, dynamic>;
          return Recipe.fromMap(map, key);
        })
        .whereType<Recipe>()
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Stream<List<Recipe>> watchRecipes() async* {
    yield _getItems();
    await for (final _ in _box.watch()) {
      yield _getItems();
    }
  }

  Future<void> addRecipe(Recipe recipe) async {
    final id = _uuid.v4();
    final newRecipe = Recipe(
      id: id,
      name: recipe.name,
      description: recipe.description,
      prepTime: recipe.prepTime,
      servings: recipe.servings,
      ingredients: recipe.ingredients,
      steps: recipe.steps,
      totalNutrients: recipe.totalNutrients,
      tags: recipe.tags,
      createdAt: recipe.createdAt,
    );
    await _box.put(id, jsonEncode(newRecipe.toMap()));
  }

  Future<void> updateRecipe(Recipe recipe) async {
    await _box.put(recipe.id, jsonEncode(recipe.toMap()));
  }

  Future<void> deleteRecipe(String id) async {
    await _box.delete(id);
  }
}
