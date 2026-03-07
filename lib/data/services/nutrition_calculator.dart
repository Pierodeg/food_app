import '../models/food_item.dart';
import '../models/recipe.dart';
import 'inran_database.dart';

class NutritionCalculator {
  /// Calcola i valori nutrizionali totali di una lista di ingredienti
  /// usando il database INRAN. I valori INRAN sono per 100g.
  static Nutrients calculate(List<RecipeIngredient> ingredients) {
    double calories = 0, proteins = 0, carbs = 0, fats = 0, fiber = 0;

    for (final ingredient in ingredients) {
      final nutrients = InranDatabase.getNutrients(ingredient.foodName);
      if (nutrients == null) continue;

      final ratio = ingredient.quantity / 100;
      calories += nutrients.calories * ratio;
      proteins += nutrients.proteins * ratio;
      carbs += nutrients.carbs * ratio;
      fats += nutrients.fats * ratio;
      fiber += nutrients.fiber * ratio;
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