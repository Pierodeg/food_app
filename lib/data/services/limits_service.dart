import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

// ─── Costanti limiti piano gratuito ───────────────────────────────────────────

class LimitsService {
  static const int maxPantryFree = 30;
  static const int maxRecipesFree = 5;
  static const int maxAiGenerationsFree = 3;

  final String _userId;

  LimitsService(this._userId);

  Box<String> get _box {
    if (!Hive.isBoxOpen('limits_$_userId')) {
      throw StateError('Limits box not open for user $_userId');
    }
    return Hive.box<String>('limits_$_userId');
  }

  // ─── Controlli ──────────────────────────────────────────────────────────────

  bool canAddPantryItem(int currentCount, bool isPremium) {
    return isPremium || currentCount < maxPantryFree;
  }

  bool canAddRecipe(int currentCount, bool isPremium) {
    return isPremium || currentCount < maxRecipesFree;
  }

  Future<bool> canGenerateAiRecipe(bool isPremium) async {
    if (isPremium) return true;
    final count = await _getAiGenerationsThisMonth();
    return count < maxAiGenerationsFree;
  }

  Future<int> getAiGenerationsThisMonth() => _getAiGenerationsThisMonth();

  Future<void> incrementAiGeneration() async {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month}';
    final json = _box.get('ai_generations');
    final data = json != null
        ? jsonDecode(json) as Map<String, dynamic>
        : <String, dynamic>{};
    data[monthKey] = ((data[monthKey] as int?) ?? 0) + 1;
    await _box.put('ai_generations', jsonEncode(data));
  }

  Future<int> _getAiGenerationsThisMonth() async {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month}';
    final json = _box.get('ai_generations');
    if (json == null) return 0;
    final data = jsonDecode(json) as Map<String, dynamic>;
    return (data[monthKey] as int?) ?? 0;
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final limitsServiceProvider = Provider<LimitsService>((ref) {
  ref.watch(userHiveBoxesProvider);
  final userId = ref.watch(authStateProvider).valueOrNull?.uid ?? '';
  return LimitsService(userId);
});

// ─── BottomSheet limite raggiunto ─────────────────────────────────────────────

Future<void> showLimitBottomSheet(
  BuildContext context, {
  required String title,
  required String description,
}) async {
  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _LimitSheet(title: title, description: description),
  );
}

class _LimitSheet extends StatelessWidget {
  final String title;
  final String description;

  const _LimitSheet({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Icona limite
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppColors.homeGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 16),

          // Titolo
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          // Descrizione
          Text(
            description,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          // Bottone Premium
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/premium');
            },
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                gradient: AppColors.homeGradient,
                borderRadius: BorderRadius.circular(AppSizes.radiusL),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.homeColor.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Passa a Premium',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Bottone Non ora
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Non ora',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
