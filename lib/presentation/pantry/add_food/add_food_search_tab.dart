import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/food_item.dart';
import '../../../data/services/expiry_database.dart';
import '../../../providers/pantry_provider.dart';
import 'widgets/nutrient_chip.dart';

class AddFoodSearchTab extends ConsumerStatefulWidget {
  final Future<void> Function(FoodItem) onFoodAdded;

  const AddFoodSearchTab({super.key, required this.onFoodAdded});

  @override
  ConsumerState<AddFoodSearchTab> createState() => _AddFoodSearchTabState();
}

class _AddFoodSearchTabState extends ConsumerState<AddFoodSearchTab> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  final List<String> _categories = [
    'Carne',
    'Pesce',
    'Verdure',
    'Frutta',
    'Cereali',
    'Latticini',
    'Legumi',
    'Spezie',
    'Altro',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String query, {bool localOnly = false}) async {
    if (query.isEmpty) return;
    setState(() => _isSearching = true);

    if (localOnly) {
      await ref.read(foodSearchProvider.notifier).searchLocalOnly(query);
    } else {
      await ref.read(foodSearchProvider.notifier).searchByName(query);
    }

    setState(() => _isSearching = false);
  }

  void _showConfirmSheet(FoodItem item) {
    final quantityController = TextEditingController(text: '100');
    String selectedUnit = ExpiryDatabase.getSuggestedUnit(item.name);
    String selectedCategory =
        item.category.isNotEmpty
            ? item.category
            : ExpiryDatabase.getSuggestedCategory(item.name);
    DateTime? customExpiry;

    String formatDate(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => StatefulBuilder(
            builder: (context, setSheet) {
              final autoExpiry = ExpiryDatabase.getExpiryDate(
                item.name,
                selectedCategory,
              );
              final expiryDate = customExpiry ?? autoExpiry;
              final diff = expiryDate.difference(DateTime.now());
              final daysLeft =
                  diff.inHours > 0 ? (diff.inHours / 24).ceil() : diff.inDays;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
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

                        // Header
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.pantryColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Center(
                                child: AppIcon(AppIcons.ingredienti, size: 24, color: AppColors.pantryColor),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const Text(
                                    'da Open Food Facts',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Nutrienti sola lettura
                        Row(
                          children: [
                            NutrientChip(
                              icon: AppIcons.calorie,
                              label: 'Kcal',
                              value: item.nutrients.calories.toInt().toString(),
                              color: AppColors.caloriesColor,
                            ),
                            NutrientChip(
                              icon: AppIcons.proteine,
                              label: 'Prot',
                              value: item.nutrients.proteins.toStringAsFixed(1),
                              color: AppColors.proteinsColor,
                            ),
                            NutrientChip(
                              icon: AppIcons.carboidrati,
                              label: 'Carbo',
                              value: item.nutrients.carbs.toStringAsFixed(1),
                              color: AppColors.carbsColor,
                            ),
                            NutrientChip(
                              icon: AppIcons.grassi,
                              label: 'Grassi',
                              value: item.nutrients.fats.toStringAsFixed(1),
                              color: AppColors.fatsColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Valori per 100g · sola lettura',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            color: AppColors.textDisabled,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Quantità + Unità
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Quantità',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: quantityController,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: AppColors.background,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Unità',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedUnit,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        color: AppColors.textPrimary,
                                      ),
                                      items:
                                          ['g', 'kg', 'ml', 'l', 'pz']
                                              .map(
                                                (u) => DropdownMenuItem(
                                                  value: u,
                                                  child: Text(u),
                                                ),
                                              )
                                              .toList(),
                                      onChanged:
                                          (v) =>
                                              setSheet(() => selectedUnit = v!),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Categoria
                        const Text(
                          'Categoria',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              _categories.map((cat) {
                                final isSelected = selectedCategory == cat;
                                return GestureDetector(
                                  onTap:
                                      () => setSheet(
                                        () => selectedCategory = cat,
                                      ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient:
                                          isSelected
                                              ? AppColors.pantryGradient
                                              : null,
                                      color:
                                          isSelected
                                              ? null
                                              : AppColors.background,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      cat,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            isSelected
                                                ? Colors.white
                                                : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),
                        const SizedBox(height: 16),

                        // Scadenza
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                customExpiry != null
                                    ? AppColors.carbsColor.withOpacity(0.08)
                                    : AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  customExpiry != null
                                      ? AppColors.carbsColor.withOpacity(0.3)
                                      : AppColors.divider,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.timer_outlined, size: 16, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  customExpiry != null
                                      ? 'Personalizzata: ${formatDate(customExpiry!)}'
                                      : 'Automatica: ${formatDate(autoExpiry)} ($daysLeft giorni)',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  final now = DateTime.now();
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        customExpiry ??
                                        now.add(const Duration(days: 7)),
                                    firstDate: now,
                                    lastDate: now.add(
                                      const Duration(days: 3650),
                                    ),
                                    builder:
                                        (context, child) => Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary:
                                                      AppColors.pantryColor,
                                                ),
                                          ),
                                          child: child!,
                                        ),
                                  );
                                  if (picked != null) {
                                    setSheet(() => customExpiry = picked);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.pantryColor.withOpacity(
                                      0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Modifica',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.pantryColor,
                                    ),
                                  ),
                                ),
                              ),
                              if (customExpiry != null) ...[
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap:
                                      () => setSheet(() => customExpiry = null),
                                  child: const Icon(
                                    Icons.refresh,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Bottone aggiungi
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              final food = FoodItem(
                                id: item.id,
                                name: item.name,
                                quantity:
                                    double.tryParse(quantityController.text) ??
                                    100,
                                unit: selectedUnit,
                                category: selectedCategory,
                                nutrients: item.nutrients,
                                barcode: item.barcode,
                                expiryDate: expiryDate,
                                addedAt: DateTime.now(),
                              );
                              Navigator.pop(context);
                              await widget.onFoodAdded(food);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.pantryColor,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Aggiungi alla Dispensa',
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
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(foodSearchProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onSubmitted: (value) => _search(value, localOnly: false),
            onChanged: (value) {
              setState(() {});
              if (value.trim().length >= 4) {
                _search(value.trim(), localOnly: true);
              } else if (value.trim().isEmpty) {
                ref.read(foodSearchProvider.notifier).reset();
              }
            },
            style: const TextStyle(fontFamily: 'Poppins'),
            decoration: InputDecoration(
              hintText: 'Es. Pollo, Pasta, Broccoli...',
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textDisabled,
              ),
              suffixIcon:
                  _searchController.text.isNotEmpty
                      ? IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: AppColors.textDisabled,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(foodSearchProvider.notifier).reset();
                          setState(() {});
                        },
                      )
                      : _isSearching
                      ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.pantryColor,
                          ),
                        ),
                      )
                      : null,
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: searchResults.when(
            data: (items) {
              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AppIcon(AppIcons.cerca, size: 48, color: AppColors.textDisabled),
                      const SizedBox(height: 12),
                      Text(
                        _searchController.text.isEmpty
                            ? 'Cerca un alimento'
                            : 'Nessun risultato',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Scrivi il nome e premi invio',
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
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
                            child: AppIcon(AppIcons.ingredienti, size: 20, color: AppColors.pantryColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${item.nutrients.calories.toInt()} kcal · ${item.nutrients.proteins.toStringAsFixed(1)}g prot',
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
                          onTap: () => _showConfirmSheet(item),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: AppColors.pantryGradient,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            loading:
                () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.pantryColor,
                  ),
                ),
            error: (_, __) => const Center(child: Text('Errore nella ricerca')),
          ),
        ),
      ],
    );
  }
}
