import 'package:uuid/uuid.dart';
import '../models/shopping_item.dart';
import '../models/food_item.dart';
import '../services/firebase_service.dart';
import 'pantry_repository.dart';

class ShoppingRepository {
  final FirebaseService _firebaseService;
  final PantryRepository _pantryRepository;
  final _uuid = const Uuid();

  ShoppingRepository(this._firebaseService, this._pantryRepository);

  // Stream lista spesa in tempo reale
  Stream<List<ShoppingItem>> watchShoppingList() {
    return _firebaseService
        .userCollection('shoppingList')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map(
                    (doc) => ShoppingItem.fromMap(
                      doc.data() as Map<String, dynamic>,
                      doc.id,
                    ),
                  )
                  .toList(),
        );
  }

  // Aggiungi articolo
  Future<void> addItem(ShoppingItem item) async {
    final id = _uuid.v4();
    await _firebaseService
        .userCollection('shoppingList')
        .doc(id)
        .set(item.toMap());
  }

  // Spunta articolo → aggiunge automaticamente alla dispensa
  Future<void> checkItem(ShoppingItem item, Nutrients nutrients) async {
    // Segna come spuntato nella lista spesa
    await _firebaseService.userCollection('shoppingList').doc(item.id).update({
      'checked': true,
    });

    // Controlla se esiste già in dispensa
    final snapshot =
        await _firebaseService
            .userCollection('pantry')
            .where('name', isEqualTo: item.name)
            .limit(1)
            .get();

    if (snapshot.docs.isNotEmpty) {
      final existing = snapshot.docs.first;
      final existingData = existing.data() as Map<String, dynamic>;
      final existingQty = (existingData['quantity'] ?? 0).toDouble();
      final existingUnit = existingData['unit'] ?? 'g';

      // Normalizza in grammi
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
          toGrams(existingQty, existingUnit) +
          toGrams(item.quantity, item.unit);

      double finalQty;
      if (existingUnit == 'kg' || existingUnit == 'l') {
          finalQty = totalGrams / 1000;
        } else {
          finalQty = totalGrams;
        }

        await _firebaseService.userCollection('pantry').doc(existing.id).update({
          'quantity': finalQty,
        });
      } else {
      // Crea nuovo alimento in dispensa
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

  // Elimina articolo
  Future<void> deleteItem(String id) async {
    await _firebaseService.userCollection('shoppingList').doc(id).delete();
  }

  // Svuota articoli spuntati
  Future<void> clearChecked() async {
    final snapshot =
        await _firebaseService
            .userCollection('shoppingList')
            .where('checked', isEqualTo: true)
            .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
