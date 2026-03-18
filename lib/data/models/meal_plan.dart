import 'food_item.dart';
import '../../core/constants/app_icons.dart';

class MealPlan {
  final String id;
  final DateTime weekStart;
  final DateTime weekEnd;
  final Map<String, DayPlan> days;

  MealPlan({
    required this.id,
    required this.weekStart,
    required this.weekEnd,
    required this.days,
  });

  factory MealPlan.fromMap(Map<String, dynamic> map, String id) {
    final daysMap = map['days'] as Map? ?? {};
    return MealPlan(
      id: id,
      weekStart: _parseDate(map['weekStart']),
      weekEnd: _parseDate(map['weekEnd']),
      days: daysMap.map(
        (key, value) => MapEntry(
          key.toString(),
          DayPlan.fromMap((value as Map).cast<String, dynamic>()),
        ),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weekStart': weekStart.toIso8601String(),
      'weekEnd': weekEnd.toIso8601String(),
      'days': days.map((key, value) => MapEntry(key, value.toMap())),
    };
  }

  // Genera ID settimana (es. "2026-W10")
  static String weekId(DateTime date) {
    final weekNumber = _weekNumber(date);
    return '${date.year}-W${weekNumber.toString().padLeft(2, '0')}';
  }

  static int _weekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final diff = date.difference(startOfYear).inDays;
    return ((diff + startOfYear.weekday - 1) / 7).ceil();
  }

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
  }
}

class DayPlan {
  final List<Meal> meals;

  DayPlan({required this.meals});

  factory DayPlan.fromMap(Map<String, dynamic> map) {
    final mealsData = map['meals'] as List<dynamic>? ?? [];
    return DayPlan(
      meals: mealsData
          .map((m) => Meal.fromMap((m as Map).cast<String, dynamic>()))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'meals': meals.map((m) => m.toMap()).toList(),
    };
  }

  // Totale nutrizionale del giorno
  Nutrients get totalNutrients {
    double calories = 0, proteins = 0, carbs = 0, fats = 0, fiber = 0;
    for (final meal in meals) {
      calories += meal.totalNutrients.calories;
      proteins += meal.totalNutrients.proteins;
      carbs += meal.totalNutrients.carbs;
      fats += meal.totalNutrients.fats;
      fiber += meal.totalNutrients.fiber;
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

class Meal {
  final String id;
  final MealType type;
  final List<MealItem> items;

  Meal({
    required this.id,
    required this.type,
    required this.items,
  });

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id'] ?? '',
      type: MealType.fromString(map['type'] ?? 'lunch'),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((i) => MealItem.fromMap((i as Map).cast<String, dynamic>()))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.value,
      'items': items.map((i) => i.toMap()).toList(),
    };
  }

  Nutrients get totalNutrients {
    double calories = 0, proteins = 0, carbs = 0, fats = 0, fiber = 0;
    for (final item in items) {
      calories += item.nutrients.calories;
      proteins += item.nutrients.proteins;
      carbs += item.nutrients.carbs;
      fats += item.nutrients.fats;
      fiber += item.nutrients.fiber;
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

class MealItem {
  final String id;
  final MealItemType type;
  final String name;
  final double quantity;
  final String unit;
  final Nutrients nutrients;
  final String? foodId;
  final String? recipeId;

  MealItem({
    required this.id,
    required this.type,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.nutrients,
    this.foodId,
    this.recipeId,
  });

  factory MealItem.fromMap(Map<String, dynamic> map) {
    return MealItem(
      id: map['id'] ?? '',
      type: MealItemType.fromString(map['type'] ?? 'food'),
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'g',
      nutrients: Nutrients.fromMap(
          (map['nutrients'] as Map?)?.cast<String, dynamic>() ?? {}),
      foodId: map['foodId'],
      recipeId: map['recipeId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.value,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'nutrients': nutrients.toMap(),
      'foodId': foodId,
      'recipeId': recipeId,
    };
  }
}

// Tipi di pasto
enum MealType {
  breakfast('breakfast', 'Colazione', AppIcons.colazione),
  morningSnack('morning_snack', 'Spuntino mattina', AppIcons.spuntinoMattina),
  lunch('lunch', 'Pranzo', AppIcons.pranzo),
  afternoonSnack(
      'afternoon_snack', 'Spuntino pomeriggio', AppIcons.spuntinoPomeriggio),
  dinner('dinner', 'Cena', AppIcons.cena);

  final String value;
  final String label;
  final String icon;

  const MealType(this.value, this.label, this.icon);

  static MealType fromString(String value) {
    return MealType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MealType.lunch,
    );
  }
}

// Tipo di elemento nel pasto
enum MealItemType {
  food('food'),
  recipe('recipe');

  final String value;
  const MealItemType(this.value);

  static MealItemType fromString(String value) {
    return MealItemType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MealItemType.food,
    );
  }
}
