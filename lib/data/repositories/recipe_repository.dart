import 'package:uuid/uuid.dart';
import '../models/recipe.dart';
import '../services/firebase_service.dart';

class RecipeRepository {
  final FirebaseService _firebaseService;
  final _uuid = const Uuid();

  RecipeRepository(this._firebaseService);

  // Stream ricette in tempo reale
  Stream<List<Recipe>> watchRecipes() {
    return _firebaseService
        .userCollection('recipes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Recipe.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ))
            .toList());
  }

  // Aggiungi ricetta
  Future<void> addRecipe(Recipe recipe) async {
    final id = _uuid.v4();
    await _firebaseService
        .userCollection('recipes')
        .doc(id)
        .set(recipe.toMap());
  }

  // Aggiorna ricetta
  Future<void> updateRecipe(Recipe recipe) async {
    await _firebaseService
        .userCollection('recipes')
        .doc(recipe.id)
        .update(recipe.toMap());
  }

  // Elimina ricetta
  Future<void> deleteRecipe(String id) async {
    await _firebaseService
        .userCollection('recipes')
        .doc(id)
        .delete();
  }
}