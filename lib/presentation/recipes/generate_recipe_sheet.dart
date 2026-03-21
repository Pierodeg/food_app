import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_icons.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/ai_loading_dialog.dart';
import '../../data/services/limits_service.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/ai_recipe_provider.dart';
import '../../providers/profile_provider.dart';
import 'ai_recipe_preview_screen.dart';

class GenerateRecipeSheet extends ConsumerStatefulWidget {
  const GenerateRecipeSheet({super.key});

  @override
  ConsumerState<GenerateRecipeSheet> createState() =>
      _GenerateRecipeSheetState();
}

class _GenerateRecipeSheetState extends ConsumerState<GenerateRecipeSheet> {
  final Set<String> _selectedIngredients = {};
  final Set<String> _selectedPreferences = {};

  final List<String> _preferences = [
    'Vegetariano',
    'Veloce',
    'Proteico',
    'Primo piatto',
    'Secondo piatto',
    'Insalata',
    'Dolce',
    'Piccante',
  ];

  @override
  Widget build(BuildContext context) {
    final pantryAsync = ref.watch(pantryProvider);
    final aiState = ref.watch(aiRecipeProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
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
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.recipeGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: AppIcon(AppIcons.ai, size: 22),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Genera Ricetta AI',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Seleziona gli ingredienti che vuoi usare',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.divider),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ingredienti disponibili',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Seleziona quelli che vuoi includere',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  pantryAsync.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Text(
                              'La dispensa è vuota!\nAggiungi alimenti prima di generare.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }

                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: items.map((item) {
                          final isSelected =
                              _selectedIngredients.contains(item.name);
                          return GestureDetector(
                            onTap: () => setState(() {
                              if (isSelected) {
                                _selectedIngredients.remove(item.name);
                              } else {
                                _selectedIngredients.add(item.name);
                              }
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? AppColors.recipeGradient
                                    : null,
                                color: isSelected ? null : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.transparent
                                      : AppColors.divider,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSelected)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: Image.asset('assets/icons/actions/conferma.png', width: 14, height: 14),
                                    ),
                                  Text(
                                    item.name,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Preferenze',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Opzionale — aiuta a personalizzare la ricetta',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _preferences.map((pref) {
                      final isSelected =
                          _selectedPreferences.contains(pref);
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (isSelected) {
                            _selectedPreferences.remove(pref);
                          } else {
                            _selectedPreferences.add(pref);
                          }
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.mealPlanColor.withOpacity(0.15)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.mealPlanColor
                                  : AppColors.divider,
                            ),
                          ),
                          child: Text(
                            pref,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.mealPlanColor
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Bottone genera
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedIngredients.isEmpty ||
                        aiState.status == AiRecipeStatus.loading
                    ? null
                    : () => _generate(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.recipeColor,
                  disabledBackgroundColor:
                      AppColors.recipeColor.withOpacity(0.4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: aiState.status == AiRecipeStatus.loading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Generando ricetta...',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        _selectedIngredients.isEmpty
                            ? 'Seleziona almeno 1 ingrediente'
                            : 'Genera Ricetta (${_selectedIngredients.length} ingredienti)',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generate(BuildContext context) async {
    // Controllo limite AI
    final limitsService = ref.read(limitsServiceProvider);
    final profile = ref.read(profileProvider).valueOrNull;
    final isPremium = profile?.isPremium ?? false;
    final canGenerate = await limitsService.canGenerateAiRecipe(isPremium);

    if (!canGenerate) {
      if (!context.mounted) return;
      await showLimitBottomSheet(
        context,
        title: 'Limite AI raggiunto',
        description:
            'Hai usato tutte le ${LimitsService.maxAiGenerationsFree} generazioni AI gratuite di questo mese. Passa a Premium per generazioni illimitate.',
      );
      return;
    }

    if (!context.mounted) return;

    // Mostra animazione di attesa (non chiudibile)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AiLoadingDialog(),
    );

    // Esegui generazione e timer minimo di 4 secondi in parallelo
    await Future.wait([
      ref.read(aiRecipeProvider.notifier).generate(
            ingredients: _selectedIngredients.toList(),
            preferences: _selectedPreferences.toList(),
          ),
      Future.delayed(const Duration(seconds: 4)),
    ]);

    // Incrementa contatore solo se generazione riuscita
    final state = ref.read(aiRecipeProvider);
    if (state.status == AiRecipeStatus.success) {
      await limitsService.incrementAiGeneration();
    }

    if (!context.mounted) return;

    // Chiudi dialog di caricamento
    Navigator.pop(context);

    if (!context.mounted) return;

    if (state.status == AiRecipeStatus.success && state.recipe != null) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AiRecipePreviewScreen(recipe: state.recipe!),
        ),
      );
    } else if (state.status == AiRecipeStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Errore: ${state.error}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
