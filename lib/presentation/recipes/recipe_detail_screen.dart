import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_icons.dart';
import '../../core/widgets/app_icon.dart';
import '../../data/models/recipe.dart';
import '../../data/models/recipe_step.dart';
import '../../providers/recipe_provider.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.recipeColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Image.asset('assets/icons/actions/elimina.png', width: 24, height: 24, color: Colors.white),
                onPressed: () async {
                  await ref
                      .read(recipeActionsProvider)
                      .deleteRecipe(recipe.id);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.recipeGradient,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      const AppIcon(AppIcons.chef, size: 64, color: Colors.white),
                      Text(
                        recipe.name,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        '${recipe.prepTime} min · ${recipe.servings} porzioni',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nutrienti
                  Row(
                    children: [
                      _NutrientCard(
                        icon: AppIcons.calorie,
                        label: 'Calorie',
                        value:
                            '${recipe.totalNutrients.calories.toInt()}',
                        unit: 'kcal',
                        color: AppColors.caloriesColor,
                      ),
                      const SizedBox(width: 8),
                      _NutrientCard(
                        icon: AppIcons.proteine,
                        label: 'Proteine',
                        value: recipe.totalNutrients.proteins
                            .toStringAsFixed(1),
                        unit: 'g',
                        color: AppColors.proteinsColor,
                      ),
                      const SizedBox(width: 8),
                      _NutrientCard(
                        icon: AppIcons.carboidrati,
                        label: 'Carbo',
                        value: recipe.totalNutrients.carbs
                            .toStringAsFixed(1),
                        unit: 'g',
                        color: AppColors.carbsColor,
                      ),
                      const SizedBox(width: 8),
                      _NutrientCard(
                        icon: AppIcons.grassi,
                        label: 'Grassi',
                        value: recipe.totalNutrients.fats
                            .toStringAsFixed(1),
                        unit: 'g',
                        color: AppColors.fatsColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Ingredienti
                  const Row(
                    children: [
                      AppIcon(AppIcons.ingredienti, size: 20, color: AppColors.recipeColor),
                      SizedBox(width: 8),
                      Text(
                        'Ingredienti',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...recipe.ingredients.map(
                    (ing) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.recipeColor)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ing.foodName,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${ing.quantity.toInt()} ${ing.unit}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.recipeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Fasi preparazione
                  if (recipe.steps.isNotEmpty) ...[
                    const Row(
                      children: [
                        AppIcon(AppIcons.passaggi, size: 20, color: AppColors.recipeColor),
                        SizedBox(width: 8),
                        Text(
                          'Preparazione',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...recipe.steps.asMap().entries.map(
                          (entry) => _StepCard(
                            index: entry.key + 1,
                            step: entry.value,
                          ),
                        ),
                  ],

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NutrientCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _NutrientCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            AppIcon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              unit,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: color.withOpacity(0.7),
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final int index;
  final RecipeStep step;

  const _StepCard({required this.index, required this.step});

  Color get _stepColor {
    switch (step.type) {
      case StepType.cooking:
        return AppColors.caloriesColor;
      case StepType.rest:
        return AppColors.proteinsColor;
      default:
        return AppColors.recipeColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Numero step
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _stepColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$index',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _stepColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      step.name,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    if (step.durationMinutes > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _stepColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${step.durationMinutes} min',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _stepColor,
                          ),
                        ),
                      ),
                  ],
                ),
                if (step.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    step.description,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _stepColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    step.type.label,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _stepColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
