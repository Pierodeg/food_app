import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/data/services/inran_database.dart';
import '../data/models/food_item.dart';
import '../data/repositories/pantry_repository.dart';
import '../data/services/open_food_facts_service.dart';
import '../data/services/notification_service.dart';
import 'auth_provider.dart';

// Provider del PantryRepository (Hive)
final pantryRepositoryProvider = Provider<PantryRepository>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) return PantryRepository('__invalid__');
  ref.watch(userHiveBoxesProvider);
  return PantryRepository(userId);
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
    await _repository.addFoodItem(item);
    await _refreshDailySummary();
  }

  Future<void> updateFood(FoodItem item) => _repository.updateFoodItem(item);

  Future<void> deleteFood(String id) async {
    await _repository.deleteFoodItem(id);
    await _refreshDailySummary();
  }

  Future<void> updateFoodQuantity(String id, double quantity) =>
      _repository.updateFoodQuantity(id, quantity);

  List<FoodItem> getSuggestions(FoodItem item, List<FoodItem> pantry) =>
      _repository.getSuggestions(item, pantry);

  Future<void> _refreshDailySummary() async {
    try {
      final items = await _repository.getPantryItems();
      await NotificationService.scheduleDailySummary(items);
    } catch (_) {}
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
