import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/food_item.dart';
import '../data/models/shopping_item.dart';
import '../data/repositories/shopping_repository.dart';
import '../data/services/inran_database.dart';
import 'auth_provider.dart';
import 'pantry_provider.dart';

// Provider del ShoppingRepository (Hive)
final shoppingRepositoryProvider = Provider<ShoppingRepository>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) {
    return ShoppingRepository('__invalid__', ref.watch(pantryRepositoryProvider));
  }
  ref.watch(userHiveBoxesProvider);
  return ShoppingRepository(userId, ref.watch(pantryRepositoryProvider));
});

// Stream provider lista spesa in tempo reale
final shoppingListProvider = StreamProvider<List<ShoppingItem>>((ref) {
  final repository = ref.watch(shoppingRepositoryProvider);
  return repository.watchShoppingList();
});

// Provider per azioni sulla lista spesa
final shoppingActionsProvider = Provider<ShoppingActions>((ref) {
  return ShoppingActions(ref.watch(shoppingRepositoryProvider));
});

class ShoppingActions {
  final ShoppingRepository _repository;

  ShoppingActions(this._repository);

  Future<void> addItem(ShoppingItem item) => _repository.addItem(item);

  Future<void> checkItem(ShoppingItem item) async {
    final nutrients = InranDatabase.getNutrients(item.name) ??
        Nutrients(calories: 0, proteins: 0, carbs: 0, fats: 0, fiber: 0);
    return _repository.checkItem(item, nutrients);
  }

  Future<void> deleteItem(String id) => _repository.deleteItem(id);
  Future<void> clearChecked() => _repository.clearChecked();
}
