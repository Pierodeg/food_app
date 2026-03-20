import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_icons.dart';
import '../../core/widgets/app_icon.dart';
import '../../data/models/shopping_item.dart';
import '../../providers/shopping_provider.dart';
import 'add_shopping_sheet.dart';
import '../pantry/barcode_scanner_screen.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shoppingAsync = ref.watch(shoppingListProvider);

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
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.shoppingGradient,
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
                        AppIcon(AppIcons.carrello, size: 26),
                        SizedBox(width: 8),
                        Text(
                          'Lista della Spesa',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    shoppingAsync.when(
                      data: (items) {
                        final unchecked = items.where((i) => !i.checked).length;
                        return Text(
                          unchecked == 0
                              ? 'Lista completata!'
                              : '$unchecked prodotti da acquistare',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Lista
          shoppingAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIcon(AppIcons.carrello, size: 64),
                        SizedBox(height: 16),
                        Text(
                          'Lista vuota!',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Aggiungi prodotti da acquistare',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final unchecked = items.where((i) => !i.checked).toList();
              final checked = items.where((i) => i.checked).toList();

              return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (unchecked.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'DA ACQUISTARE',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDisabled,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      ...unchecked.map(
                        (item) => _ShoppingItemCard(
                          item: item,
                          onCheck:
                              () => ref
                                  .read(shoppingActionsProvider)
                                  .checkItem(item),
                          onDelete:
                              () => ref
                                  .read(shoppingActionsProvider)
                                  .deleteItem(item.id),
                        ),
                      ),
                    ],

                    if (checked.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'ACQUISTATI',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDisabled,
                                letterSpacing: 1,
                              ),
                            ),
                            GestureDetector(
                              onTap:
                                  () =>
                                      ref
                                          .read(shoppingActionsProvider)
                                          .clearChecked(),
                              child: const Text(
                                'Svuota',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Pulsante conferma → dispensa
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await ref
                                  .read(shoppingActionsProvider)
                                  .confirmToPantry();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Prodotti aggiunti alla dispensa!',
                                    ),
                                    backgroundColor: AppColors.pantryColor,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: Image.asset(
                              'assets/icons/actions/salva.png',
                              width: 18,
                              height: 18,
                            ),
                            label: const Text(
                              'Conferma e aggiungi alla dispensa',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.pantryColor,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ...checked.map(
                        (item) => _ShoppingItemCard(
                          item: item,
                          onCheck:
                              () => ref
                                  .read(shoppingActionsProvider)
                                  .checkItem(item),
                          onDelete:
                              () => ref
                                  .read(shoppingActionsProvider)
                                  .deleteItem(item.id),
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

      // Due FAB: scanner + aggiungi
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'barcode_shopping',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => const BarcodeScannerScreen(
                          mode: ScannerMode.shopping,
                        ),
                  ),
                ),
            backgroundColor: AppColors.shoppingColor.withOpacity(0.85),
            elevation: 4,
            child: Image.asset(
              'assets/icons/actions/scansiona.png',
              width: 24,
              height: 24,
            ),
          ),
          const SizedBox(width: 12),
          // FAB aggiungi manuale
          FloatingActionButton(
            heroTag: 'add_shopping',
            onPressed: () => showAddShoppingSheet(context),
            backgroundColor: AppColors.shoppingColor,
            elevation: 4,
            child: Image.asset(
              'assets/icons/actions/aggiungi.png',
              width: 24,
              height: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShoppingItemCard extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onCheck;
  final VoidCallback onDelete;

  const _ShoppingItemCard({
    required this.item,
    required this.onCheck,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          // Checkbox
          GestureDetector(
            onTap: onCheck,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: item.checked ? AppColors.shoppingGradient : null,
                border:
                    item.checked
                        ? null
                        : Border.all(color: AppColors.shoppingColor, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  item.checked
                      ? Center(
                        child: Image.asset(
                          'assets/icons/actions/conferma.png',
                          width: 18,
                          height: 18,
                        ),
                      )
                      : null,
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color:
                        item.checked
                            ? AppColors.textDisabled
                            : AppColors.textPrimary,
                    decoration:
                        item.checked ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  '${item.quantity.toInt()} ${item.unit} · ${item.category}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color:
                        item.checked
                            ? AppColors.textDisabled
                            : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Badge fonte
          if (item.source == 'mealPlan')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.mealPlanColorSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Piano',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mealPlanColor,
                ),
              ),
            ),

          const SizedBox(width: 8),

          // Bottone elimina
          IconButton(
            onPressed: onDelete,
            icon: Image.asset(
              'assets/icons/actions/elimina.png',
              width: 20,
              height: 20,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.error.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
