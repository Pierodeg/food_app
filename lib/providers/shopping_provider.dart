import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/food_item.dart';
import '../data/models/shopping_item.dart';
import '../data/repositories/shopping_repository.dart';
import 'auth_provider.dart';
import 'pantry_provider.dart';

// Provider del ShoppingRepository
final shoppingRepositoryProvider = Provider<ShoppingRepository>((ref) {
  return ShoppingRepository(
    ref.watch(firebaseServiceProvider),
    ref.watch(pantryRepositoryProvider),
  );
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

  // Spunta articolo e aggiunge alla dispensa
  Future<void> checkItem(ShoppingItem item) => _repository.checkItem(
        item,
        Nutrients(calories: 0, proteins: 0, carbs: 0, fats: 0, fiber: 0),
      );

  Future<void> deleteItem(String id) => _repository.deleteItem(id);
  Future<void> clearChecked() => _repository.clearChecked();
}