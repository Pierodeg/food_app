// ignore_for_file: unnecessary_cast

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/core/theme/app_theme.dart';
import 'package:food_app/core/constants/app_icons.dart';
import 'package:food_app/core/widgets/app_icon.dart';
import 'package:food_app/data/models/food_item.dart';
import 'package:food_app/data/models/shopping_item.dart';
import 'package:food_app/data/services/expiry_database.dart';
import 'package:food_app/providers/pantry_provider.dart';
import 'package:food_app/providers/shopping_provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';

enum ScannerMode { pantry, shopping }

class BarcodeScannerScreen extends ConsumerStatefulWidget {
  final ScannerMode mode;

  const BarcodeScannerScreen({
    super.key,
    this.mode = ScannerMode.pantry,
  });

  @override
  ConsumerState<BarcodeScannerScreen> createState() =>
      _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState
    extends ConsumerState<BarcodeScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isScanning = true;
  bool _isLoading = false;
  FoodItem? _foundItem;

  Color get _accentColor => widget.mode == ScannerMode.shopping
      ? AppColors.shoppingColor
      : AppColors.pantryColor;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (!_isScanning) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() {
      _isScanning = false;
      _isLoading = true;
    });

    await _controller.stop();

    final code = barcode!.rawValue!;
    final service = ref.read(openFoodFactsServiceProvider);
    final food = await service.searchByBarcode(code);

    setState(() {
      _isLoading = false;
      _foundItem = food;
    });

    if (food == null && mounted) {
      _showNotFoundSheet(code);
    }
  }

  void _showNotFoundSheet(String barcode) {
    final nameController = TextEditingController();
    final quantityController = TextEditingController(text: '100');
    String selectedUnit = 'g';
    String selectedCategory = 'Altro';

    final units = ['g', 'kg', 'ml', 'l', 'pz'];
    final categories = [
      'Carne', 'Pesce', 'Verdure', 'Frutta',
      'Cereali', 'Latticini', 'Legumi', 'Spezie', 'Altro'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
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
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Prodotto non trovato',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Barcode: $barcode',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  style: const TextStyle(fontFamily: 'Poppins'),
                  decoration: InputDecoration(
                    hintText: 'Nome prodotto',
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontFamily: 'Poppins'),
                        decoration: InputDecoration(
                          hintText: 'Quantità',
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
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
                          items: units
                              .map((u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(u),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => selectedUnit = v!),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((cat) {
                    final isSelected = selectedCategory == cat;
                    return GestureDetector(
                      onTap: () =>
                          setModalState(() => selectedCategory = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _accentColor
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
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
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.isEmpty) return;

                      final name = nameController.text.trim();

                      if (widget.mode == ScannerMode.shopping) {
                        final item = ShoppingItem(
                          id: const Uuid().v4(),
                          name: name,
                          quantity: double.tryParse(
                                  quantityController.text) ?? 100,
                          unit: selectedUnit,
                          category: selectedCategory,
                          checked: false,
                          source: 'barcode',
                          addedAt: DateTime.now(),
                        );
                        await ref
                            .read(shoppingActionsProvider)
                            .addItem(item);
                      } else {
                        // Calcola scadenza automatica
                        final expiryDate = ExpiryDatabase.getExpiryDate(
                            name, selectedCategory);

                        final food = FoodItem(
                          id: '',
                          name: name,
                          quantity: double.tryParse(
                                  quantityController.text) ?? 100,
                          unit: selectedUnit,
                          category: selectedCategory,
                          nutrients: Nutrients(
                            calories: 0,
                            proteins: 0,
                            carbs: 0,
                            fats: 0,
                            fiber: 0,
                          ),
                          barcode: barcode,
                          expiryDate: expiryDate,
                          addedAt: DateTime.now(),
                        );
                        await ref
                            .read(pantryActionsProvider)
                            .addFood(food);
                      }

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$name aggiunto!'),
                            backgroundColor: _accentColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      widget.mode == ScannerMode.shopping
                          ? 'Aggiungi alla Lista Spesa'
                          : 'Aggiungi alla Dispensa',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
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
    ).then((_) {
      if (mounted) {
        setState(() => _isScanning = true);
        _controller.start();
      }
    });
  }

  Future<void> _addFoundItem() async {
    if (_foundItem == null) return;

    final quantityController = TextEditingController(
        text: _foundItem!.quantity.toStringAsFixed(0));
    String selectedUnit = _foundItem!.unit;

    // Scadenza automatica calcolata subito — modificabile dall'utente
    DateTime selectedExpiry = ExpiryDatabase.getExpiryDate(
        _foundItem!.name, _foundItem!.category);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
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
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    AppIcon(AppIcons.carrello, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _foundItem!.name,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${_foundItem!.nutrients.calories.toInt()} kcal · ${_foundItem!.nutrients.proteins.toStringAsFixed(1)}g prot',
                            style: const TextStyle(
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
                const SizedBox(height: 12),

                // Badge scadenza — toccabile per modificarla
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedExpiry,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setModalState(() => selectedExpiry = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.pantryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.pantryColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 14, color: AppColors.pantryColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Scadenza: ${selectedExpiry.day.toString().padLeft(2, '0')}/${selectedExpiry.month.toString().padLeft(2, '0')}/${selectedExpiry.year}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.pantryColor,
                            ),
                          ),
                        ),
                        const Icon(Icons.edit_outlined,
                            size: 13, color: AppColors.pantryColor),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    _NutrientInfo(
                      icon: AppIcons.calorie,
                      label: 'Kcal',
                      value: _foundItem!.nutrients.calories
                          .toInt().toString(),
                      color: AppColors.caloriesColor,
                    ),
                    _NutrientInfo(
                      icon: AppIcons.proteine,
                      label: 'Prot',
                      value: _foundItem!.nutrients.proteins
                          .toStringAsFixed(1),
                      color: AppColors.proteinsColor,
                    ),
                    _NutrientInfo(
                      icon: AppIcons.carboidrati,
                      label: 'Carbo',
                      value: _foundItem!.nutrients.carbs
                          .toStringAsFixed(1),
                      color: AppColors.carbsColor,
                    ),
                    _NutrientInfo(
                      icon: AppIcons.grassi,
                      label: 'Grassi',
                      value: _foundItem!.nutrients.fats
                          .toStringAsFixed(1),
                      color: AppColors.fatsColor,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                const Text(
                  'Quantità da aggiungere',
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
                    Expanded(
                      child: TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 22,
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
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12),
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
                              setModalState(() => selectedUnit = v!),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = _foundItem!.name;

                      if (widget.mode == ScannerMode.shopping) {
                        final item = ShoppingItem(
                          id: const Uuid().v4(),
                          name: name,
                          quantity: double.tryParse(
                                  quantityController.text) ?? 100,
                          unit: selectedUnit,
                          category: _foundItem!.category,
                          checked: false,
                          source: 'barcode',
                          addedAt: DateTime.now(),
                        );
                        await ref
                            .read(shoppingActionsProvider)
                            .addItem(item);
                      } else {
                        final food = FoodItem(
                          id: _foundItem!.id,
                          name: name,
                          quantity: double.tryParse(
                                  quantityController.text) ?? 100,
                          unit: selectedUnit,
                          category: _foundItem!.category,
                          nutrients: _foundItem!.nutrients,
                          barcode: _foundItem!.barcode,
                          expiryDate: selectedExpiry,
                          addedAt: DateTime.now(),
                        );
                        await ref
                            .read(pantryActionsProvider)
                            .addFood(food);
                      }

                      if (context.mounted) {
                        Navigator.pop(context);
                        setState(() {
                          _foundItem = null;
                          _isScanning = true;
                        });
                        _controller.start();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$name aggiunto!'),
                            backgroundColor: _accentColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentColor,
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      widget.mode == ScannerMode.shopping
                          ? 'Aggiungi alla Lista Spesa'
                          : 'Aggiungi alla Dispensa',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onBarcodeDetected,
          ),

          CustomPaint(
            size: Size.infinite,
            painter: _ScannerOverlayPainter(accentColor: _accentColor),
          ),

          // Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 50, 8, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      widget.mode == ScannerMode.shopping
                          ? 'Scansiona per Spesa'
                          : 'Scansiona Barcode',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.flashlight_on,
                        color: Colors.white),
                    onPressed: () => _controller.toggleTorch(),
                  ),
                ],
              ),
            ),
          ),

          // Label istruzione
          Positioned(
            bottom: 180,
            left: 0,
            right: 0,
            child: Text(
              _isLoading
                  ? 'Ricerca prodotto...'
                  : 'Inquadra il barcode del prodotto',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),

          // Prodotto trovato — card in basso
          if (_foundItem != null)
            Positioned(
              bottom: 40,
              left: 16,
              right: 16,
              child: GestureDetector(
                onTap: _addFoundItem,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: AppIcon(AppIcons.carrello, size: 22),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _foundItem!.name,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${_foundItem!.nutrients.calories.toInt()} kcal · ${_foundItem!.category}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: _accentColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Aggiungi',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final Color accentColor;

  const _ScannerOverlayPainter({required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.5);
    final scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 40),
      width: size.width * 0.75,
      height: size.width * 0.4,
    );

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()
          ..addRRect(RRect.fromRectAndRadius(
              scanRect, const Radius.circular(16))),
      ),
      paint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(scanRect, const Radius.circular(16)),
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final cornerPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    const cornerLength = 24.0;
    final corners = [
      [scanRect.topLeft, const Offset(cornerLength, 0), const Offset(0, cornerLength)],
      [scanRect.topRight, const Offset(-cornerLength, 0), const Offset(0, cornerLength)],
      [scanRect.bottomLeft, const Offset(cornerLength, 0), const Offset(0, -cornerLength)],
      [scanRect.bottomRight, const Offset(-cornerLength, 0), const Offset(0, -cornerLength)],
    ];

    for (final corner in corners) {
      final origin = corner[0] as Offset;
      // ignore: duplicate_ignore
      // ignore: unnecessary_cast
      final h = corner[1] as Offset;
      final v = corner[2] as Offset;
      canvas.drawLine(origin, origin + h, cornerPaint);
      canvas.drawLine(origin, origin + v, cornerPaint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _NutrientInfo extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _NutrientInfo({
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
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            AppIcon(icon, size: 16),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}