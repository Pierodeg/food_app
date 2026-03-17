import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/constants/app_icons.dart';
import '../../data/models/food_item.dart';
import '../../data/models/user_profile.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/profile_provider.dart';
import '../pantry/widgets/nutrition_stats_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback? onGoToRecipes;
  final VoidCallback? onGoToPantry;
  const HomeScreen({super.key, this.onGoToRecipes, this.onGoToPantry});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final pantryAsync = ref.watch(pantryProvider);
    final profileAsync = ref.watch(profileProvider);

    final now = DateTime.now();
    final weekdays = [
      'Lunedì', 'Martedì', 'Mercoledì', 'Giovedì',
      'Venerdì', 'Sabato', 'Domenica'
    ];
    final months = [
      'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
      'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'
    ];
    final dateString =
        '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';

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
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.homeGradient,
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
                    profileAsync.when(
                      data: (profile) => Row(
                        children: [
                          Text(
                            'Ciao, ${profile?.name.split(' ').first ?? 'Utente'}!',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const AppIcon(AppIcons.saluto, size: 22, color: Colors.white),
                        ],
                      ),
                      loading: () => const Row(
                        children: [
                          Text(
                            'Ciao!',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 8),
                          AppIcon(AppIcons.saluto, size: 22, color: Colors.white),
                        ],
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateString,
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

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Obiettivo giornaliero
          SliverToBoxAdapter(
            child: profileAsync.when(
              data: (profile) {
                if (profile == null) return const _EmptyGoalsCard();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _GoalProgressCard(profile: profile),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Riepilogo dispensa
          SliverToBoxAdapter(
            child: pantryAsync.when(
              data: (items) => NutritionStatsCard(items: items, showEmptyState: true),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Alimenti in scadenza
          SliverToBoxAdapter(
            child: pantryAsync.when(
              data: (items) => _ExpiringCard(
                items: items,
                onTap: widget.onGoToPantry,
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Banner ricette
          SliverToBoxAdapter(
            child: pantryAsync.when(
              data: (items) => _RecipesBannerCard(
                itemCount: items.length,
                onTap: widget.onGoToRecipes,
              ),
              loading: () => _RecipesBannerCard(itemCount: 0, onTap: widget.onGoToRecipes),
              error: (_, __) => _RecipesBannerCard(itemCount: 0, onTap: widget.onGoToRecipes),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

// ─── Card obiettivi vuota (nuovo utente) ──────────────────────
class _EmptyGoalsCard extends StatelessWidget {
  const _EmptyGoalsCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.homeColorSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: AppIcon(AppIcons.obiettivo, size: 22, color: AppColors.homeColor),
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Obiettivi Giornalieri',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Apri il profilo per impostare i tuoi obiettivi nutrizionali',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Card obiettivo giornaliero ───────────────────────────────
class _GoalProgressCard extends ConsumerWidget {
  final dynamic profile;
  const _GoalProgressCard({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = profile.goals;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  AppIcon(AppIcons.obiettivo, size: 18, color: AppColors.textPrimary),
                  SizedBox(width: 6),
                  Text(
                    'Obiettivi Giornalieri',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _showEditGoals(context, ref),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.homeColorSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Modifica →',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.homeColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _GoalChip(
                icon: AppIcons.calorie,
                label: 'Kcal',
                value: goals.calories.toInt().toString(),
                color: AppColors.caloriesColor,
              ),
              _GoalChip(
                icon: AppIcons.proteine,
                label: 'Prot',
                value: '${goals.proteins.toInt()}g',
                color: AppColors.proteinsColor,
              ),
              _GoalChip(
                icon: AppIcons.carboidrati,
                label: 'Carbo',
                value: '${goals.carbs.toInt()}g',
                color: AppColors.carbsColor,
              ),
              _GoalChip(
                icon: AppIcons.grassi,
                label: 'Grassi',
                value: '${goals.fats.toInt()}g',
                color: AppColors.fatsColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditGoals(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditGoalsSheet(profile: profile),
    );
  }
}

class _GoalChip extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _GoalChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            AppIcon(icon, size: 14, color: color),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 9,
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Card alimenti in scadenza ────────────────────────────────
class _ExpiringCard extends StatelessWidget {
  final List<FoodItem> items;
  final VoidCallback? onTap;
  const _ExpiringCard({required this.items, this.onTap});

  @override
  Widget build(BuildContext context) {
    final expiring = items.where((item) {
      if (item.expiryDate == null) return false;
      final diff = item.expiryDate!.difference(DateTime.now());
      final days = diff.inHours > 0
          ? (diff.inHours / 24).ceil()
          : diff.inDays;
      return days <= 3;
    }).toList()
      ..sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

    if (expiring.isEmpty) return const SizedBox.shrink();

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.error.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcons.avviso, size: 16, color: AppColors.error),
                  const SizedBox(width: 8),
                  Text(
                    '${expiring.length} aliment${expiring.length == 1 ? 'o' : 'i'} in scadenza',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Vai alla dispensa →',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.pantryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...expiring.take(3).map((item) {
                final diff =
                    item.expiryDate!.difference(DateTime.now());
                final days = diff.inHours > 0
                    ? (diff.inHours / 24).ceil()
                    : diff.inDays;
                final color = days <= 0
                    ? AppColors.error
                    : days == 1
                        ? const Color(0xFFE17055)
                        : const Color(0xFFFDCB6E);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: AppIcon(
                            AppIcons.category(item.category),
                            size: 22,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: color.withOpacity(0.3)),
                        ),
                        child: Text(
                          days <= 0
                              ? 'Scaduto'
                              : days == 1
                                  ? 'Domani'
                                  : '$days giorni',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

}

// ─── Banner ricette ───────────────────────────────────────────
class _RecipesBannerCard extends StatelessWidget {
  final int itemCount;
  final VoidCallback? onTap;

  const _RecipesBannerCard({
    required this.itemCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = itemCount == 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.recipeGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.recipeColor.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.piatto, size: 32, color: Colors.white),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEmpty ? 'Scopri le ricette AI' : 'Cosa cucino oggi?',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      isEmpty
                          ? 'Aggiungi ingredienti alla dispensa per ricette personalizzate'
                          : 'Scopri ricette con gli ingredienti che hai',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isEmpty ? 'Vai →' : 'Vai →',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Edit Goals Sheet ─────────────────────────────────────────
class _EditGoalsSheet extends ConsumerStatefulWidget {
  final dynamic profile;
  const _EditGoalsSheet({required this.profile});

  @override
  ConsumerState<_EditGoalsSheet> createState() => _EditGoalsSheetState();
}

class _EditGoalsSheetState extends ConsumerState<_EditGoalsSheet> {
  late TextEditingController _caloriesController;
  late TextEditingController _proteinsController;
  late TextEditingController _carbsController;
  late TextEditingController _fatsController;

  @override
  void initState() {
    super.initState();
    _caloriesController = TextEditingController(
        text: widget.profile.goals.calories.toInt().toString());
    _proteinsController = TextEditingController(
        text: widget.profile.goals.proteins.toInt().toString());
    _carbsController = TextEditingController(
        text: widget.profile.goals.carbs.toInt().toString());
    _fatsController = TextEditingController(
        text: widget.profile.goals.fats.toInt().toString());
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinsController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final goals = NutritionalGoals(
      calories: double.tryParse(_caloriesController.text) ?? 2000,
      proteins: double.tryParse(_proteinsController.text) ?? 150,
      carbs: double.tryParse(_carbsController.text) ?? 250,
      fats: double.tryParse(_fatsController.text) ?? 65,
    );
    await ref.read(profileActionsProvider).updateGoals(goals);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Obiettivi aggiornati!'),
          backgroundColor: AppColors.homeColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const Row(
              children: [
                AppIcon(AppIcons.obiettivo, size: 22, color: AppColors.textPrimary),
                SizedBox(width: 8),
                Text(
                  'Modifica Obiettivi',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _GoalInput(
              controller: _caloriesController,
              label: 'Calorie giornaliere',
              unit: 'kcal',
              color: AppColors.caloriesColor,
            ),
            const SizedBox(height: 10),
            _GoalInput(
              controller: _proteinsController,
              label: 'Proteine',
              unit: 'g',
              color: AppColors.proteinsColor,
            ),
            const SizedBox(height: 10),
            _GoalInput(
              controller: _carbsController,
              label: 'Carboidrati',
              unit: 'g',
              color: AppColors.carbsColor,
            ),
            const SizedBox(height: 10),
            _GoalInput(
              controller: _fatsController,
              label: 'Grassi',
              unit: 'g',
              color: AppColors.fatsColor,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.homeColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Salva Obiettivi',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final Color color;

  const _GoalInput({
    required this.controller,
    required this.label,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(fontFamily: 'Poppins'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          color: color,
          fontWeight: FontWeight.w600,
        ),
        suffixText: unit,
        suffixStyle: TextStyle(
          fontFamily: 'Poppins',
          color: color,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: color.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color.withOpacity(0.3), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: 2),
        ),
      ),
    );
  }
}