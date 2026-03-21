import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/constants/app_icons.dart';
import '../../data/models/food_item.dart';
import '../../providers/pantry_provider.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  final FoodItem foodItem;
  final bool openNutrients;

  const FoodDetailScreen({
    super.key,
    required this.foodItem,
    this.openNutrients = false, // default false
  });

  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  late FoodItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.foodItem;

    // Apre automaticamente modifica nutrienti se richiesto
    if (widget.openNutrients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _editNutrients();
      });
    }
  }

  String _getCategoryIcon(String category) => AppIcons.category(category);

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // Modifica scadenza
  Future<void> _editExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _item.expiryDate ?? now.add(const Duration(days: 7)),
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 3650)),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.pantryColor,
              ),
            ),
            child: child!,
          ),
    );

    if (picked != null) {
      final updated = FoodItem(
        id: _item.id,
        name: _item.name,
        quantity: _item.quantity,
        unit: _item.unit,
        category: _item.category,
        nutrients: _item.nutrients,
        barcode: _item.barcode,
        expiryDate: picked,
        addedAt: _item.addedAt,
      );
      await ref.read(pantryActionsProvider).updateFood(updated);
      setState(() => _item = updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Scadenza aggiornata: ${_formatDate(picked)}'),
            backgroundColor: AppColors.pantryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  // Modifica quantità e unità
  void _editQuantity() {
    final controller = TextEditingController(
      text: _item.quantity % 1 == 0
          ? _item.quantity.toInt().toString()
          : _item.quantity.toStringAsFixed(2),
    );
    String selectedUnit = _item.unit;
    const units = ['g', 'kg', 'ml', 'l', 'pz'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                const Text(
                  'Modifica Quantità',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        final current = double.tryParse(controller.text) ?? 0;
                        if (current >= 10) {
                          controller.text = (current - 10) % 1 == 0
                              ? (current - 10).toInt().toString()
                              : (current - 10).toStringAsFixed(2);
                        }
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.pantryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Image.asset('assets/icons/actions/rimuovi.png', width: 20, height: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                        decoration: InputDecoration(
                          suffixText: selectedUnit,
                          suffixStyle: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: AppColors.pantryColor,
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        final current = double.tryParse(controller.text) ?? 0;
                        final next = current + 10;
                        controller.text = next % 1 == 0
                            ? next.toInt().toString()
                            : next.toStringAsFixed(2);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.pantryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Image.asset('assets/icons/actions/aggiungi.png', width: 20, height: 20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Unità di misura',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: units.map((u) {
                    final selected = u == selectedUnit;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedUnit = u),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.pantryColor
                                : AppColors.pantryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            u,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : AppColors.pantryColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final newQty = double.tryParse(controller.text) ?? 0;
                      final updated = _item.copyWith(
                        quantity: newQty,
                        unit: selectedUnit,
                      );
                      await ref.read(pantryActionsProvider).updateFood(updated);
                      setState(() => _item = updated);
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Quantità aggiornata!'),
                            backgroundColor: AppColors.pantryColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.pantryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Salva',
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
        ),
      ),
    );
  }

  // Modifica nutrienti
  void _editNutrients() {
    final caloriesCtrl = TextEditingController(
      text: _item.nutrients.calories.toStringAsFixed(1),
    );
    final proteinsCtrl = TextEditingController(
      text: _item.nutrients.proteins.toStringAsFixed(1),
    );
    final carbsCtrl = TextEditingController(
      text: _item.nutrients.carbs.toStringAsFixed(1),
    );
    final fatsCtrl = TextEditingController(
      text: _item.nutrients.fats.toStringAsFixed(1),
    );
    final fiberCtrl = TextEditingController(
      text: _item.nutrients.fiber.toStringAsFixed(1),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  const SizedBox(height: 16),

                  const Text(
                    'Modifica Nutrienti',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text(
                    'Valori per 100g',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Campi nutrienti
                  _NutrientField(
                    icon: AppIcons.calorie,
                    label: 'Calorie',
                    unit: 'kcal',
                    controller: caloriesCtrl,
                    color: AppColors.caloriesColor,
                  ),
                  const SizedBox(height: 10),
                  _NutrientField(
                    icon: AppIcons.proteine,
                    label: 'Proteine',
                    unit: 'g',
                    controller: proteinsCtrl,
                    color: AppColors.proteinsColor,
                  ),
                  const SizedBox(height: 10),
                  _NutrientField(
                    icon: AppIcons.carboidrati,
                    label: 'Carboidrati',
                    unit: 'g',
                    controller: carbsCtrl,
                    color: AppColors.carbsColor,
                  ),
                  const SizedBox(height: 10),
                  _NutrientField(
                    icon: AppIcons.grassi,
                    label: 'Grassi',
                    unit: 'g',
                    controller: fatsCtrl,
                    color: AppColors.fatsColor,
                  ),
                  const SizedBox(height: 10),
                  _NutrientField(
                    icon: AppIcons.fibre,
                    label: 'Fibre',
                    unit: 'g',
                    controller: fiberCtrl,
                    color: AppColors.fiberColor,
                  ),
                  const SizedBox(height: 24),

                  // Bottone salva
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final updated = FoodItem(
                          id: _item.id,
                          name: _item.name,
                          quantity: _item.quantity,
                          unit: _item.unit,
                          category: _item.category,
                          nutrients: Nutrients(
                            calories: double.tryParse(caloriesCtrl.text) ?? 0,
                            proteins: double.tryParse(proteinsCtrl.text) ?? 0,
                            carbs: double.tryParse(carbsCtrl.text) ?? 0,
                            fats: double.tryParse(fatsCtrl.text) ?? 0,
                            fiber: double.tryParse(fiberCtrl.text) ?? 0,
                          ),
                          barcode: _item.barcode,
                          expiryDate: _item.expiryDate,
                          addedAt: _item.addedAt,
                        );
                        await ref
                            .read(pantryActionsProvider)
                            .updateFood(updated);
                        setState(() => _item = updated);
                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Nutrienti aggiornati!'),
                              backgroundColor: AppColors.pantryColor,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.pantryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Salva Nutrienti',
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
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pantryAsync = ref.watch(pantryProvider);

    // Badge scadenza
    Widget expiryBadge() {
      if (_item.expiryDate == null) {
        return GestureDetector(
          onTap: _editExpiry,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.textDisabled.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: 6),
                Text(
                  'Aggiungi scadenza',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      final now = DateTime.now();
      final diff = _item.expiryDate!.difference(now);
      final daysLeft =
          diff.inHours > 0 ? (diff.inHours / 24).ceil() : diff.inDays;

      Color color;
      String iconPath;
      String label;

      if (daysLeft < 0) {
        color = AppColors.error;
        iconPath = AppIcons.scaduto;
        label = 'Scaduto';
      } else if (daysLeft == 0) {
        color = AppColors.error;
        iconPath = AppIcons.scaduto;
        label = 'Scade oggi';
      } else if (daysLeft <= 3) {
        color = const Color(0xFFE17055);
        iconPath = AppIcons.inScadenzaPresto;
        label = 'Scade tra $daysLeft giorni';
      } else if (daysLeft <= 7) {
        color = const Color(0xFFFDCB6E);
        iconPath = AppIcons.inScadenza;
        label = 'Scade tra $daysLeft giorni';
      } else {
        color = AppColors.pantryColor;
        iconPath = AppIcons.fresco;
        label = 'Scade tra $daysLeft giorni';
      }

      return GestureDetector(
        onTap: _editExpiry,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(iconPath, size: 14),
              const SizedBox(width: 6),
              Text(
                '$label · ${_formatDate(_item.expiryDate!)}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.edit, size: 12, color: color),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.pantryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.pantryGradient,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      AppIcon(_getCategoryIcon(_item.category), size: 72),
                      Text(
                        _item.name,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _item.category,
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
                  // Quantità
                  _SectionCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Quantità disponibile',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: _editQuantity,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.pantryGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_item.quantity % 1 == 0 ? _item.quantity.toInt() : _item.quantity.toStringAsFixed(2)} ${_item.unit}',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.edit, size: 14, color: Colors.white70),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Scadenza
                  _SectionCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Scadenza',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        expiryBadge(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Valori nutrizionali
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Valori Nutrizionali',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Per 100g',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      // Bottone modifica nutrienti
                      GestureDetector(
                        onTap: _editNutrients,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.pantryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.edit,
                                size: 14,
                                color: AppColors.pantryColor,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Modifica',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.pantryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Grid nutrienti
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.8,
                    children: [
                      _NutrientCard(
                        label: 'Calorie',
                        value: '${_item.nutrients.calories.toInt()}',
                        unit: 'kcal',
                        color: AppColors.caloriesColor,
                        icon: AppIcons.calorie,
                      ),
                      _NutrientCard(
                        label: 'Proteine',
                        value: _item.nutrients.proteins.toStringAsFixed(1),
                        unit: 'g',
                        color: AppColors.proteinsColor,
                        icon: AppIcons.proteine,
                      ),
                      _NutrientCard(
                        label: 'Carboidrati',
                        value: _item.nutrients.carbs.toStringAsFixed(1),
                        unit: 'g',
                        color: AppColors.carbsColor,
                        icon: AppIcons.carboidrati,
                      ),
                      _NutrientCard(
                        label: 'Grassi',
                        value: _item.nutrients.fats.toStringAsFixed(1),
                        unit: 'g',
                        color: AppColors.fatsColor,
                        icon: AppIcons.grassi,
                      ),
                      _NutrientCard(
                        label: 'Fibre',
                        value: _item.nutrients.fiber.toStringAsFixed(1),
                        unit: 'g',
                        color: AppColors.fiberColor,
                        icon: AppIcons.fibre,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Suggerimenti abbinamento
                  pantryAsync.when(
                    data: (pantry) {
                      final suggestions = ref
                          .read(pantryActionsProvider)
                          .getSuggestions(_item, pantry);

                      if (suggestions.isEmpty) return const SizedBox();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              AppIcon(AppIcons.ai, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Si abbina bene con',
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
                          ...suggestions.map(
                            (s) => _SectionCard(
                              child: Row(
                                children: [
                                  AppIcon(_getCategoryIcon(s.category), size: 28),
                                  const SizedBox(width: 12),
                                  Text(
                                    s.name,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const SizedBox(),
                    error: (_, __) => const SizedBox(),
                  ),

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

// Campo input nutriente nel bottom sheet
class _NutrientField extends StatelessWidget {
  final String icon;
  final String label;
  final String unit;
  final TextEditingController controller;
  final Color color;

  const _NutrientField({
    required this.icon,
    required this.label,
    required this.unit,
    required this.controller,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: AppIcon(icon, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          width: 100,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            decoration: InputDecoration(
              suffixText: unit,
              suffixStyle: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: color.withOpacity(0.7),
              ),
              filled: true,
              fillColor: color.withOpacity(0.08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      child: child,
    );
  }
}

class _NutrientCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;
  final String icon;

  const _NutrientCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              AppIcon(icon, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  unit,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: color.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
