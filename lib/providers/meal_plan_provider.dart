import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/meal_plan.dart';
import '../data/repositories/meal_plan_repository.dart';
import 'auth_provider.dart';
import 'shopping_provider.dart';
import 'pantry_provider.dart';

// Provider del MealPlanRepository (Hive)
final mealPlanRepositoryProvider = Provider<MealPlanRepository>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) {
    return MealPlanRepository('__invalid__', ref.watch(shoppingRepositoryProvider));
  }
  ref.watch(userHiveBoxesProvider);
  return MealPlanRepository(userId, ref.watch(shoppingRepositoryProvider));
});

// Settimana corrente selezionata
final selectedWeekProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

// Stream piano nutrizionale settimana corrente
final mealPlanProvider = StreamProvider<MealPlan?>((ref) {
  final repository = ref.watch(mealPlanRepositoryProvider);
  final selectedWeek = ref.watch(selectedWeekProvider);
  final weekId = MealPlan.weekId(selectedWeek);
  return repository.watchMealPlan(weekId);
});

// Provider per azioni piano nutrizionale
final mealPlanActionsProvider = Provider<MealPlanActions>((ref) {
  return MealPlanActions(
    ref.watch(mealPlanRepositoryProvider),
    ref,
  );
});

class MealPlanActions {
  final MealPlanRepository _repository;
  final Ref _ref;

  MealPlanActions(this._repository, this._ref);

  Future<void> addMeal(String dayKey, Meal meal) async {
    final selectedWeek = _ref.read(selectedWeekProvider);
    final weekId = MealPlan.weekId(selectedWeek);
    await _repository.addMeal(weekId, dayKey, meal, selectedWeek);
  }

  Future<void> removeMeal(String dayKey, String mealId) async {
    final selectedWeek = _ref.read(selectedWeekProvider);
    final weekId = MealPlan.weekId(selectedWeek);
    await _repository.removeMeal(weekId, dayKey, mealId);
  }

  Future<void> exportToShoppingList(MealPlan plan) async {
    final pantry = _ref.read(pantryProvider).value ?? [];
    final pantryNames = pantry.map((f) => f.name.toLowerCase()).toList();
    await _repository.exportMissingToShoppingList(plan, pantryNames);
  }
}
