import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/firebase_service.dart';

// Provider del FirebaseService
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// Stream provider per lo stato autenticazione
final authStateProvider = StreamProvider<User?>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.authStateChanges;
});

// Provider per login
final authProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref.watch(firebaseServiceProvider));
});

// Provider che apre i box Hive dell'utente corrente
final userHiveBoxesProvider = FutureProvider<bool>((ref) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return false;

  final userId = user.uid;
  final boxNames = [
    'pantry_$userId',
    'recipes_$userId',
    'shopping_$userId',
    'meal_plan_$userId',
    'profile_$userId',
    'limits_$userId',
  ];

  await Future.wait(boxNames.map((name) async {
    if (!Hive.isBoxOpen(name)) {
      await Hive.openBox<String>(name);
    }
  }));

  return true;
});

// Provider per verificare se l'onboarding è stato mostrato
final onboardingShownProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboarding_shown') ?? false;
});

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  // ignore: unused_field
  final FirebaseService _firebaseService;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthNotifier(this._firebaseService) : super(const AsyncValue.data(null));

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signUp(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        state = const AsyncValue.data(null);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signOut() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userId = user.uid;
      for (final prefix in [
        'pantry',
        'recipes',
        'shopping',
        'meal_plan',
        'profile',
        'limits',
      ]) {
        final boxName = '${prefix}_$userId';
        if (Hive.isBoxOpen(boxName)) {
          await Hive.box<String>(boxName).close();
        }
      }
    }
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
  }
}
