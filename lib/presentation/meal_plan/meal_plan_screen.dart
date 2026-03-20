// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_icons.dart';
import '../../core/widgets/app_icon.dart';
import '../../data/models/food_item.dart';
import '../../data/models/meal_plan.dart';
import '../../data/models/meal_slot.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import 'add_meal_sheet.dart';

class MealPlanScreen extends ConsumerStatefulWidget {
  const MealPlanScreen({super.key});

  @override
  ConsumerState<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends ConsumerState<MealPlanScreen> {
  final List<String> _days = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  final List<String> _dayLabels = [
    'Lunedì',
    'Martedì',
    'Mercoledì',
    'Giovedì',
    'Venerdì',
    'Sabato',
    'Domenica',
  ];

  int _selectedDay = DateTime.now().weekday - 1;

  String _getWeekLabel(DateTime date) {
    final start = date.subtract(Duration(days: date.weekday - 1));
    final end = start.add(const Duration(days: 6));
    return '${start.day}/${start.month} - ${end.day}/${end.month}';
  }

  void _showEditSlotsSheet(BuildContext context) {
    final currentSlots = ref.read(mealSlotsProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _EditSlotsSheet(
            currentSlots: currentSlots,
            onSave: (slots) => ref.read(mealSlotsProvider.notifier).save(slots),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedWeek = ref.watch(selectedWeekProvider);
    final mealPlanAsync = ref.watch(mealPlanProvider);
    final templatePlanAsync = ref.watch(templateMealPlanProvider);
    final templateActive = ref.watch(templateModeProvider);
    final activeSlots = ref.watch(mealSlotsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 150,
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
                    const Row(
                      children: [
                        AppIcon(AppIcons.navPianoPasti, size: 26),
                        SizedBox(width: 8),
                        Text(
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
                    onPressed:
                        () =>
                            ref.read(selectedWeekProvider.notifier).state =
                                selectedWeek.subtract(const Duration(days: 7)),
                    icon: const Icon(Icons.chevron_left),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.mealPlanColor,
                      foregroundColor: Colors.white,
                      shape: const CircleBorder(),
                    ),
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
                    onPressed:
                        () =>
                            ref.read(selectedWeekProvider.notifier).state =
                                selectedWeek.add(const Duration(days: 7)),
                    icon: const Icon(Icons.chevron_right),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.mealPlanColor,
                      foregroundColor: Colors.white,
                      shape: const CircleBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Toggle piano fisso
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: GestureDetector(
                onTap: () {
                  final weekId = MealPlan.weekId(selectedWeek);
                  ref.read(templateModeProvider.notifier).toggle(weekId);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color:
                        templateActive
                            ? AppColors.mealPlanColorSurface
                            : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          templateActive
                              ? AppColors.mealPlanColor
                              : AppColors.divider,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.repeat_rounded,
                        color:
                            templateActive
                                ? AppColors.mealPlanColor
                                : AppColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              templateActive
                                  ? 'Piano fisso attivo'
                                  : 'Imposta come piano per tutte le settimane',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color:
                                    templateActive
                                        ? AppColors.mealPlanColor
                                        : AppColors.textPrimary,
                              ),
                            ),
                            if (templateActive)
                              const Text(
                                'Si ripete ogni settimana · tocca per disattivare',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: templateActive,
                        onChanged: (_) {
                          final weekId = MealPlan.weekId(selectedWeek);
                          ref
                              .read(templateModeProvider.notifier)
                              .toggle(weekId);
                        },
                        activeColor: AppColors.mealPlanColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Giorni della settimana (no scroll — tutti nella riga)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(
                children: List.generate(_days.length, (index) {
                  final isSelected = _selectedDay == index;
                  final dayDate = selectedWeek.subtract(
                    Duration(days: selectedWeek.weekday - 1 - index),
                  );
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDay = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.only(right: index < 6 ? 4 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          gradient:
                              isSelected ? AppColors.mealPlanGradient : null,
                          color: isSelected ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6,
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
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color:
                                    isSelected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '${dayDate.day}',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color:
                                    isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Contenuto giorno selezionato
          mealPlanAsync.when(
            data: (mealPlan) {
              final templatePlan = templatePlanAsync.value;
              // Usa template se attivo e la settimana non ha dati
              final effectivePlan =
                  (mealPlan == null && templateActive && templatePlan != null)
                      ? templatePlan
                      : mealPlan;

              final dayKey = _days[_selectedDay];
              final dayPlan = effectivePlan?.days[dayKey];
              final meals = dayPlan?.meals ?? [];
              final totalNutrients = dayPlan?.totalNutrients;

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Riepilogo nutrienti giornalieri
                    if (totalNutrients != null && meals.isNotEmpty) ...[
                      _DailyNutrientCard(nutrients: totalNutrients),
                      const SizedBox(height: 16),
                    ],

                    // Header sezione pasti + bottone modifica
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pasti del giorno',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showEditSlotsSheet(context),
                          icon: const AppIcon(AppIcons.modifica, size: 15),
                          label: const Text(
                            'Modifica',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.mealPlanColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Pasti del giorno
                    ...activeSlots.map((slot) {
                      final meal =
                          meals.where((m) => m.type == slot.id).firstOrNull;

                      return _MealSection(
                        slot: slot,
                        meal: meal,
                        onAdd:
                            () => showAddMealSheet(
                              context,
                              dayKey: dayKey,
                              slot: slot,
                            ),
                        onDeleteItem:
                            (mealId) => ref
                                .read(mealPlanActionsProvider)
                                .removeMeal(dayKey, mealId),
                        onConsumeItem: (mealItem) async {
                          if (mealItem.type == MealItemType.recipe) {
                            // Consuma ricetta: scala ogni ingrediente dalla dispensa
                            final recipes =
                                ref.read(recipesProvider).value ?? [];
                            final recipe = recipes.firstWhereOrNull(
                              (r) => r.id == mealItem.recipeId,
                            );
                            if (recipe == null) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Ricetta non trovata'),
                                    backgroundColor: AppColors.warning,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                              return;
                            }
                            final pantry = ref.read(pantryProvider).value ?? [];
                            int scalati = 0;
                            for (final ing in recipe.ingredients) {
                              final pantryItem = pantry.firstWhereOrNull(
                                (f) =>
                                    f.name.toLowerCase() ==
                                    ing.foodName.toLowerCase(),
                              );
                              if (pantryItem != null) {
                                final newQty =
                                    pantryItem.quantity - ing.quantity;
                                if (newQty <= 0) {
                                  await ref
                                      .read(pantryActionsProvider)
                                      .deleteFood(pantryItem.id);
                                } else {
                                  await ref
                                      .read(pantryActionsProvider)
                                      .updateFoodQuantity(
                                        pantryItem.id,
                                        newQty,
                                      );
                                }
                                scalati++;
                              }
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    scalati > 0
                                        ? '${mealItem.name} consumato! ($scalati ingredienti scalati)'
                                        : '${mealItem.name}: nessun ingrediente trovato in dispensa',
                                  ),
                                  backgroundColor:
                                      scalati > 0
                                          ? AppColors.mealPlanColor
                                          : AppColors.warning,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          } else {
                            // Consuma alimento singolo
                            final pantry = ref.read(pantryProvider).value ?? [];
                            final pantryItem = pantry.firstWhereOrNull(
                              (f) =>
                                  f.name.toLowerCase() ==
                                  mealItem.name.toLowerCase(),
                            );
                            if (pantryItem != null) {
                              final newQty =
                                  pantryItem.quantity - mealItem.quantity;
                              if (newQty <= 0) {
                                await ref
                                    .read(pantryActionsProvider)
                                    .deleteFood(pantryItem.id);
                              } else {
                                await ref
                                    .read(pantryActionsProvider)
                                    .updateFoodQuantity(pantryItem.id, newQty);
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${mealItem.name} consumato!',
                                    ),
                                    backgroundColor: AppColors.mealPlanColor,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Alimento non trovato in dispensa',
                                    ),
                                    backgroundColor: AppColors.warning,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            }
                          }
                        },
                      );
                    }),

                    // Bottone esporta alla spesa
                    if (effectivePlan != null) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await ref
                                .read(mealPlanActionsProvider)
                                .exportToShoppingList(effectivePlan, dayKey);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Ingredienti mancanti aggiunti alla spesa!',
                                  ),
                                  backgroundColor: AppColors.shoppingColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.shoppingColor,
                              width: 2,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: Image.asset(
                            'assets/icons/general/carrello.png',
                            width: 20,
                            height: 20,
                          ),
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
            loading:
                () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
            error:
                (_, __) => const SliverFillRemaining(
                  child: Center(child: Text('Errore nel caricamento')),
                ),
          ),
        ],
      ),
    );
  }
}

// ── Sezione pasto ────────────────────────────────────────────

class _MealSection extends StatelessWidget {
  final MealSlot slot;
  final Meal? meal;
  final VoidCallback onAdd;
  final Function(String) onDeleteItem;
  final Function(MealItem) onConsumeItem;

  const _MealSection({
    required this.slot,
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
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          // Header pasto
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
            child: Row(
              children: [
                AppIcon(slot.icon, size: 22),
                const SizedBox(width: 10),
                Text(
                  slot.label,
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
                  icon: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.mealPlanColorDark,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      'assets/icons/actions/aggiungi.png',
                      width: 26,
                      height: 26,
                    ),
                  ),
                  iconSize: 30,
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
                    GestureDetector(
                      onTap: () => onConsumeItem(item),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Image.asset(
                          'assets/icons/general/ristorante.png',
                          width: 14,
                          height: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => onDeleteItem(meal!.id),
                      child: Image.asset(
                        'assets/icons/actions/cancella.png',
                        width: 22,
                        height: 22,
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

// ── Card nutrienti giornalieri ───────────────────────────────

class _DailyNutrientCard extends StatelessWidget {
  final Nutrients nutrients;

  const _DailyNutrientCard({required this.nutrients});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: AppColors.mealPlanGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.mealPlanColor.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Totale giornaliero',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _MacroBadge(
                label: 'Calorie',
                value: '${nutrients.calories.toInt()} kcal',
                iconPath: AppIcons.calorie,
              ),
              const SizedBox(width: 6),
              _MacroBadge(
                label: 'Proteine',
                value: '${nutrients.proteins.toStringAsFixed(1)}g',
                iconPath: AppIcons.proteine,
              ),
              const SizedBox(width: 6),
              _MacroBadge(
                label: 'Carboidrati',
                value: '${nutrients.carbs.toStringAsFixed(1)}g',
                iconPath: AppIcons.carboidrati,
              ),
              const SizedBox(width: 6),
              _MacroBadge(
                label: 'Grassi',
                value: '${nutrients.fats.toStringAsFixed(1)}g',
                iconPath: AppIcons.grassi,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroBadge extends StatelessWidget {
  final String label;
  final String value;
  final String iconPath;

  const _MacroBadge({
    required this.label,
    required this.value,
    required this.iconPath,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Image.asset(iconPath, width: 16, height: 16),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 9,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dialog modifica slot pasto ───────────────────────────────

class _EditSlotsSheet extends StatefulWidget {
  final List<MealSlot> currentSlots;
  final Function(List<MealSlot>) onSave;

  const _EditSlotsSheet({required this.currentSlots, required this.onSave});

  @override
  State<_EditSlotsSheet> createState() => _EditSlotsSheetState();
}

class _EditSlotsSheetState extends State<_EditSlotsSheet> {
  late List<MealSlot> _orderedSlots;
  final _newSlotController = TextEditingController();
  final _uuid = const Uuid();

  static const _standardIds = [
    'breakfast',
    'morning_snack',
    'lunch',
    'afternoon_snack',
    'dinner',
  ];
  static const _standardLabels = {
    'breakfast': 'Colazione',
    'morning_snack': 'Spuntino mattina',
    'lunch': 'Pranzo',
    'afternoon_snack': 'Spuntino pomeriggio',
    'dinner': 'Cena',
  };

  @override
  void initState() {
    super.initState();
    _orderedSlots = List.from(widget.currentSlots);
  }

  @override
  void dispose() {
    _newSlotController.dispose();
    super.dispose();
  }

  Set<String> get _enabledStandardIds =>
      _orderedSlots.where((s) => !s.isCustom).map((s) => s.id).toSet();

  List<String> get _disabledStandardIds =>
      _standardIds.where((id) => !_enabledStandardIds.contains(id)).toList();

  void _addCustomSlot() {
    final label = _newSlotController.text.trim();
    if (label.isEmpty) return;
    setState(() {
      _orderedSlots.add(
        MealSlot(id: 'custom_${_uuid.v4()}', label: label, isCustom: true),
      );
      _newSlotController.clear();
    });
  }

  void _enableStandard(String id) {
    setState(() {
      _orderedSlots.add(MealSlot(id: id, label: _standardLabels[id]!));
    });
  }

  void _removeSlot(String id) {
    setState(() {
      _orderedSlots.removeWhere((s) => s.id == id);
    });
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final slot = _orderedSlots.removeAt(oldIndex);
      _orderedSlots.insert(newIndex, slot);
    });
  }

  void _save() {
    widget.onSave(List.from(_orderedSlots));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final disabledStandards = _disabledStandardIds;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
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
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                const Text(
                  'Gestisci i pasti',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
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

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Tieni premuto e trascina ≡ per riordinare i pasti.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Lista riordinabile
          Expanded(
            child:
                _orderedSlots.isEmpty
                    ? const Center(
                      child: Text(
                        'Nessun pasto attivo',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppColors.textDisabled,
                        ),
                      ),
                    )
                    : ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _orderedSlots.length,
                      onReorder: _onReorder,
                      itemBuilder: (context, index) {
                        final slot = _orderedSlots[index];
                        return Container(
                          key: ValueKey(slot.id),
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.only(
                              left: 14,
                              right: 4,
                            ),
                            leading: AppIcon(slot.icon, size: 20),
                            title: Text(
                              slot.label,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    if (slot.isCustom) {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder:
                                            (ctx) => AlertDialog(
                                              backgroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              title: const Text(
                                                'Elimina pasto personalizzato',
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              content: Text(
                                                'Vuoi eliminare la sezione "${slot.label}"?',
                                                style: const TextStyle(
                                                  fontFamily: 'Poppins',
                                                ),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        ctx,
                                                        false,
                                                      ),
                                                  child: const Text(
                                                    'Annulla',
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      color:
                                                          AppColors
                                                              .textSecondary,
                                                    ),
                                                  ),
                                                ),
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        ctx,
                                                        true,
                                                      ),
                                                  style: TextButton.styleFrom(
                                                    backgroundColor: Colors.red,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Elimina',
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                      );
                                      if (confirmed == true)
                                        _removeSlot(slot.id);
                                    } else {
                                      _removeSlot(slot.id);
                                    }
                                  },
                                  child: Image.asset(
                                    AppIcons.cancella,
                                    width: 20,
                                    height: 20,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Icon(
                                      Icons.drag_handle_rounded,
                                      color: AppColors.textDisabled,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),

          // Pasti standard disabilitati (chip per riaggiungerli)
          if (disabledStandards.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Aggiungi pasto standard',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: disabledStandards.length,
                itemBuilder: (context, index) {
                  final id = disabledStandards[index];
                  return GestureDetector(
                    onTap: () => _enableStandard(id),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mealPlanColorSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.mealPlanColor,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add,
                            size: 14,
                            color: AppColors.mealPlanColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _standardLabels[id]!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.mealPlanColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // Campo aggiungi pasto personalizzato
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newSlotController,
                    decoration: InputDecoration(
                      hintText: 'Aggiungi un pasto personalizzato...',
                      hintStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textDisabled,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                    onSubmitted: (_) => _addCustomSlot(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _addCustomSlot,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.mealPlanGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // Bottone salva
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mealPlanColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Salva',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
