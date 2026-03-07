import 'package:uuid/uuid.dart';
import '../models/meal_plan.dart';
import '../models/shopping_item.dart';
import '../services/firebase_service.dart';
import 'shopping_repository.dart';

class MealPlanRepository {
  final FirebaseService _firebaseService;
  final ShoppingRepository _shoppingRepository;
  final _uuid = const Uuid();

  MealPlanRepository(this._firebaseService, this._shoppingRepository);

  // Stream piano nutrizionale per settimana
  Stream<MealPlan?> watchMealPlan(String weekId) {
    return _firebaseService
        .userCollection('mealPlans')
        .doc(weekId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return null;
          return MealPlan.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        });
  }

  // Crea o aggiorna piano settimanale
  Future<void> saveMealPlan(MealPlan plan) async {
    await _firebaseService
        .userCollection('mealPlans')
        .doc(plan.id)
        .set(plan.toMap());
  }

  // Aggiungi pasto a un giorno
  Future<void> addMeal(String weekId, String dayKey, Meal meal) async {
    final docRef = _firebaseService.userCollection('mealPlans').doc(weekId);

    final doc = await docRef.get();

    if (!doc.exists) {
      // Crea il piano settimanale se non esiste
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final weekEnd = weekStart.add(const Duration(days: 6));

      await docRef.set({
        'weekStart': weekStart,
        'weekEnd': weekEnd,
        'days': {
          dayKey: {
            'meals': [meal.toMap()],
          },
        },
      });
      return;
    }

    final plan = MealPlan.fromMap(doc.data() as Map<String, dynamic>, weekId);

    final updatedDays = Map<String, DayPlan>.from(plan.days);
    final currentDay = updatedDays[dayKey] ?? DayPlan(meals: []);

    // Cerca se esiste già un pasto dello stesso tipo
    final existingMealIndex = currentDay.meals.indexWhere(
      (m) => m.type == meal.type,
    );

    List<Meal> updatedMeals;

    if (existingMealIndex >= 0) {
      // Aggiunge l'item al pasto esistente
      final existingMeal = currentDay.meals[existingMealIndex];
      final updatedItems = [...existingMeal.items, ...meal.items];
      final updatedMeal = Meal(
        id: existingMeal.id,
        type: existingMeal.type,
        items: updatedItems,
      );
      updatedMeals = List.from(currentDay.meals);
      updatedMeals[existingMealIndex] = updatedMeal;
    } else {
      // Crea nuovo pasto
      updatedMeals = [...currentDay.meals, meal];
    }

    updatedDays[dayKey] = DayPlan(meals: updatedMeals);

    await docRef.update({
      'days': updatedDays.map((k, v) => MapEntry(k, v.toMap())),
    });
  }

  // Rimuovi pasto
  Future<void> removeMeal(String weekId, String dayKey, String mealId) async {
    final doc =
        await _firebaseService.userCollection('mealPlans').doc(weekId).get();

    if (!doc.exists) return;

    final plan = MealPlan.fromMap(doc.data() as Map<String, dynamic>, weekId);

    final updatedDays = Map<String, DayPlan>.from(plan.days);
    final currentDay = updatedDays[dayKey];
    if (currentDay == null) return;

    final updatedMeals = currentDay.meals.where((m) => m.id != mealId).toList();
    updatedDays[dayKey] = DayPlan(meals: updatedMeals);

    await _firebaseService.userCollection('mealPlans').doc(weekId).update({
      'days': updatedDays.map((k, v) => MapEntry(k, v.toMap())),
    });
  }

  // Esporta ingredienti mancanti alla lista spesa
  Future<void> exportMissingToShoppingList(
    MealPlan plan,
    List<String> pantryFoodNames,
  ) async {
    for (final dayEntry in plan.days.entries) {
      for (final meal in dayEntry.value.meals) {
        for (final item in meal.items) {
          // Controlla se è già in dispensa (confronto case-insensitive)
          final alreadyInPantry = pantryFoodNames.any(
            (name) => name.toLowerCase() == item.name.toLowerCase(),
          );

          // Aggiunge alla spesa SOLO se non è già in dispensa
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
