import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/core/constants/app_icons.dart';
import 'package:food_app/core/widgets/app_icon.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/purchase_service.dart';
import '../../providers/profile_provider.dart';

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  bool _isLoadingMonthly = false;
  bool _isLoadingYearly = false;
  bool _isRestoring = false;

  Future<void> _purchaseMonthly() async {
    setState(() => _isLoadingMonthly = true);
    try {
      final service = ref.read(purchaseServiceProvider);
      final success = await service.purchaseMonthly();
      if (success && mounted) {
        await _updatePremiumStatus(true);
        if (!mounted) return;
        _showSuccess('Abbonamento mensile attivato!');
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) _showError('Acquisto non completato.');
    } finally {
      if (mounted) setState(() => _isLoadingMonthly = false);
    }
  }

  Future<void> _purchaseYearly() async {
    setState(() => _isLoadingYearly = true);
    try {
      final service = ref.read(purchaseServiceProvider);
      final success = await service.purchaseYearly();
      if (success && mounted) {
        await _updatePremiumStatus(true);
        if (!mounted) return;
        _showSuccess('Abbonamento annuale attivato!');
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) _showError('Acquisto non completato.');
    } finally {
      if (mounted) setState(() => _isLoadingYearly = false);
    }
  }

  Future<void> _restorePurchases() async {
    setState(() => _isRestoring = true);
    try {
      final service = ref.read(purchaseServiceProvider);
      final success = await service.restorePurchases();
      if (mounted) {
        if (success) {
          await _updatePremiumStatus(true);
          if (!mounted) return;
          _showSuccess('Acquisti ripristinati!');
          Navigator.pop(context);
        } else {
          _showError('Nessun acquisto da ripristinare.');
        }
      }
    } catch (_) {
      if (mounted) _showError('Errore durante il ripristino.');
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<void> _updatePremiumStatus(bool isPremium) async {
    final profile = ref.read(profileProvider).valueOrNull;
    if (profile == null) return;
    await ref.read(profileActionsProvider).updateProfile(
          profile.copyWith(isPremium: isPremium),
        );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header con gradiente ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.homeColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.homeGradient,
                ),
                child: const SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 16),
                      AppIcon(AppIcons.premiumIcon,size: 56,),
                      SizedBox(height: 12),
                      Text(
                        'Food App Premium',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFFE57F),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Sblocca tutte le funzionalità',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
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
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Benefici ──────────────────────────────────────────────
                  const Text(
                    'Cosa include Premium',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusL),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        _BenefitTile(
                          icon: Icons.inventory_2_outlined,
                          color: AppColors.pantryColor,
                          label: 'Dispensa illimitata',
                          subtitle: 'Nessun limite di alimenti',
                        ),
                        _BenefitTile(
                          icon: Icons.menu_book_outlined,
                          color: AppColors.recipeColor,
                          label: 'Ricette illimitate',
                          subtitle: 'Crea e salva quante ricette vuoi',
                        ),
                        _BenefitTile(
                          icon: Icons.auto_awesome,
                          color: AppColors.mealPlanColor,
                          label: 'AI ricette illimitate',
                          subtitle: 'Genera ricette AI senza limiti mensili',
                        ),
                        _BenefitTile(
                          icon: Icons.cloud_upload_outlined,
                          color: AppColors.pantryColor,
                          label: 'Backup automatico',
                          subtitle: 'Salva i tuoi dati su Google Drive',
                        ),
                        _BenefitTile(
                          icon: Icons.sync_rounded,
                          color: AppColors.shoppingColor,
                          label: 'Sync tra dispositivi',
                          subtitle: 'Accedi da qualsiasi dispositivo',
                        ),
                        _BenefitTile(
                          icon: Icons.block_rounded,
                          color: AppColors.profileColor,
                          label: 'Nessuna pubblicità',
                          subtitle: 'Esperienza pulita senza interruzioni',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Piani ─────────────────────────────────────────────────
                  const Text(
                    'Scegli il tuo piano',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Piano mensile
                  _PlanCard(
                    title: 'Mensile',
                    price: '€2,99',
                    period: 'al mese',
                    description: 'Ideal per provare',
                    isRecommended: false,
                    isLoading: _isLoadingMonthly,
                    onTap: _purchaseMonthly,
                  ),
                  const SizedBox(height: 12),

                  // Piano annuale
                  _PlanCard(
                    title: 'Annuale',
                    price: '€19,99',
                    period: 'all\'anno',
                    description: '€1,67/mese',
                    badge: 'Risparmia 40%',
                    isRecommended: true,
                    isLoading: _isLoadingYearly,
                    onTap: _purchaseYearly,
                  ),

                  const SizedBox(height: 24),

                  // Ripristina acquisti
                  Center(
                    child: TextButton(
                      onPressed: _isRestoring ? null : _restorePurchases,
                      child: _isRestoring
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textSecondary,
                              ),
                            )
                          : const Text(
                              'Ripristina acquisti',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Note legali
                  const Text(
                    'L\'abbonamento si rinnova automaticamente. '
                    'Puoi annullare in qualsiasi momento dalle impostazioni del tuo '
                    'account Apple ID o Google Play. I prezzi possono variare in base '
                    'alla tua regione.',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textDisabled,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widget privati ─────────────────────────────────────────────────────────────

class _BenefitTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;
  final bool isLast;

  const _BenefitTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.subtitle,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 22),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, indent: 74, color: AppColors.divider),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final String description;
  final String? badge;
  final bool isRecommended;
  final bool isLoading;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.period,
    required this.description,
    required this.isRecommended,
    required this.isLoading,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: isRecommended ? AppColors.homeGradient : null,
          color: isRecommended ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          border: isRecommended
              ? null
              : Border.all(color: AppColors.divider, width: 2),
          boxShadow: isRecommended
              ? [
                  BoxShadow(
                    color: AppColors.homeColor.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isRecommended
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: isRecommended
                          ? Colors.white70
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color:
                        isRecommended ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                Text(
                  period,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: isRecommended
                        ? Colors.white70
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            isLoading
                ? SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isRecommended
                          ? Colors.white
                          : AppColors.homeColor,
                    ),
                  )
                : Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: isRecommended ? Colors.white : AppColors.homeColor,
                  ),
          ],
        ),
      ),
    );
  }
}
