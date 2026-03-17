// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_icons.dart';
import '../../core/widgets/app_icon.dart';
import '../../data/models/meal_plan.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/pantry_provider.dart';
import 'add_meal_sheet.dart';

class MealPlanScreen extends ConsumerStatefulWidget {
  const MealPlanScreen({super.key});

  @override
  ConsumerState<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends ConsumerState<MealPlanScreen> {
  final List<String> _days = [
    'monday', 'tuesday', 'wednesday',
    'thursday', 'friday', 'saturday', 'sunday'
  ];

  final List<String> _dayLabels = [
    'Lunedì', 'Martedì', 'Mercoledì',
    'Giovedì', 'Venerdì', 'Sabato', 'Domenica'
  ];

  int _selectedDay = DateTime.now().weekday - 1;

  String _getWeekLabel(DateTime date) {
    final start = date.subtract(Duration(days: date.weekday - 1));
    final end = start.add(const Duration(days: 6));
    return '${start.day}/${start.month} - ${end.day}/${end.month}';
  }

  @override
  Widget build(BuildContext context) {
    final selectedWeek = ref.watch(selectedWeekProvider);
    final mealPlanAsync = ref.watch(mealPlanProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 160,
            floating: true,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.mealPlanGradient,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 50, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        AppIcon(AppIcons.navPianoPasti, size: 26, color: Colors.white),
                        const SizedBox(width: 8),
                        const Text(
                          'Piano Nutrizionale',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Settimana ${_getWeekLabel(selectedWeek)}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Navigazione settimana
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => ref
                        .read(selectedWeekProvider.notifier)
                        .state = selectedWeek
                            .subtract(const Duration(days: 7)),
                    icon: const Icon(Icons.chevron_left),
                    color: AppColors.mealPlanColor,
                  ),
                  Text(
                    _getWeekLabel(selectedWeek),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => ref
                        .read(selectedWeekProvider.notifier)
                        .state = selectedWeek
                            .add(const Duration(days: 7)),
                    icon: const Icon(Icons.chevron_right),
                    color: AppColors.mealPlanColor,
                  ),
                ],
              ),
            ),
          ),

          // Giorni della settimana
          SliverToBoxAdapter(
            child: SizedBox(
              height: 72,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                itemCount: _days.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedDay == index;
                  final dayDate = selectedWeek.subtract(
                    Duration(days: selectedWeek.weekday - 1 - index),
                  );
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedDay = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? AppColors.mealPlanGradient
                            : null,
                        color: isSelected ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _dayLabels[index].substring(0, 3),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${dayDate.day}',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Contenuto giorno selezionato
          mealPlanAsync.when(
            data: (mealPlan) {
              final dayKey = _days[_selectedDay];
              final dayPlan = mealPlan?.days[dayKey];
              final meals = dayPlan?.meals ?? [];
              final totalNutrients = dayPlan?.totalNutrients;

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // Riepilogo nutrienti giornalieri
                    if (totalNutrients != null && meals.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppColors.mealPlanGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Totale giornaliero',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _NutrientSummary(
                                  label: 'Kcal',
                                  value: totalNutrients.calories
                                      .toInt()
                                      .toString(),
                                ),
                                _NutrientSummary(
                                  label: 'Prot',
                                  value:
                                      '${totalNutrients.proteins.toStringAsFixed(1)}g',
                                ),
                                _NutrientSummary(
                                  label: 'Carbo',
                                  value:
                                      '${totalNutrients.carbs.toStringAsFixed(1)}g',
                                ),
                                _NutrientSummary(
                                  label: 'Grassi',
                                  value:
                                      '${totalNutrients.fats.toStringAsFixed(1)}g',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Pasti del giorno
                    ...MealType.values.map((mealType) {
                      final meal = meals
                          .where((m) => m.type == mealType)
                          .firstOrNull;

                      return _MealSection(
                        mealType: mealType,
                        meal: meal,
                        onAdd: () => showAddMealSheet(
                          context,
                          dayKey: dayKey,
                          mealType: mealType,
                        ),
                        onDeleteItem: (mealId) => ref
                            .read(mealPlanActionsProvider)
                            .removeMeal(dayKey, mealId),
                        onConsumeItem: (itemName, quantity, unit) async {
                          final pantry =
                              ref.read(pantryProvider).value ?? [];
                          final pantryItem = pantry.firstWhereOrNull(
                            (f) => f.name.toLowerCase() ==
                                itemName.toLowerCase(),
                          );
                          if (pantryItem != null) {
                            final newQty =
                                pantryItem.quantity - quantity;
                            if (newQty <= 0) {
                              await ref
                                  .read(pantryActionsProvider)
                                  .deleteFood(pantryItem.id);
                            } else {
                              await ref
                                  .read(pantryActionsProvider)
                                  .updateFoodQuantity(
                                      pantryItem.id, newQty);
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                      '$itemName consumato!'),
                                  backgroundColor:
                                      AppColors.mealPlanColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          } else {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Alimento non trovato in dispensa'),
                                  backgroundColor: AppColors.warning,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          }
                        },
                      );
                    }),

                    // Bottone esporta alla spesa
                    if (mealPlan != null) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await ref
                                .read(mealPlanActionsProvider)
                                .exportToShoppingList(mealPlan);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: const Text(
                                      'Ingredienti mancanti aggiunti alla spesa!'),
                                  backgroundColor:
                                      AppColors.shoppingColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: AppColors.shoppingColor,
                                width: 2),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.shopping_cart,
                              color: AppColors.shoppingColor),
                          label: const Text(
                            'Esporta ingredienti mancanti alla spesa',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              color: AppColors.shoppingColor,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 80),
                  ]),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, __) => const SliverFillRemaining(
              child: Center(child: Text('Errore nel caricamento')),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealSection extends StatelessWidget {
  final MealType mealType;
  final Meal? meal;
  final VoidCallback onAdd;
  final Function(String) onDeleteItem;
  final Function(String, double, String) onConsumeItem;

  const _MealSection({
    required this.mealType,
    required this.meal,
    required this.onAdd,
    required this.onDeleteItem,
    required this.onConsumeItem,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Column(
        children: [
          // Header pasto
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
            child: Row(
              children: [
                AppIcon(mealType.icon, size: 22, color: AppColors.mealPlanColor),
                const SizedBox(width: 10),
                Text(
                  mealType.label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_circle,
                      color: AppColors.mealPlanColor),
                  iconSize: 28,
                ),
              ],
            ),
          ),

          // Items
          if (meal == null || meal!.items.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                'Nessun alimento aggiunto',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textDisabled,
                ),
              ),
            )
          else
            ...meal!.items.map(
              (item) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.mealPlanColorSurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: AppIcon(
                          item.type == MealItemType.recipe
                              ? AppIcons.chef
                              : AppIcons.ingredienti,
                          size: 16,
                          color: AppColors.mealPlanColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${item.quantity.toInt()} ${item.unit} · '
                            '${item.nutrients.calories.toInt()} kcal',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Bottone consuma
                    GestureDetector(
                      onTap: () => onConsumeItem(
                          item.name, item.quantity, item.unit),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.mealPlanColorSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.restaurant,
                          size: 16,
                          color: AppColors.mealPlanColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Bottone elimina
                    GestureDetector(
                      onTap: () => onDeleteItem(meal!.id),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.textDisabled,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NutrientSummary extends StatelessWidget {
  final String label;
  final String value;

  const _NutrientSummary({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}