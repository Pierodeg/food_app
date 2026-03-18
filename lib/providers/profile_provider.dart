import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/profile_repository.dart';
import 'auth_provider.dart';

// Provider del ProfileRepository (Hive)
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final userId = ref.watch(authStateProvider).valueOrNull?.uid;
  if (userId == null || userId.isEmpty) return ProfileRepository('__invalid__');
  ref.watch(userHiveBoxesProvider);
  return ProfileRepository(userId);
});

// Stream profilo utente
final profileProvider = StreamProvider<UserProfile?>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return repository.watchProfile();
});

// Provider per azioni profilo
final profileActionsProvider = Provider<ProfileActions>((ref) {
  return ProfileActions(ref.watch(profileRepositoryProvider));
});

class ProfileActions {
  final ProfileRepository _repository;

  ProfileActions(this._repository);

  Future<void> createProfile(User user) async {
    final exists = await _repository.profileExists();
    if (exists) return;
    await _repository.createProfile(
      UserProfile(
        id: user.uid,
        name: user.displayName ?? 'Utente',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        goals: NutritionalGoals.defaults(),
        isPremium: false,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> updateProfile(UserProfile profile) =>
      _repository.updateProfile(profile);

  Future<void> updateGoals(NutritionalGoals goals) =>
      _repository.updateGoals(goals);
}
