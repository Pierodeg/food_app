import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/food_item.dart';
import '../../../data/services/expiry_database.dart';
import '../../../data/services/limits_service.dart';
import '../../../providers/pantry_provider.dart';
import '../../../providers/profile_provider.dart';
import '../barcode_scanner_screen.dart';
import 'add_food_search_tab.dart';
import 'add_food_manual_tab.dart';

void showAddFoodSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddFoodSheet(),
  );
}

class _AddFoodSheet extends ConsumerStatefulWidget {
  const _AddFoodSheet();

  @override
  ConsumerState<_AddFoodSheet> createState() => _AddFoodSheetState();
}

class _AddFoodSheetState extends ConsumerState<_AddFoodSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(foodSearchProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _addFood(FoodItem item) async {
    // Controllo limite dispensa
    final pantryItems = ref.read(pantryProvider).valueOrNull ?? [];
    final limitsService = ref.read(limitsServiceProvider);
    final profile = ref.read(profileProvider).valueOrNull;
    final isPremium = profile?.isPremium ?? false;

    if (!limitsService.canAddPantryItem(pantryItems.length, isPremium)) {
      if (mounted) {
        await showLimitBottomSheet(
          context,
          title: 'Limite dispensa raggiunto',
          description:
              'Puoi aggiungere al massimo ${LimitsService.maxPantryFree} alimenti con il piano gratuito. Passa a Premium per una dispensa illimitata.',
        );
      }
      return;
    }

    final expiryDate =
        item.expiryDate ?? ExpiryDatabase.getExpiryDate(item.name, item.category);

    final itemWithExpiry = FoodItem(
      id: item.id,
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
      category: item.category,
      nutrients: item.nutrients,
      barcode: item.barcode,
      expiryDate: expiryDate,
      addedAt: item.addedAt,
    );

    await ref.read(pantryActionsProvider).addFood(itemWithExpiry);

    if (mounted) {
      Navigator.pop(context);
      final diff = expiryDate.difference(DateTime.now());
      final daysLeft =
          diff.inHours > 0 ? (diff.inHours / 24).ceil() : diff.inDays;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.name} aggiunto! Scade tra $daysLeft giorni'),
          backgroundColor: AppColors.pantryColor,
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
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppColors.pantryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: AppIcon(AppIcons.verdure,
                            size: 20, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Aggiungi Alimento',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BarcodeScannerScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          // ignore: deprecated_member_use
                          color: AppColors.pantryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.qr_code_scanner,
                          color: AppColors.pantryColor,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),

              // TabBar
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
                      gradient: AppColors.pantryGradient,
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
                      Tab(text: 'Cerca'),
                      Tab(text: 'Manuale'),
                    ],
                  ),
                ),
              ),

              // TabBarView
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    AddFoodSearchTab(onFoodAdded: _addFood),
                    AddFoodManualTab(onFoodAdded: _addFood),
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
