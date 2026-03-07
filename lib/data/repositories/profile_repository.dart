import '../models/user_profile.dart';
import '../services/firebase_service.dart';

class ProfileRepository {
  final FirebaseService _firebaseService;

  ProfileRepository(this._firebaseService);

  // Stream profilo utente in tempo reale
  Stream<UserProfile?> watchProfile() {
    return _firebaseService
        .userCollection('profile')
        .doc('data')
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    });
  }

  // Crea profilo
  Future<void> createProfile(UserProfile profile) async {
    await _firebaseService
        .userCollection('profile')
        .doc('data')
        .set(profile.toMap());
  }

  // Aggiorna profilo
  Future<void> updateProfile(UserProfile profile) async {
    await _firebaseService
        .userCollection('profile')
        .doc('data')
        .update(profile.toMap());
  }

  // Aggiorna obiettivi
  Future<void> updateGoals(NutritionalGoals goals) async {
    await _firebaseService
        .userCollection('profile')
        .doc('data')
        .update({'goals': goals.toMap()});
  }

  // Controlla se esiste
  Future<bool> profileExists() async {
    final doc = await _firebaseService
        .userCollection('profile')
        .doc('data')
        .get();
    return doc.exists;
  }
}