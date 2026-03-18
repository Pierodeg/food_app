import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/shopping_item.dart';
import '../models/food_item.dart';
import 'pantry_repository.dart';

class ShoppingRepository {
  final String _userId;
  final PantryRepository _pantryRepository;
  final _uuid = const Uuid();

  ShoppingRepository(this._userId, this._pantryRepository);

  Box<String> get _box => Hive.box<String>('shopping_$_userId');

  List<ShoppingItem> _getItems() {
    return _box.keys
        .map((key) {
          final json = _box.get(key as String);
          if (json == null) return null;
          final map = jsonDecode(json) as Map<String, dynamic>;
          return ShoppingItem.fromMap(map, key);
        })
        .whereType<ShoppingItem>()
        .toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
  }

  Stream<List<ShoppingItem>> watchShoppingList() async* {
    yield _getItems();
    await for (final _ in _box.watch()) {
      yield _getItems();
    }
  }

  Future<void> addItem(ShoppingItem item) async {
    final id = item.id.isNotEmpty ? item.id : _uuid.v4();
    final newItem = ShoppingItem(
      id: id,
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
      category: item.category,
      checked: item.checked,
      source: item.source,
      addedAt: item.addedAt,
    );
    await _box.put(id, jsonEncode(newItem.toMap()));
  }

  Future<void> checkItem(ShoppingItem item, Nutrients nutrients) async {
    final updated = item.copyWith(checked: true);
    await _box.put(item.id, jsonEncode(updated.toMap()));

    final pantryItems = await _pantryRepository.getPantryItems();
    final existing = pantryItems.where(
      (f) => f.name.toLowerCase() == item.name.toLowerCase(),
    );

    if (existing.isNotEmpty) {
      final dup = existing.first;
      double toGrams(double q, String u) {
        switch (u.toLowerCase()) {
          case 'kg':
            return q * 1000;
          case 'l':
            return q * 1000;
          default:
            return q;
        }
      }

      final totalGrams =
          toGrams(dup.quantity, dup.unit) + toGrams(item.quantity, item.unit);
      final finalQty =
          (dup.unit == 'kg' || dup.unit == 'l') ? totalGrams / 1000 : totalGrams;
      await _pantryRepository.updateFoodQuantity(dup.id, finalQty);
    } else {
      final foodItem = FoodItem(
        id: '',
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        category: item.category,
        nutrients: nutrients,
        addedAt: DateTime.now(),
      );
      await _pantryRepository.addFoodItem(foodItem);
    }
  }

  Future<void> deleteItem(String id) async {
    await _box.delete(id);
  }

  Future<void> clearChecked() async {
    final toDelete = _getItems()
        .where((item) => item.checked)
        .map((item) => item.id)
        .toList();
    await _box.deleteAll(toDelete);
  }
}
