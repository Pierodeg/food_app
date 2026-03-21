import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/constants/app_icons.dart';
import '../../data/models/food_item.dart';
import '../../providers/pantry_provider.dart';
import 'add_food/add_food_sheet.dart';
import 'food_detail_screen.dart';

class PantryScreen extends ConsumerStatefulWidget {
  const PantryScreen({super.key});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Tutti';

  final List<String> _categories = [
    'Tutti',
    'In scadenza',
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

  String _categoryIcon(String cat) {
    switch (cat) {
      case 'Carne': return AppIcons.carne;
      case 'Pesce': return AppIcons.pesce;
      case 'Verdure': return AppIcons.verdure;
      case 'Frutta': return AppIcons.frutta;
      case 'Cereali': return AppIcons.cereali;
      case 'Latticini': return AppIcons.latticini;
      case 'Legumi': return AppIcons.legumi;
      case 'Spezie': return AppIcons.spezie;
      case 'In scadenza': return AppIcons.avviso;
      default: return AppIcons.piatto;
    }
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'Carne': return const Color(0xFFE17055);
      case 'Pesce': return const Color(0xFF0984E3);
      case 'Verdure': return AppColors.pantryColor;
      case 'Frutta': return const Color(0xFFFFB347);
      case 'Cereali': return const Color(0xFFFDCB6E);
      case 'Latticini': return const Color(0xFF74B9FF);
      case 'Legumi': return const Color(0xFF00B894);
      case 'Spezie': return const Color(0xFFA29BFE);
      case 'In scadenza': return const Color(0xFFE17055);
      default: return AppColors.pantryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pantryAsync = ref.watch(pantryProvider);

    final initialFilter = ref.watch(pantryInitialFilterProvider);
    if (initialFilter != null && initialFilter != _selectedCategory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _selectedCategory = initialFilter);
        ref.read(pantryInitialFilterProvider.notifier).state = null;
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            floating: true,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.pantryGradient,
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
                        AppIcon(AppIcons.verdure, size: 26),
                        SizedBox(width: 8),
                        Text(
                          'La tua Dispensa',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    pantryAsync.when(
                      data:
                          (items) => Text(
                            '${items.length} alimenti disponibili',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged:
                    (value) =>
                        setState(() => _searchQuery = value.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Cerca alimento...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textDisabled,
                  ),
                  suffixIcon:
                      _searchQuery.isNotEmpty
                          ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: AppColors.textDisabled,
                            ),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                          : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _selectedCategory == category;
                  final catColor = _categoryColor(category);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = category),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? catColor : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            _categoryIcon(category),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            category,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textSecondary,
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

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          pantryAsync.when(
            data: (items) {
              var filtered =
                  items.where((item) {
                    final matchSearch =
                        _searchQuery.isEmpty ||
                        item.name.toLowerCase().contains(_searchQuery);

                    final matchCategory =
                        _selectedCategory == 'Tutti' ||
                        (_selectedCategory == 'In scadenza'
                            ? () {
                              if (item.expiryDate == null) return false;
                              final diff = item.expiryDate!.difference(
                                DateTime.now(),
                              );
                              final daysLeft =
                                  diff.inHours > 0
                                      ? (diff.inHours / 24).ceil()
                                      : diff.inDays;
                              return daysLeft <= 7;
                            }()
                            : item.category == _selectedCategory);

                    return matchSearch && matchCategory;
                  }).toList();

              // Ordina per scadenza quando filtro attivo
              if (_selectedCategory == 'In scadenza') {
                filtered.sort((a, b) {
                  if (a.expiryDate == null) return 1;
                  if (b.expiryDate == null) return -1;
                  return a.expiryDate!.compareTo(b.expiryDate!);
                });
              }

              if (filtered.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIcon(
                          _selectedCategory == 'In scadenza' ? AppIcons.successo : AppIcons.ingredienti,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _selectedCategory == 'In scadenza'
                              ? 'Tutto fresco!'
                              : items.isEmpty
                              ? 'La dispensa è vuota!'
                              : 'Nessun risultato',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _selectedCategory == 'In scadenza'
                              ? 'Nessun alimento in scadenza nei prossimi 7 giorni'
                              : items.isEmpty
                              ? 'Aggiungi il tuo primo alimento'
                              : 'Prova a cercare qualcos\'altro',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = filtered[index];
                    return _FoodItemCard(
                      item: item,
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => FoodDetailScreen(
                                    foodItem: item,
                                    openNutrients: false,
                                  ),
                            ),
                          ),
                      onDelete: () async {
                        ref.read(pantryActionsProvider).deleteFood(item.id);
                      },
                    );
                  }, childCount: filtered.length),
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

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_pantry',
        onPressed: () => showAddFoodSheet(context),
        backgroundColor: AppColors.pantryColor,
        elevation: 4,
        icon: Image.asset('assets/icons/actions/aggiungi.png', width: 24, height: 24),
        label: const Text(
          'Aggiungi',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _FoodItemCard extends ConsumerWidget {
  final FoodItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _FoodItemCard({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  Color get _categoryColor {
    switch (item.category) {
      case 'Carne':
        return const Color(0xFFE17055);
      case 'Pesce':
        return const Color(0xFF0984E3);
      case 'Verdure':
        return AppColors.pantryColor;
      case 'Frutta':
        return const Color(0xFFFFE66D);
      case 'Cereali':
        return const Color(0xFFFDCB6E);
      case 'Latticini':
        return const Color(0xFF74B9FF);
      case 'Legumi':
        return const Color(0xFF55EFC4);
      case 'Spezie':
        return const Color(0xFFA29BFE);
      default:
        return AppColors.textDisabled;
    }
  }

  String get _categoryIcon => AppIcons.category(item.category);

  // Badge scadenza
  Widget _expiryBadge() {
    if (item.expiryDate == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final diff = item.expiryDate!.difference(now);
    // Ceiling: 47 ore → 2 giorni, non 1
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
      label = '$daysLeft giorni';
    } else if (daysLeft <= 7) {
      color = const Color(0xFFFDCB6E);
      iconPath = AppIcons.inScadenza;
      label = '$daysLeft giorni';
    } else {
      color = AppColors.pantryColor;
      iconPath = AppIcons.fresco;
      label = '$daysLeft giorni';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(iconPath, size: 12),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatQuantity(double qty) {
    return qty % 1 == 0 ? qty.toInt().toString() : qty.toStringAsFixed(2);
  }

  void _showEditQuantitySheet(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(
      text: _formatQuantity(item.quantity),
    );
    String selectedUnit = item.unit;
    const units = ['g', 'kg', 'ml', 'l', 'pz'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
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
                Row(
                  children: [
                    AppIcon(_categoryIcon, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Modifica quantità',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        final current = double.tryParse(controller.text) ?? 0;
                        if (current >= 10) {
                          controller.text = _formatQuantity(current - 10);
                        }
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _categoryColor.withOpacity(0.1),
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
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                        decoration: InputDecoration(
                          suffixText: selectedUnit,
                          suffixStyle: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: _categoryColor,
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
                        controller.text = _formatQuantity(current + 10);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _categoryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Image.asset('assets/icons/actions/aggiungi.png',color: Colors.blueAccent, width: 20, height: 20),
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
                        onTap: () => setState(() => selectedUnit = u),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? _categoryColor : _categoryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            u,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : _categoryColor,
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
                    onPressed: () {
                      final newQty = double.tryParse(controller.text) ?? 0;
                      final updated = item.copyWith(
                        quantity: newQty,
                        unit: selectedUnit,
                      );
                      ref.read(pantryActionsProvider).updateFood(updated);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${item.name} aggiornato!'),
                          backgroundColor: AppColors.pantryColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _categoryColor,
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
            // Icona categoria
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _categoryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: AppIcon(_categoryIcon, size: 28),
              ),
            ),
            const SizedBox(width: 14),

            // Info alimento
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Badge scadenza su riga dedicata
                  if (item.expiryDate != null) ...[
                    _expiryBadge(),
                    const SizedBox(height: 4),
                  ],
                  // Nutrienti su riga separata
                  Row(
                    children: [
                      _NutrientChip(
                        value: '${item.nutrients.calories.toInt()} kcal',
                        color: AppColors.caloriesColor,
                      ),
                      const SizedBox(width: 6),
                      _NutrientChip(
                        value:
                            '${item.nutrients.proteins.toStringAsFixed(1)}g prot',
                        color: AppColors.proteinsColor,
                      ),
                    ],
                  ),

                  // Badge nutrienti mancanti
                  if (item.nutrients.calories == 0 &&
                      item.nutrients.proteins == 0 &&
                      item.nutrients.carbs == 0) ...[
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FoodDetailScreen(
                            foodItem: item,
                            openNutrients: true,
                          ),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.error.withOpacity(0.3),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(AppIcons.avviso, size: 12),
                            SizedBox(width: 3),
                            Text(
                              'Nutrienti mancanti',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Badge quantità
            GestureDetector(
              onTap: () => _showEditQuantitySheet(context, ref),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _categoryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_formatQuantity(item.quantity)}${item.unit}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _categoryColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Image.asset('assets/icons/actions/modifica.png', width: 12, height: 12),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Bottone elimina
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Text(
                      'Elimina alimento',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    content: Text(
                      'Vuoi eliminare ${item.name} dalla dispensa?',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textSecondary,
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Annulla',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onDelete();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${item.name} eliminato!',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              backgroundColor: AppColors.surface,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Elimina',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icons/actions/elimina.png',
                    width: 22,
                    height: 22,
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

class _NutrientChip extends StatelessWidget {
  final String value;
  final Color color;

  const _NutrientChip({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        value,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// serve alla home
final pantryInitialFilterProvider = StateProvider<String?>((ref) => null);
