import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/constants/app_icons.dart';
import '../../../data/models/food_item.dart';

class NutritionStatsCard extends StatelessWidget {
  final List<FoodItem> items;
  final bool showEmptyState;

  const NutritionStatsCard({super.key, required this.items, this.showEmptyState = false});

  double get _totalCalories => items.fold(
      0, (sum, i) => sum + (i.nutrients.calories * i.quantity / 100));
  double get _totalProteins => items.fold(
      0, (sum, i) => sum + (i.nutrients.proteins * i.quantity / 100));
  double get _totalCarbs => items.fold(
      0, (sum, i) => sum + (i.nutrients.carbs * i.quantity / 100));
  double get _totalFats => items.fold(
      0, (sum, i) => sum + (i.nutrients.fats * i.quantity / 100));
  double get _totalFiber => items.fold(
      0, (sum, i) => sum + (i.nutrients.fiber * i.quantity / 100));
  double get _macroTotal => _totalProteins + _totalCarbs + _totalFats;

  List<PieChartSectionData> _buildPieSections() {
    if (_macroTotal == 0) return [];
    final data = [
      (_totalProteins, AppColors.proteinsColor),
      (_totalCarbs, AppColors.carbsColor),
      (_totalFats, AppColors.fatsColor),
    ];
    return data.map((entry) {
      return PieChartSectionData(
        value: entry.$1,
        color: entry.$2,
        radius: 22.0,
        showTitle: false,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_totalCalories == 0) {
      if (!showEmptyState) return const SizedBox.shrink();
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.pantryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: AppIcon(AppIcons.calorie, size: 24, color: Colors.white),
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Statistiche Dispensa',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Aggiungi alimenti per visualizzare le statistiche nutrizionali',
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
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Theme(
          // Rimuove il divisore di default dell'ExpansionTile
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
          ),
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            // Header sempre visibile
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppColors.pantryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: AppIcon(AppIcons.calorie, size: 20, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Statistiche Dispensa',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            // Preview kcal sempre visibile anche da chiuso
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const AppIcon(AppIcons.calorie, size: 14, color: AppColors.caloriesColor),
                  const SizedBox(width: 4),
                  Text(
                    '${_totalCalories.toInt()} kcal totali',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            iconColor: AppColors.pantryColor,
            collapsedIconColor: AppColors.textSecondary,
            // Contenuto espandibile
            children: [
              // Grafico ciambella + legenda
              Row(
                children: [
                  SizedBox(
                    width: 130,
                    height: 130,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 38,
                            sections: _buildPieSections(),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _totalCalories.toInt().toString(),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              'kcal',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      children: [
                        _MacroRow(
                          icon: AppIcons.proteine,
                          label: 'Proteine',
                          value: _totalProteins,
                          color: AppColors.proteinsColor,
                          percentage: _macroTotal > 0
                              ? _totalProteins / _macroTotal
                              : 0,
                        ),
                        const SizedBox(height: 10),
                        _MacroRow(
                          icon: AppIcons.carboidrati,
                          label: 'Carboidrati',
                          value: _totalCarbs,
                          color: AppColors.carbsColor,
                          percentage: _macroTotal > 0
                              ? _totalCarbs / _macroTotal
                              : 0,
                        ),
                        const SizedBox(height: 10),
                        _MacroRow(
                          icon: AppIcons.grassi,
                          label: 'Grassi',
                          value: _totalFats,
                          color: AppColors.fatsColor,
                          percentage: _macroTotal > 0
                              ? _totalFats / _macroTotal
                              : 0,
                        ),
                        const SizedBox(height: 10),
                        _MacroRow(
                          icon: AppIcons.fibre,
                          label: 'Fibre',
                          value: _totalFiber,
                          color: AppColors.pantryColor,
                          percentage: _macroTotal > 0
                              ? _totalFiber / _macroTotal
                              : 0,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(color: AppColors.divider),
              const SizedBox(height: 16),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Distribuzione per categoria',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _CategoryBars(items: items),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Riga macro con barra progresso ──
class _MacroRow extends StatelessWidget {
  final String icon;
  final String label;
  final double value;
  final Color color;
  final double percentage;

  const _MacroRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppIcon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '${value.toStringAsFixed(1)}g',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage.clamp(0.0, 1.0),
            backgroundColor: color.withOpacity(0.12),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 5,
          ),
        ),
      ],
    );
  }
}

// ── Barre distribuzione categorie ──
class _CategoryBars extends StatelessWidget {
  final List<FoodItem> items;

  const _CategoryBars({required this.items});

  static const _categoryColors = {
    'Carne': Color(0xFFE17055),
    'Pesce': Color(0xFF0984E3),
    'Verdure': AppColors.pantryColor,
    'Frutta': Color(0xFFFFE66D),
    'Cereali': Color(0xFFFDCB6E),
    'Latticini': Color(0xFF74B9FF),
    'Legumi': Color(0xFF55EFC4),
    'Spezie': Color(0xFFA29BFE),
    'Altro': AppColors.textDisabled,
  };

  static const _categoryIcons = {
    'Carne': AppIcons.carne,
    'Pesce': AppIcons.pesce,
    'Verdure': AppIcons.verdure,
    'Frutta': AppIcons.frutta,
    'Cereali': AppIcons.cereali,
    'Latticini': AppIcons.latticini,
    'Legumi': AppIcons.legumi,
    'Spezie': AppIcons.spezie,
    'Altro': AppIcons.altro,
  };

  @override
  Widget build(BuildContext context) {
    final Map<String, int> counts = {};
    for (final item in items) {
      counts[item.category] = (counts[item.category] ?? 0) + 1;
    }

    if (counts.isEmpty) return const SizedBox.shrink();

    final maxCount =
        counts.values.reduce((a, b) => a > b ? a : b).toDouble();
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sorted.map((entry) {
        final color = _categoryColors[entry.key] ?? AppColors.textDisabled;
        final iconPath = _categoryIcons[entry.key] ?? AppIcons.altro;
        final pct = entry.value / maxCount;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Row(
                  children: [
                    AppIcon(iconPath, size: 12, color: color),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: color.withOpacity(0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${entry.value}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}