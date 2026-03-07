import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/food_item.dart';
import '../../data/models/meal_plan.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';

void showAddMealSheet(
  BuildContext context, {
  required String dayKey,
  required MealType mealType,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ProviderScope(
      child: _AddMealSheet(
        dayKey: dayKey,
        mealType: mealType,
      ),
    ),
  );
}

class _AddMealSheet extends ConsumerStatefulWidget {
  final String dayKey;
  final MealType mealType;

  const _AddMealSheet({
    required this.dayKey,
    required this.mealType,
  });

  @override
  ConsumerState<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends ConsumerState<_AddMealSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _addFoodItem(FoodItem food, double quantity) async {
    final item = MealItem(
      id: _uuid.v4(),
      type: MealItemType.food,
      name: food.name,
      quantity: quantity,
      unit: food.unit,
      nutrients: Nutrients(
        calories: food.nutrients.calories * quantity / 100,
        proteins: food.nutrients.proteins * quantity / 100,
        carbs: food.nutrients.carbs * quantity / 100,
        fats: food.nutrients.fats * quantity / 100,
        fiber: food.nutrients.fiber * quantity / 100,
      ),
      foodId: food.id,
    );

    final meal = Meal(
      id: _uuid.v4(),
      type: widget.mealType,
      items: [item],
    );

    await ref
        .read(mealPlanActionsProvider)
        .addMeal(widget.dayKey, meal);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food.name} aggiunto! ✅'),
          backgroundColor: AppColors.mealPlanColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pantryAsync = ref.watch(pantryProvider);
    final recipesAsync = ref.watch(recipesProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Titolo
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Text(
                      widget.mealType.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Aggiungi al pasto',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          widget.mealType.label,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),

              // Tabs
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      gradient: AppColors.mealPlanGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: '🥦 Dispensa'),
                      Tab(text: '👨‍🍳 Ricette'),
                    ],
                  ),
                ),
              ),

              // Contenuto
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // TAB 1 — Dalla dispensa
                    pantryAsync.when(
                      data: (items) {
                        if (items.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Text('🥦',
                                    style: TextStyle(fontSize: 48)),
                                SizedBox(height: 12),
                                Text(
                                  'Dispensa vuota',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Aggiungi alimenti alla dispensa',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final food = items[index];
                            return _FoodSelectionTile(
                              food: food,
                              onAdd: (quantity) =>
                                  _addFoodItem(food, quantity),
                            );
                          },
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (_, __) =>
                          const Center(child: Text('Errore')),
                    ),

                    // TAB 2 — Ricette
                    recipesAsync.when(
                      data: (recipes) {
                        if (recipes.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Text('👨‍🍳',
                                    style: TextStyle(fontSize: 48)),
                                SizedBox(height: 12),
                                Text(
                                  'Nessuna ricetta',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: recipes.length,
                          itemBuilder: (context, index) {
                            final recipe = recipes[index];
                            return GestureDetector(
                              onTap: () async {
                                final item = MealItem(
                                  id: _uuid.v4(),
                                  type: MealItemType.recipe,
                                  name: recipe.name,
                                  quantity: recipe.servings
                                      .toDouble(),
                                  unit: 'porzioni',
                                  nutrients: recipe.totalNutrients,
                                  recipeId: recipe.id,
                                );
                                final meal = Meal(
                                  id: _uuid.v4(),
                                  type: widget.mealType,
                                  items: [item],
                                );
                                await ref
                                    .read(mealPlanActionsProvider)
                                    .addMeal(widget.dayKey, meal);
                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                              child: Container(
                                margin:
                                    const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius:
                                      BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: AppColors
                                            .recipeColorSurface,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: const Center(
                                        child: Text('👨‍🍳',
                                            style: TextStyle(
                                                fontSize: 20)),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            recipe.name,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 14,
                                              fontWeight:
                                                  FontWeight.w700,
                                              color:
                                                  AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            '${recipe.totalNutrients.calories.toInt()} kcal · ${recipe.servings} porzioni',
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 11,
                                              color: AppColors
                                                  .textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.add_circle,
                                      color: AppColors.mealPlanColor,
                                      size: 28,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (_, __) =>
                          const Center(child: Text('Errore')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FoodSelectionTile extends StatefulWidget {
  final FoodItem food;
  final Function(double) onAdd;

  const _FoodSelectionTile({
    required this.food,
    required this.onAdd,
  });

  @override
  State<_FoodSelectionTile> createState() => _FoodSelectionTileState();
}

class _FoodSelectionTileState extends State<_FoodSelectionTile> {
  double _quantity = 100;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.pantryColorSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('🥗', style: TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.food.name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${widget.food.nutrients.calories.toInt()} kcal/100g',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Quantità
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  if (_quantity > 10) _quantity -= 10;
                }),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.mealPlanColorSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.remove,
                      size: 16, color: AppColors.mealPlanColor),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '${_quantity.toInt()}g',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () =>
                    setState(() => _quantity += 10),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.mealPlanColorSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add,
                      size: 16, color: AppColors.mealPlanColor),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => widget.onAdd(_quantity),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppColors.mealPlanGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.check,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}