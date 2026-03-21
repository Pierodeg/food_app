import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:food_app/core/theme/app_theme.dart';
import 'package:food_app/data/services/notification_service.dart';
import 'package:food_app/data/services/ads_service.dart';
import 'package:food_app/data/services/purchase_service.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/profile_provider.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/premium/premium_screen.dart';
import 'presentation/widgets/bottom_nav_bar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Inizializza Hive (solo il framework, i box vengono aperti per utente)
  await Hive.initFlutter();

  // Inizializza servizi terze parti
  await AdsService.initialize();
  await PurchaseService.initialize();
  await NotificationService.init();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final onboardingState = ref.watch(onboardingShownProvider);

    // Crea profilo automaticamente al login
    ref.listen(authStateProvider, (_, next) {
      next.whenData((user) async {
        if (user != null) {
          try {
            // Apri i box direttamente per evitare race condition con FutureProvider
            final userId = user.uid;
            for (final prefix in [
              'pantry',
              'recipes',
              'shopping',
              'meal_plan',
              'profile',
              'limits',
            ]) {
              final name = '${prefix}_$userId';
              if (!Hive.isBoxOpen(name)) {
                await Hive.openBox<String>(name);
              }
            }
            await ref.read(profileActionsProvider).createProfile(user);
          } catch (e) {
            debugPrint('Errore creazione profilo: $e');
          }
        }
      });
    });

    Widget home = authState.when(
      data: (user) {
        if (user == null) {
          // Mostra onboarding solo al primo avvio
          return onboardingState.when(
            data:
                (shown) =>
                    shown ? const LoginScreen() : const OnboardingScreen(),
            loading: () => const _LoadingScreen(),
            error: (_, __) => const LoginScreen(),
          );
        }

        // Utente loggato: aspetta che i box Hive siano aperti
        final boxesState = ref.watch(userHiveBoxesProvider);
        return boxesState.when(
          data: (_) => const MainScreen(),
          loading: () => const _LoadingScreen(),
          error: (_, __) => const MainScreen(),
        );
      },
      loading: () => const _LoadingScreen(),
      error: (_, __) => const LoginScreen(),
    );

    return MaterialApp(
      title: 'Food App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routes: {'/premium': (_) => const PremiumScreen()},
      home: home,
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
}
