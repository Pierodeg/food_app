import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/food_item.dart';
import '../../../providers/pantry_provider.dart';
import '../../../data/services/open_food_facts_service.dart';
import '../../../data/services/expiry_database.dart';
import '../barcode_scanner_screen.dart';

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
  final _searchController = TextEditingController();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedCategory = 'Verdure';
  String _selectedUnit = 'g';
  bool _isSearching = false;

  bool _isFetchingNutrients = false;
  Nutrients? _fetchedNutrients;
  String? _fetchedProductName;

  DateTime? _customExpiryDate;

  final List<String> _categories = [
    'Carne', 'Pesce', 'Verdure', 'Frutta',
    'Cereali', 'Latticini', 'Legumi', 'Spezie', 'Altro',
  ];

  final List<String> _units = ['g', 'kg', 'ml', 'l', 'pz'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) return;
    setState(() => _isSearching = true);
    await ref.read(foodSearchProvider.notifier).searchByName(query);
    setState(() => _isSearching = false);
  }

  Future<void> _fetchNutrients(String name) async {
    if (name.trim().length < 3) {
      setState(() {
        _fetchedNutrients = null;
        _fetchedProductName = null;
      });
      return;
    }

    final suggestedUnit = ExpiryDatabase.getSuggestedUnit(name.trim());
    final suggestedCategory = ExpiryDatabase.getSuggestedCategory(name.trim());
    setState(() {
      _selectedUnit = suggestedUnit;
      _selectedCategory = suggestedCategory;
    });

    setState(() => _isFetchingNutrients = true);

    final service = OpenFoodFactsService();
    final results = await service.searchByName(name.trim());

    if (mounted) {
      if (results.isNotEmpty) {
        final best = results.first;
        setState(() {
          _fetchedNutrients = best.nutrients;
          _fetchedProductName = best.name;
          _isFetchingNutrients = false;
        });
      } else {
        setState(() {
          _fetchedNutrients = null;
          _fetchedProductName = null;
          _isFetchingNutrients = false;
        });
      }
    }
  }

  DateTime _getExpiryDate(String name, String category) {
    return _customExpiryDate ?? ExpiryDatabase.getExpiryDate(name, category);
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _customExpiryDate ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 3650)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.pantryColor,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _customExpiryDate = picked);
  }

  Future<void> _addFood(FoodItem item) async {
    final expiryDate = item.expiryDate ??
        ExpiryDatabase.getExpiryDate(item.name, item.category);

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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  // Bottom sheet conferma per tab Cerca
  void _showConfirmSheet(FoodItem item) {
    final quantityController = TextEditingController(text: '100');
    String selectedUnit = ExpiryDatabase.getSuggestedUnit(item.name);
    String selectedCategory = item.category.isNotEmpty
        ? item.category
        : ExpiryDatabase.getSuggestedCategory(item.name);
    DateTime? customExpiry;

    String formatDate(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheet) {
          final autoExpiry = ExpiryDatabase.getExpiryDate(item.name, selectedCategory);
          final expiryDate = customExpiry ?? autoExpiry;
          final diff = expiryDate.difference(DateTime.now());
          final daysLeft = diff.inHours > 0
              ? (diff.inHours / 24).ceil()
              : diff.inDays;

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        width: 40, height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.divider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Header prodotto
                    Row(
                      children: [
                        Container(
                          width: 48, height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.pantryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(
                            child: AppIcon(AppIcons.ingredienti, size: 24),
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

                    // Nutrienti in anteprima
                    Row(
                      children: [
                        _NutrientChip(
                          icon: AppIcons.calorie,
                          label: 'Kcal',
                          value: item.nutrients.calories.toInt().toString(),
                          color: AppColors.caloriesColor,
                        ),
                        _NutrientChip(
                          icon: AppIcons.proteine,
                          label: 'Prot',
                          value: item.nutrients.proteins.toStringAsFixed(1),
                          color: AppColors.proteinsColor,
                        ),
                        _NutrientChip(
                          icon: AppIcons.carboidrati,
                          label: 'Carbo',
                          value: item.nutrients.carbs.toStringAsFixed(1),
                          color: AppColors.carbsColor,
                        ),
                        _NutrientChip(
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
                              padding: const EdgeInsets.symmetric(horizontal: 12),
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
                                  items: ['g', 'kg', 'ml', 'l', 'pz']
                                      .map((u) => DropdownMenuItem(
                                            value: u,
                                            child: Text(u),
                                          ))
                                      .toList(),
                                  onChanged: (v) =>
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
                      children: _categories.map((cat) {
                        final isSelected = selectedCategory == cat;
                        return GestureDetector(
                          onTap: () => setSheet(() => selectedCategory = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? AppColors.pantryGradient
                                  : null,
                              color: isSelected ? null : AppColors.background,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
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
                        color: customExpiry != null
                            ? AppColors.carbsColor.withOpacity(0.08)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: customExpiry != null
                              ? AppColors.carbsColor.withOpacity(0.3)
                              : AppColors.divider,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text('⏱', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              customExpiry != null
                                  ? 'Personalizzata: ${formatDate(customExpiry!)}'
                                  : '⏱ Automatica: ${formatDate(autoExpiry)} ($daysLeft giorni)',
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
                                initialDate: customExpiry ??
                                    now.add(const Duration(days: 7)),
                                firstDate: now,
                                lastDate:
                                    now.add(const Duration(days: 3650)),
                                builder: (context, child) => Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: AppColors.pantryColor,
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
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.pantryColor.withOpacity(0.15),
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
                              onTap: () =>
                                  setSheet(() => customExpiry = null),
                              child: const Icon(Icons.refresh,
                                  size: 16,
                                  color: AppColors.textSecondary),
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
                            quantity: double.tryParse(
                                    quantityController.text) ??
                                100,
                            unit: selectedUnit,
                            category: selectedCategory,
                            nutrients: item.nutrients,
                            barcode: item.barcode,
                            expiryDate: expiryDate,
                            addedAt: DateTime.now(),
                          );
                          Navigator.pop(context);
                          await _addFood(food);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.pantryColor,
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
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

  Future<void> _addManual() async {
    if (_nameController.text.isEmpty || _quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Compila tutti i campi!'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    final expiryDate = _getExpiryDate(name, _selectedCategory);

    final item = FoodItem(
      id: '',
      name: name,
      quantity: double.tryParse(_quantityController.text) ?? 0,
      unit: _selectedUnit,
      category: _selectedCategory,
      nutrients: _fetchedNutrients ??
          Nutrients(calories: 0, proteins: 0, carbs: 0, fats: 0, fiber: 0),
      expiryDate: expiryDate,
      addedAt: DateTime.now(),
    );

    await _addFood(item);
  }

  String _expiryPreviewText() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return '';
    if (_customExpiryDate != null) {
      return 'Scadenza personalizzata: ${_formatDate(_customExpiryDate!)}';
    }
    final days = ExpiryDatabase.getDaysForFood(name, _selectedCategory);
    final date = DateTime.now().add(Duration(days: days));
    return '⏱ Scadenza automatica: ${_formatDate(date)} ($days giorni)';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(foodSearchProvider);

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
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        gradient: AppColors.pantryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: AppIcon(AppIcons.navDispensa, size: 20),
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
                        width: 40, height: 40,
                        decoration: BoxDecoration(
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

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // TAB 1 — Ricerca
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: TextField(
                            controller: _searchController,
                            onSubmitted: _search,
                            style: const TextStyle(fontFamily: 'Poppins'),
                            decoration: InputDecoration(
                              hintText: 'Es. Pollo, Pasta, Broccoli...',
                              prefixIcon: const Icon(Icons.search,
                                  color: AppColors.textDisabled),
                              suffixIcon: _isSearching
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
                                  : IconButton(
                                      icon: const Icon(Icons.send,
                                          color: AppColors.pantryColor),
                                      onPressed: () =>
                                          _search(_searchController.text),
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
                        Expanded(
                          child: searchResults.when(
                            data: (items) {
                              if (items.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      const AppIcon(AppIcons.cerca, size: 48),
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return Container(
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
                                                .pantryColorSurface,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Center(
                                            child: AppIcon(AppIcons.ingredienti, size: 20),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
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
                                                '${item.nutrients.calories.toInt()} kcal · ${item.nutrients.proteins.toStringAsFixed(1)}g prot',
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
                                        // Bottone + apre il bottom sheet
                                        GestureDetector(
                                          onTap: () =>
                                              _showConfirmSheet(item),
                                          child: Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              gradient:
                                                  AppColors.pantryGradient,
                                              borderRadius:
                                                  BorderRadius.circular(10),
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
                            loading: () => const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.pantryColor),
                            ),
                            error: (_, __) => const Center(
                              child: Text('Errore nella ricerca'),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // TAB 2 — Manuale
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nome alimento',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _nameController,
                                  onChanged: (value) {
                                    setState(() {});
                                    if (value.trim().length >= 2) {
                                      final unit =
                                          ExpiryDatabase.getSuggestedUnit(
                                              value.trim());
                                      final category = ExpiryDatabase
                                          .getSuggestedCategory(
                                              value.trim());
                                      setState(() {
                                        _selectedUnit = unit;
                                        _selectedCategory = category;
                                      });
                                    }
                                  },
                                  style: const TextStyle(
                                      fontFamily: 'Poppins'),
                                  decoration: InputDecoration(
                                    hintText: 'Es. Petto di pollo',
                                    filled: true,
                                    fillColor: AppColors.background,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () =>
                                    _fetchNutrients(_nameController.text),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.pantryGradient,
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: _isFetchingNutrients
                                      ? const Padding(
                                          padding: EdgeInsets.all(12),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.auto_awesome,
                                          color: Colors.white,
                                          size: 22,
                                        ),
                                ),
                              ),
                            ],
                          ),

                          if (_fetchedNutrients != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.pantryColor
                                    .withOpacity(0.08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.pantryColor
                                      .withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.check_circle,
                                          color: AppColors.pantryColor,
                                          size: 16),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Nutrienti trovati per "$_fetchedProductName"',
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.pantryColor,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => setState(() {
                                          _fetchedNutrients = null;
                                          _fetchedProductName = null;
                                        }),
                                        child: const Icon(Icons.close,
                                            color:
                                                AppColors.textSecondary,
                                            size: 16),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      _NutrientChip(
                                        icon: AppIcons.calorie,
                                        label: 'Kcal',
                                        value: _fetchedNutrients!
                                            .calories
                                            .toInt()
                                            .toString(),
                                        color: AppColors.caloriesColor,
                                      ),
                                      _NutrientChip(
                                        icon: AppIcons.proteine,
                                        label: 'Prot',
                                        value: _fetchedNutrients!
                                            .proteins
                                            .toStringAsFixed(1),
                                        color: AppColors.proteinsColor,
                                      ),
                                      _NutrientChip(
                                        icon: AppIcons.carboidrati,
                                        label: 'Carbo',
                                        value: _fetchedNutrients!.carbs
                                            .toStringAsFixed(1),
                                        color: AppColors.carbsColor,
                                      ),
                                      _NutrientChip(
                                        icon: AppIcons.grassi,
                                        label: 'Grassi',
                                        value: _fetchedNutrients!.fats
                                            .toStringAsFixed(1),
                                        color: AppColors.fatsColor,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Valori per 100g · da Open Food Facts',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10,
                                      color: AppColors.textDisabled,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          if (!_isFetchingNutrients &&
                              _fetchedNutrients == null &&
                              _nameController.text.length >= 3) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Premi AI per cercare i valori nutrizionali',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: AppColors.textDisabled,
                              ),
                            ),
                          ],

                          const SizedBox(height: 16),

                          if (_nameController.text.trim().isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _customExpiryDate != null
                                    ? AppColors.carbsColor.withOpacity(0.08)
                                    : AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _customExpiryDate != null
                                      ? AppColors.carbsColor
                                          .withOpacity(0.3)
                                      : AppColors.divider,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Text('⏱',
                                      style: TextStyle(fontSize: 16)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _expiryPreviewText(),
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _pickExpiryDate,
                                    child: Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.pantryColor
                                            .withOpacity(0.15),
                                        borderRadius:
                                            BorderRadius.circular(8),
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
                                  if (_customExpiryDate != null) ...[
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      onTap: () => setState(
                                          () => _customExpiryDate = null),
                                      child: const Icon(Icons.refresh,
                                          size: 16,
                                          color: AppColors.textSecondary),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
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
                                      controller: _quantityController,
                                      keyboardType: TextInputType.number,
                                      style: const TextStyle(
                                          fontFamily: 'Poppins'),
                                      decoration: InputDecoration(
                                        hintText: '0',
                                        filled: true,
                                        fillColor: AppColors.background,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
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
                                        horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius:
                                          BorderRadius.circular(16),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _selectedUnit,
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          color: AppColors.textPrimary,
                                        ),
                                        items: _units
                                            .map((u) => DropdownMenuItem(
                                                  value: u,
                                                  child: Text(u),
                                                ))
                                            .toList(),
                                        onChanged: (v) => setState(
                                            () => _selectedUnit = v!),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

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
                            children: _categories.map((cat) {
                              final isSelected = _selectedCategory == cat;
                              return GestureDetector(
                                onTap: () => setState(
                                    () => _selectedCategory = cat),
                                child: AnimatedContainer(
                                  duration:
                                      const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: isSelected
                                        ? AppColors.pantryGradient
                                        : null,
                                    color: isSelected
                                        ? null
                                        : AppColors.background,
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    cat,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textSecondary,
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
                              onPressed: _addManual,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.pantryColor,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16),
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

class _NutrientChip extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _NutrientChip({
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
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            AppIcon(icon, size: 14),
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