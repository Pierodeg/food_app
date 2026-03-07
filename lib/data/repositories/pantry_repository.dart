import 'package:uuid/uuid.dart';
import '../models/food_item.dart';
import '../services/firebase_service.dart';

class PantryRepository {
  final FirebaseService _firebaseService;
  final _uuid = const Uuid();

  PantryRepository(this._firebaseService);

  // Stream lista alimenti in tempo reale
  Stream<List<FoodItem>> watchPantry() {
    return _firebaseService
        .userCollection('pantry')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map(
                    (doc) => FoodItem.fromMap(
                      doc.data() as Map<String, dynamic>,
                      doc.id,
                    ),
                  )
                  .toList(),
        );
  }

  // One-shot per notifiche (senza stream)
  Future<List<FoodItem>> getPantryItems() async {
    final snapshot = await _firebaseService
        .userCollection('pantry')
        .orderBy('addedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => FoodItem.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ))
        .toList();
  }

  double _toGrams(double quantity, String unit) {
    switch (unit.toLowerCase()) {
      case 'kg': return quantity * 1000;
      case 'l': return quantity * 1000;
      default: return quantity;
    }
  }

  Future<void> addFoodItem(FoodItem item) async {
    final snapshot =
        await _firebaseService
            .userCollection('pantry')
            .where('name', isEqualTo: item.name)
            .limit(1)
            .get();

    if (snapshot.docs.isNotEmpty) {
      final existing = FoodItem.fromMap(
        snapshot.docs.first.data() as Map<String, dynamic>,
        snapshot.docs.first.id,
      );

      final existingInGrams = _toGrams(existing.quantity, existing.unit);
      final newInGrams = _toGrams(item.quantity, item.unit);
      final totalGrams = existingInGrams + newInGrams;

      double finalQuantity;
      if (existing.unit == 'kg') {
        finalQuantity = totalGrams / 1000;
      } else if (existing.unit == 'l') {
        finalQuantity = totalGrams / 1000;
      } else {
        finalQuantity = totalGrams;
      }

      await _firebaseService.userCollection('pantry').doc(existing.id).update({
        'quantity': finalQuantity,
      });
    } else {
      final id = _uuid.v4();
      await _firebaseService.userCollection('pantry').doc(id).set(item.toMap());
    }
  }

  Future<void> updateFoodItem(FoodItem item) async {
    await _firebaseService
        .userCollection('pantry')
        .doc(item.id)
        .update(item.toMap());
  }

  Future<void> updateFoodQuantity(String id, double quantity) async {
    await _firebaseService.userCollection('pantry').doc(id).update({
      'quantity': quantity,
    });
  }

  Future<void> deleteFoodItem(String id) async {
    await _firebaseService.userCollection('pantry').doc(id).delete();
  }

  List<FoodItem> getSuggestions(FoodItem item, List<FoodItem> pantry) {
    final Map<String, List<String>> pairings = {
      'Carne': ['Verdure', 'Cereali', 'Spezie'],
      'Verdure': ['Carne', 'Legumi', 'Formaggi'],
      'Formaggi': ['Verdure', 'Frutta', 'Cereali'],
      'Legumi': ['Verdure', 'Cereali', 'Spezie'],
      'Cereali': ['Carne', 'Verdure', 'Legumi'],
      'Frutta': ['Formaggi', 'Latticini'],
      'Pesce': ['Verdure', 'Cereali', 'Spezie'],
    };

    final compatibleCategories = pairings[item.category] ?? [];
    return pantry
        .where(
          (f) => f.id != item.id && compatibleCategories.contains(f.category),
        )
        .toList();
  }
}