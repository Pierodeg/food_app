import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/meal_plan.dart';
import '../data/models/meal_slot.dart';
import '../data/repositories/meal_plan_repository.dart';
import 'auth_provider.dart';
import 'recipe_provider.dart';
import 'shopping_provider.dart';
import 'pantry_provider.dart';

// Provider del MealPlanRepository (Hive)
final mealPlanRepositoryProvider = Provider<MealPlanRepository>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) {
    return MealPlanRepository(
        '__invalid__', ref.watch(shoppingRepositoryProvider));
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

// Stream template
final templateMealPlanProvider = StreamProvider<MealPlan?>((ref) {
  final repository = ref.watch(mealPlanRepositoryProvider);
  return repository.watchTemplate();
});

// Provider per azioni piano nutrizionale
final mealPlanActionsProvider = Provider<MealPlanActions>((ref) {
  return MealPlanActions(ref.watch(mealPlanRepositoryProvider), ref);
});

// ── Template mode ───────────────────────────────────────────

class TemplateModeNotifier extends StateNotifier<bool> {
  final MealPlanRepository _repository;

  TemplateModeNotifier(this._repository) : super(false) {
    _tryLoad();
  }

  void _tryLoad() {
    try {
      state = _repository.loadTemplateModeSync();
    } catch (_) {}
  }

  Future<void> toggle(String weekId) async {
    if (!state) {
      // Attivazione: salva la settimana corrente come template
      try {
        await _repository.saveAsTemplate(weekId);
      } catch (_) {}
    }
    state = !state;
    try {
      await _repository.saveTemplateMode(state);
    } catch (_) {}
  }

  Future<void> deactivate() async {
    state = false;
    try {
      await _repository.saveTemplateMode(false);
    } catch (_) {}
  }
}

final templateModeProvider =
    StateNotifierProvider<TemplateModeNotifier, bool>((ref) {
  return TemplateModeNotifier(ref.watch(mealPlanRepositoryProvider));
});

// ── Slot pasto ──────────────────────────────────────────────

class MealSlotsNotifier extends StateNotifier<List<MealSlot>> {
  final MealPlanRepository _repository;

  MealSlotsNotifier(this._repository) : super(kDefaultMealSlots) {
    _tryLoad();
  }

  void _tryLoad() {
    try {
      final slots = _repository.loadSlotsSync();
      if (slots != null) state = slots;
    } catch (_) {}
  }

  Future<void> save(List<MealSlot> slots) async {
    state = slots;
    try {
      await _repository.saveSlots(slots);
    } catch (_) {}
  }
}

final mealSlotsProvider =
    StateNotifierProvider<MealSlotsNotifier, List<MealSlot>>((ref) {
  return MealSlotsNotifier(ref.watch(mealPlanRepositoryProvider));
});

// ── Azioni ──────────────────────────────────────────────────

class MealPlanActions {
  final MealPlanRepository _repository;
  final Ref _ref;

  MealPlanActions(this._repository, this._ref);

  Future<void> addMeal(String dayKey, Meal meal) async {
    final selectedWeek = _ref.read(selectedWeekProvider);
    final weekId = MealPlan.weekId(selectedWeek);
    final templateActive = _ref.read(templateModeProvider);
    if (templateActive) {
      await _repository.copyTemplateToWeekIfEmpty(weekId, selectedWeek);
    }
    await _repository.addMeal(weekId, dayKey, meal, selectedWeek);
  }

  Future<void> removeMeal(String dayKey, String mealId) async {
    final selectedWeek = _ref.read(selectedWeekProvider);
    final weekId = MealPlan.weekId(selectedWeek);
    final templateActive = _ref.read(templateModeProvider);
    if (templateActive) {
      await _repository.copyTemplateToWeekIfEmpty(weekId, selectedWeek);
    }
    await _repository.removeMeal(weekId, dayKey, mealId);
  }

  Future<void> exportToShoppingList(MealPlan plan, String dayKey) async {
    final pantry = _ref.read(pantryProvider).value ?? [];
    final recipes = _ref.read(recipesProvider).value ?? [];
    final recipeMap = {for (final r in recipes) r.id: r.ingredients};
    await _repository.exportMissingToShoppingList(
        plan, dayKey, pantry, recipeMap);
  }
}
