import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/meal_plan.dart';
import '../models/shopping_item.dart';
import 'shopping_repository.dart';

class MealPlanRepository {
  final String _userId;
  final ShoppingRepository _shoppingRepository;
  final _uuid = const Uuid();

  MealPlanRepository(this._userId, this._shoppingRepository);

  Box<String> get _box => Hive.box<String>('meal_plan_$_userId');

  MealPlan? _fromJson(String? json, String weekId) {
    if (json == null) return null;
    final map = jsonDecode(json) as Map<String, dynamic>;
    return MealPlan.fromMap(map, weekId);
  }

  Stream<MealPlan?> watchMealPlan(String weekId) async* {
    yield _fromJson(_box.get(weekId), weekId);
    await for (final event in _box.watch(key: weekId)) {
      yield _fromJson(event.value as String?, weekId);
    }
  }

  Future<void> saveMealPlan(MealPlan plan) async {
    await _box.put(plan.id, jsonEncode(plan.toMap()));
  }

  Future<void> addMeal(String weekId, String dayKey, Meal meal,
      [DateTime? weekDate]) async {
    final json = _box.get(weekId);

    if (json == null) {
      final ref = weekDate ?? DateTime.now();
      final weekStart = ref.subtract(Duration(days: ref.weekday - 1));
      final weekEnd = weekStart.add(const Duration(days: 6));

      final newPlan = MealPlan(
        id: weekId,
        weekStart: weekStart,
        weekEnd: weekEnd,
        days: {dayKey: DayPlan(meals: [meal])},
      );
      await _box.put(weekId, jsonEncode(newPlan.toMap()));
      return;
    }

    final plan = MealPlan.fromMap(jsonDecode(json) as Map<String, dynamic>, weekId);
    final updatedDays = Map<String, DayPlan>.from(plan.days);
    final currentDay = updatedDays[dayKey] ?? DayPlan(meals: []);

    final existingIdx = currentDay.meals.indexWhere((m) => m.type == meal.type);

    List<Meal> updatedMeals;
    if (existingIdx >= 0) {
      final existing = currentDay.meals[existingIdx];
      final updatedMeal = Meal(
        id: existing.id,
        type: existing.type,
        items: [...existing.items, ...meal.items],
      );
      updatedMeals = List.from(currentDay.meals);
      updatedMeals[existingIdx] = updatedMeal;
    } else {
      updatedMeals = [...currentDay.meals, meal];
    }

    updatedDays[dayKey] = DayPlan(meals: updatedMeals);
    final updatedPlan = MealPlan(
      id: plan.id,
      weekStart: plan.weekStart,
      weekEnd: plan.weekEnd,
      days: updatedDays,
    );
    await _box.put(weekId, jsonEncode(updatedPlan.toMap()));
  }

  Future<void> removeMeal(String weekId, String dayKey, String mealId) async {
    final json = _box.get(weekId);
    if (json == null) return;

    final plan = MealPlan.fromMap(jsonDecode(json) as Map<String, dynamic>, weekId);
    final updatedDays = Map<String, DayPlan>.from(plan.days);
    final currentDay = updatedDays[dayKey];
    if (currentDay == null) return;

    final updatedMeals = currentDay.meals.where((m) => m.id != mealId).toList();
    updatedDays[dayKey] = DayPlan(meals: updatedMeals);

    final updatedPlan = MealPlan(
      id: plan.id,
      weekStart: plan.weekStart,
      weekEnd: plan.weekEnd,
      days: updatedDays,
    );
    await _box.put(weekId, jsonEncode(updatedPlan.toMap()));
  }

  Future<void> exportMissingToShoppingList(
    MealPlan plan,
    List<String> pantryFoodNames,
  ) async {
    for (final dayEntry in plan.days.entries) {
      for (final meal in dayEntry.value.meals) {
        for (final item in meal.items) {
          final alreadyInPantry = pantryFoodNames.any(
            (name) => name.toLowerCase() == item.name.toLowerCase(),
          );

          if (!alreadyInPantry) {
            final shoppingItem = ShoppingItem(
              id: _uuid.v4(),
              name: item.name,
              quantity: item.quantity,
              unit: item.unit,
              category: 'Altro',
              checked: false,
              source: 'mealPlan',
              addedAt: DateTime.now(),
            );
            await _shoppingRepository.addItem(shoppingItem);
          }
        }
      }
    }
  }
}
