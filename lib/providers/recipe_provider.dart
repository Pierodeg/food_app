import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/food_item.dart';
import '../data/models/recipe.dart';
import '../data/repositories/recipe_repository.dart';
import 'auth_provider.dart';

// Provider del RecipeRepository (Hive)
final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) return RecipeRepository('__invalid__');
  ref.watch(userHiveBoxesProvider);
  return RecipeRepository(userId);
});

// Stream provider lista ricette in tempo reale
final recipesProvider = StreamProvider<List<Recipe>>((ref) {
  final repository = ref.watch(recipeRepositoryProvider);
  return repository.watchRecipes();
});

// Provider per azioni sulle ricette
final recipeActionsProvider = Provider<RecipeActions>((ref) {
  return RecipeActions(ref.watch(recipeRepositoryProvider));
});

class RecipeActions {
  final RecipeRepository _repository;

  RecipeActions(this._repository);

  Future<void> addRecipe(Recipe recipe) => _repository.addRecipe(recipe);
  Future<void> updateRecipe(Recipe recipe) => _repository.updateRecipe(recipe);
  Future<void> deleteRecipe(String id) => _repository.deleteRecipe(id);

  Nutrients calculateTotalNutrients(
      List<RecipeIngredient> ingredients, List<FoodItem> pantry) {
    double calories = 0, proteins = 0, carbs = 0, fats = 0, fiber = 0;

    for (final ingredient in ingredients) {
      final food = pantry.firstWhere(
        (f) => f.name.toLowerCase() == ingredient.foodName.toLowerCase(),
        orElse: () => FoodItem(
          id: '',
          name: ingredient.foodName,
          quantity: 0,
          unit: ingredient.unit,
          category: 'Altro',
          nutrients:
              Nutrients(calories: 0, proteins: 0, carbs: 0, fats: 0, fiber: 0),
          addedAt: DateTime.now(),
        ),
      );

      final ratio = ingredient.quantity / 100;
      calories += food.nutrients.calories * ratio;
      proteins += food.nutrients.proteins * ratio;
      carbs += food.nutrients.carbs * ratio;
      fats += food.nutrients.fats * ratio;
      fiber += food.nutrients.fiber * ratio;
    }

    return Nutrients(
      calories: double.parse(calories.toStringAsFixed(1)),
      proteins: double.parse(proteins.toStringAsFixed(1)),
      carbs: double.parse(carbs.toStringAsFixed(1)),
      fats: double.parse(fats.toStringAsFixed(1)),
      fiber: double.parse(fiber.toStringAsFixed(1)),
    );
  }
}
