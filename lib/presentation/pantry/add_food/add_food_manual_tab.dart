import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_icons.dart';
import '../../../data/models/food_item.dart';
import '../../../data/services/expiry_database.dart';
import '../../../data/services/open_food_facts_service.dart';
import 'widgets/nutrient_chip.dart';

class AddFoodManualTab extends ConsumerStatefulWidget {
  final Future<void> Function(FoodItem) onFoodAdded;

  const AddFoodManualTab({super.key, required this.onFoodAdded});

  @override
  ConsumerState<AddFoodManualTab> createState() => _AddFoodManualTabState();
}

class _AddFoodManualTabState extends ConsumerState<AddFoodManualTab> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedCategory = 'Verdure';
  String _selectedUnit = 'g';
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
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _fetchNutrients(String name) async {
    if (name.trim().length < 3) {
      setState(() {
        _fetchedNutrients = null;
        _fetchedProductName = null;
      });
      return;
    }

    setState(() {
      _selectedUnit = ExpiryDatabase.getSuggestedUnit(name.trim());
      _selectedCategory = ExpiryDatabase.getSuggestedCategory(name.trim());
      _isFetchingNutrients = true;
    });

    final results = await OpenFoodFactsService().searchByName(name.trim());

    if (mounted) {
      setState(() {
        if (results.isNotEmpty) {
          _fetchedNutrients = results.first.nutrients;
          _fetchedProductName = results.first.name;
        } else {
          _fetchedNutrients = null;
          _fetchedProductName = null;
        }
        _isFetchingNutrients = false;
      });
    }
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
              primary: AppColors.pantryColor),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _customExpiryDate = picked);
  }

  String _expiryPreviewText() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return '';
    if (_customExpiryDate != null) {
      return 'Personalizzata: ${_formatDate(_customExpiryDate!)}';
    }
    final days = ExpiryDatabase.getDaysForFood(name, _selectedCategory);
    final date = DateTime.now().add(Duration(days: days));
    return 'Automatica: ${_formatDate(date)} ($days giorni)';
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';

  Future<void> _submit() async {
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
    final expiryDate = _customExpiryDate ??
        ExpiryDatabase.getExpiryDate(name, _selectedCategory);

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

    await widget.onFoodAdded(item);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nome
          const Text('Nome alimento',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              )),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  onChanged: (value) {
                    setState(() {});
                    if (value.trim().length >= 3) {
                      setState(() {
                        _selectedUnit =
                            ExpiryDatabase.getSuggestedUnit(value.trim());
                        _selectedCategory =
                            ExpiryDatabase.getSuggestedCategory(value.trim());
                      });
                    }
                  },
                  style: const TextStyle(fontFamily: 'Poppins'),
                  decoration: InputDecoration(
                    hintText: 'Es. Petto di pollo',
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _fetchNutrients(_nameController.text),
                child: Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    gradient: AppColors.pantryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _isFetchingNutrients
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome,
                          color: Colors.white, size: 22),
                ),
              ),
            ],
          ),

          // Card nutrienti
          if (_fetchedNutrients != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.pantryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.pantryColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: AppColors.pantryColor, size: 16),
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
                            color: AppColors.textSecondary, size: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      NutrientChip(
                        icon: AppIcons.calorie, label: 'Kcal',
                        value: _fetchedNutrients!.calories.toInt().toString(),
                        color: AppColors.caloriesColor,
                      ),
                      NutrientChip(
                        icon: AppIcons.proteine, label: 'Prot',
                        value: _fetchedNutrients!.proteins.toStringAsFixed(1),
                        color: AppColors.proteinsColor,
                      ),
                      NutrientChip(
                        icon: AppIcons.carboidrati, label: 'Carbo',
                        value: _fetchedNutrients!.carbs.toStringAsFixed(1),
                        color: AppColors.carbsColor,
                      ),
                      NutrientChip(
                        icon: AppIcons.grassi, label: 'Grassi',
                        value: _fetchedNutrients!.fats.toStringAsFixed(1),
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
                        color: AppColors.textDisabled),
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
              'Premi il pulsante AI per cercare i valori nutrizionali',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textDisabled),
            ),
          ],

          const SizedBox(height: 16),

          // Preview scadenza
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
                      _expiryPreviewText(),
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.textSecondary),
                    ),
                  ),
                  GestureDetector(
                    onTap: _pickExpiryDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.pantryColor.withOpacity(0.15),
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
                  if (_customExpiryDate != null) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _customExpiryDate = null),
                      child: const Icon(Icons.refresh,
                          size: 16, color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Quantità + Unità
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Quantità',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        )),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontFamily: 'Poppins'),
                      decoration: InputDecoration(
                        hintText: '0',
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
                  const Text('Unità',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      )),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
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
                        onChanged: (v) =>
                            setState(() => _selectedUnit = v!),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Categoria
          const Text('Categoria',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              )),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((cat) {
              final isSelected = _selectedCategory == cat;
              return GestureDetector(
                onTap: () =>
                    setState(() => _selectedCategory = cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient:
                        isSelected ? AppColors.pantryGradient : null,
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
          const SizedBox(height: 24),

          // Bottone aggiungi
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.pantryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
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
    );
  }
}