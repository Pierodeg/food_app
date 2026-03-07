import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/data/services/inran_database.dart';
import '../data/models/food_item.dart';
import '../data/repositories/pantry_repository.dart';
// ignore: unused_import
import '../data/services/firebase_service.dart';
import '../data/services/open_food_facts_service.dart';
import '../data/services/notification_service.dart';
import 'auth_provider.dart';

// Provider del PantryRepository
final pantryRepositoryProvider = Provider<PantryRepository>((ref) {
  return PantryRepository(ref.watch(firebaseServiceProvider));
});

// Provider OpenFoodFacts
final openFoodFactsServiceProvider = Provider<OpenFoodFactsService>((ref) {
  return OpenFoodFactsService();
});

// Stream provider lista alimenti in tempo reale
final pantryProvider = StreamProvider<List<FoodItem>>((ref) {
  final repository = ref.watch(pantryRepositoryProvider);
  return repository.watchPantry();
});

// Provider ricerca alimenti
final foodSearchProvider =
    StateNotifierProvider<FoodSearchNotifier, AsyncValue<List<FoodItem>>>(
      (ref) => FoodSearchNotifier(ref.watch(openFoodFactsServiceProvider)),
    );

// Provider per azioni sulla dispensa
final pantryActionsProvider = Provider<PantryActions>((ref) {
  return PantryActions(ref.watch(pantryRepositoryProvider));
});

class PantryActions {
  final PantryRepository _repository;

  PantryActions(this._repository);

  Future<void> addFood(FoodItem item) async {
    // Cerca duplicato per nome (case insensitive)
    final existing = await _repository.getPantryItems();
    final duplicate =
        existing
            .where(
              (e) =>
                  e.name.toLowerCase().trim() == item.name.toLowerCase().trim(),
            )
            .firstOrNull;

    if (duplicate != null) {
      // Somma quantità normalizzando le unità
      final mergedQuantity = _mergeQuantity(
        duplicate.quantity,
        duplicate.unit,
        item.quantity,
        item.unit,
      );
      await _repository.updateFoodQuantity(duplicate.id, mergedQuantity);
    } else {
      await _repository.addFoodItem(item);
    }
    await _refreshDailySummary();
  }

  double _mergeQuantity(double qty1, String unit1, double qty2, String unit2) {
    // Stessa unità → somma diretta
    if (unit1 == unit2) return qty1 + qty2;
    // kg ↔ g
    if (unit1 == 'kg' && unit2 == 'g') return qty1 + qty2 / 1000;
    if (unit1 == 'g' && unit2 == 'kg') return qty1 + qty2 * 1000;
    // l ↔ ml
    if (unit1 == 'l' && unit2 == 'ml') return qty1 + qty2 / 1000;
    if (unit1 == 'ml' && unit2 == 'l') return qty1 + qty2 * 1000;
    // Unità incompatibili → somma diretta
    return qty1 + qty2;
  }

  Future<void> updateFood(FoodItem item) => _repository.updateFoodItem(item);

  Future<void> deleteFood(String id) async {
    await _repository.deleteFoodItem(id);
    // Aggiorna notifica riassuntiva dopo eliminazione
    await _refreshDailySummary();
  }

  Future<void> updateFoodQuantity(String id, double quantity) =>
      _repository.updateFoodQuantity(id, quantity);

  List<FoodItem> getSuggestions(FoodItem item, List<FoodItem> pantry) =>
      _repository.getSuggestions(item, pantry);

  // Rilegge la dispensa aggiornata e rischedula la notifica
  Future<void> _refreshDailySummary() async {
    try {
      final items = await _repository.getPantryItems();
      await NotificationService.scheduleDailySummary(items);
    } catch (_) {
      // Silenzioso — le notifiche non sono critiche
    }
  }
}

class FoodSearchNotifier extends StateNotifier<AsyncValue<List<FoodItem>>> {
  final OpenFoodFactsService _service;

  FoodSearchNotifier(this._service) : super(const AsyncValue.data([]));

  Future<void> searchLocalOnly(String query) async {
    try {
      final results = InranDatabase.searchByName(query);
      state = AsyncValue.data(results);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> searchByName(String query) async {
    state = const AsyncValue.loading();
    try {
      final results = await _service.searchByName(query);
      state = AsyncValue.data(results);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> searchByBarcode(String barcode) async {
    state = const AsyncValue.loading();
    try {
      final result = await _service.searchByBarcode(barcode);
      state = AsyncValue.data(result != null ? [result] : []);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void reset() => state = const AsyncValue.data([]);
}
