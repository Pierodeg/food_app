import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/food_item.dart';
import '../models/meal_plan.dart';
import '../models/meal_slot.dart';
import '../models/recipe.dart';
import '../models/shopping_item.dart';
import '../services/expiry_database.dart';
import 'shopping_repository.dart';

class MealPlanRepository {
  final String _userId;
  final ShoppingRepository _shoppingRepository;
  final _uuid = const Uuid();

  static const _templateKey = '__template__';
  static const _templateActiveKey = '__template_active__';
  static const _slotsKey = '__slots__';

  MealPlanRepository(this._userId, this._shoppingRepository);

  Box<String> get _box => Hive.box<String>('meal_plan_$_userId');

  MealPlan? _fromJson(String? json, String weekId) {
    if (json == null) return null;
    final map = jsonDecode(json) as Map<String, dynamic>;
    return MealPlan.fromMap(map, weekId);
  }

  // ── Settimana corrente ──────────────────────────────────────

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

    final plan =
        MealPlan.fromMap(jsonDecode(json) as Map<String, dynamic>, weekId);
    final updatedDays = Map<String, DayPlan>.from(plan.days);
    final currentDay = updatedDays[dayKey] ?? DayPlan(meals: []);

    final existingIdx =
        currentDay.meals.indexWhere((m) => m.type == meal.type);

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

  Future<void> removeMeal(
      String weekId, String dayKey, String mealId) async {
    final json = _box.get(weekId);
    if (json == null) return;

    final plan =
        MealPlan.fromMap(jsonDecode(json) as Map<String, dynamic>, weekId);
    final updatedDays = Map<String, DayPlan>.from(plan.days);
    final currentDay = updatedDays[dayKey];
    if (currentDay == null) return;

    final updatedMeals =
        currentDay.meals.where((m) => m.id != mealId).toList();
    updatedDays[dayKey] = DayPlan(meals: updatedMeals);

    final updatedPlan = MealPlan(
      id: plan.id,
      weekStart: plan.weekStart,
      weekEnd: plan.weekEnd,
      days: updatedDays,
    );
    await _box.put(weekId, jsonEncode(updatedPlan.toMap()));
  }

  // ── Template ────────────────────────────────────────────────

  Stream<MealPlan?> watchTemplate() async* {
    yield _fromJson(_box.get(_templateKey), _templateKey);
    await for (final event in _box.watch(key: _templateKey)) {
      yield _fromJson(event.value as String?, _templateKey);
    }
  }

  Future<void> saveAsTemplate(String weekId) async {
    final json = _box.get(weekId);
    if (json != null) {
      await _box.put(_templateKey, json);
    }
  }

  /// Copia il template nella settimana corrente se la settimana è vuota.
  Future<void> copyTemplateToWeekIfEmpty(
      String weekId, DateTime weekDate) async {
    if (_box.get(weekId) != null) return;
    final templateJson = _box.get(_templateKey);
    if (templateJson == null) return;

    final templatePlan = MealPlan.fromMap(
      jsonDecode(templateJson) as Map<String, dynamic>,
      weekId,
    );

    final weekStart = weekDate.subtract(Duration(days: weekDate.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));

    final weekPlan = MealPlan(
      id: weekId,
      weekStart: weekStart,
      weekEnd: weekEnd,
      days: templatePlan.days,
    );
    await _box.put(weekId, jsonEncode(weekPlan.toMap()));
  }

  bool loadTemplateModeSync() {
    try {
      return _box.get(_templateActiveKey) == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> saveTemplateMode(bool active) async {
    await _box.put(_templateActiveKey, active.toString());
  }

  // ── Slot settings ───────────────────────────────────────────

  List<MealSlot>? loadSlotsSync() {
    try {
      final json = _box.get(_slotsKey);
      if (json == null) return null;
      final list = jsonDecode(json) as List<dynamic>;
      return list
          .map((e) => MealSlot.fromMap((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSlots(List<MealSlot> slots) async {
    await _box.put(
        _slotsKey, jsonEncode(slots.map((s) => s.toMap()).toList()));
  }

  // ── Esportazione lista spesa ────────────────────────────────

  Future<void> exportMissingToShoppingList(
    MealPlan plan,
    String dayKey,
    List<FoodItem> pantry,
    Map<String, List<RecipeIngredient>> recipeMap,
  ) async {
    // Mappa nome→quantità in dispensa (solo per calcolare il deficit)
    final pantryQuantity = <String, double>{};
    for (final f in pantry) {
      pantryQuantity[f.name.toLowerCase()] = f.quantity;
    }

    Future<void> maybeAdd(
        String name, double needed, String unit) async {
      final key = name.toLowerCase();
      final available = pantryQuantity[key] ?? 0;
      final deficit = needed - available;
      if (deficit > 0) {
        final category = ExpiryDatabase.getSuggestedCategory(name);
        await _shoppingRepository.addItem(ShoppingItem(
          id: _uuid.v4(),
          name: name,
          quantity: deficit,
          unit: unit,
          category: category,
          checked: false,
          source: 'mealPlan',
          addedAt: DateTime.now(),
        ));
      }
    }

    // Esporta solo il giorno selezionato
    final dayPlan = plan.days[dayKey];
    if (dayPlan == null) return;

    for (final meal in dayPlan.meals) {
      for (final item in meal.items) {
        if (item.type == MealItemType.recipe && item.recipeId != null) {
          final ingredients = recipeMap[item.recipeId] ?? [];
          for (final ingredient in ingredients) {
            await maybeAdd(
                ingredient.foodName, ingredient.quantity, ingredient.unit);
          }
        } else {
          await maybeAdd(item.name, item.quantity, item.unit);
        }
      }
    }
  }
}
