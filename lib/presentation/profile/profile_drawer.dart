import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_icons.dart';
import '../../core/widgets/app_icon.dart';
import '../../data/services/backup_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../premium/premium_screen.dart';

class ProfileDrawer extends ConsumerStatefulWidget {
  const ProfileDrawer({super.key});

  @override
  ConsumerState<ProfileDrawer> createState() => _ProfileDrawerState();
}

class _ProfileDrawerState extends ConsumerState<ProfileDrawer> {
  DateTime? _lastBackupDate;
  bool _isExporting = false;
  bool _isImporting = false;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLastBackupDate();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _showNameEditDialog(String currentName) async {
    _nameController.text = currentName;
    final profile = ref.read(profileProvider).valueOrNull;
    if (profile == null) return;

    final newName = await showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Modifica nome',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            content: TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontFamily: 'Poppins'),
              decoration: InputDecoration(
                hintText: 'Il tuo nome',
                hintStyle: const TextStyle(fontFamily: 'Poppins'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Annulla',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed:
                    () => Navigator.pop(ctx, _nameController.text.trim()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.profileColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Salva',
                  style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (newName != null && newName.isNotEmpty && newName != currentName) {
      final actions = ref.read(profileActionsProvider);
      await actions.updateProfile(profile.copyWith(name: newName));
    }
  }

  Future<void> _loadLastBackupDate() async {
    final date = await BackupService.getLastBackupDate();
    if (mounted) setState(() => _lastBackupDate = date);
  }

  String? _getCurrentUserId() {
    return ref.read(authStateProvider).valueOrNull?.uid;
  }

  Future<void> _handleExport() async {
    final userId = _getCurrentUserId();
    if (userId == null) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isExporting = true);
    try {
      await BackupService.exportData(userId);
      await _loadLastBackupDate();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Backup esportato con successo!',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Errore esportazione: $e',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _handleImport() async {
    final userId = _getCurrentUserId();
    if (userId == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Importa backup',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            content: const Text(
              'L\'importazione sovrascriverà TUTTI i dati attuali. Vuoi continuare?',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  'Annulla',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mealPlanColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Importa',
                  style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    setState(() => _isImporting = true);
    try {
      final error = await BackupService.importData(userId);
      if (error == null) return;
      if (error.isEmpty) {
        await _loadLastBackupDate();
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Backup importato con successo!',
              style: TextStyle(fontFamily: 'Poppins'),
            ),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(error, style: const TextStyle(fontFamily: 'Poppins')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Errore importazione: $e',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  void _showAvatarPicker(int currentIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Scegli avatar',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(4, (i) {
                    final isSelected = currentIndex == i;
                    return GestureDetector(
                      onTap: () async {
                        Navigator.pop(ctx);
                        final actions = ref.read(profileActionsProvider);
                        final profile = ref.read(profileProvider).valueOrNull;
                        if (profile == null) return;
                        await actions.updateProfile(
                          profile.copyWith(avatarIndex: i),
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          gradient:
                              isSelected ? AppColors.profileGradient : null,
                          color: isSelected ? null : AppColors.surfaceSecondary,
                          borderRadius: BorderRadius.circular(20),
                          border:
                              isSelected
                                  ? Border.all(
                                    color: AppColors.profileColor,
                                    width: 2.5,
                                  )
                                  : null,
                          boxShadow:
                              isSelected
                                  ? [
                                    BoxShadow(
                                      color: AppColors.profileColor.withOpacity(
                                        0.35,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                  : null,
                        ),
                        child: Center(
                          child: AppIcon(AppIcons.avatarByIndex(i), size: 44),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: () {}, // assorbe i tap sul drawer per non chiuderlo
      child: Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: screenWidth * 0.85,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.horizontal(left: Radius.circular(28)),
        ),
        child: SafeArea(
          child: profileAsync.when(
            data: (profile) {
              if (profile == null) {
                return Column(
                  children: [
                    const SizedBox(height: 12),
                    _Handle(),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              gradient: AppColors.profileGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(
                              child: AppIcon(AppIcons.avatar, size: 36),
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Caricamento profilo...',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _LogoutButton(ref: ref),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  const SizedBox(height: 12),
                  _Handle(),
                  const SizedBox(height: 20),

                  // Avatar + info
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        // Avatar cliccabile
                        GestureDetector(
                          onTap: () => _showAvatarPicker(profile.avatarIndex),
                          child: Stack(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  gradient: AppColors.profileGradient,
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.profileColor.withOpacity(
                                        0.35,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: AppIcon(
                                    AppIcons.avatarByIndex(profile.avatarIndex),
                                    size: 48,
                                  ),
                                ),
                              ),
                              // Badge modifica in basso a destra
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.divider,
                                      width: 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: AppIcon(AppIcons.modifica, size: 13),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () => _showNameEditDialog(profile.name),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        profile.name,
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    AppIcon(AppIcons.modifica, size: 14),
                                  ],
                                ),
                              ),
                              Text(
                                profile.email,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  gradient:
                                      profile.isPremium
                                          ? AppColors.homeGradient
                                          : null,
                                  color:
                                      profile.isPremium
                                          ? null
                                          : AppColors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (profile.isPremium) ...[
                                      AppIcon(AppIcons.premiumIcon, size: 12),
                                      const SizedBox(width: 4),
                                    ],
                                    Text(
                                      profile.isPremium
                                          ? 'Premium'
                                          : 'Gratuito',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            profile.isPremium
                                                ? Colors.white
                                                : AppColors.textSecondary,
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
                  ),

                  const SizedBox(height: 20),
                  const Divider(
                    indent: 24,
                    endIndent: 24,
                    color: AppColors.divider,
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // ── Banner Premium / Badge ──────────────────────
                            if (!profile.isPremium)
                              _PremiumBanner(
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const PremiumScreen(),
                                    ),
                                  );
                                },
                              )
                            else
                              _PremiumBadge(),

                            const SizedBox(height: 12),

                            // ── Impostazioni ───────────────────────────────
                            _DrawerTile(
                              iconPath: AppIcons.notifiche,
                              label: 'Notifiche',
                              color: AppColors.mealPlanColor,
                              onTap: () {},
                            ),
                            _DrawerTile(
                              iconPath: AppIcons.lingua,
                              label: 'Lingua',
                              color: AppColors.pantryColor,
                              trailing: 'Italiano',
                              onTap: () {},
                            ),

                            const SizedBox(height: 8),
                            const Divider(color: AppColors.divider),
                            const SizedBox(height: 8),

                            // ── Sezione Dati & Backup ──────────────────────
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: EdgeInsets.only(left: 4, bottom: 10),
                                child: Text(
                                  'Dati & Backup',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ),

                            if (_lastBackupDate != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 4,
                                  bottom: 10,
                                ),
                                child: Row(
                                  children: [
                                    AppIcon(AppIcons.aggiorna, size: 14),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Ultimo backup: ${DateFormat('dd/MM/yyyy HH:mm').format(_lastBackupDate!)}',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11,
                                        color: AppColors.textDisabled,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            _BackupButton(
                              label: 'Esporta dati',
                              emoji: '📤',
                              color: AppColors.mealPlanColor,
                              isLoading: _isExporting,
                              onTap:
                                  _isExporting || _isImporting
                                      ? null
                                      : _handleExport,
                            ),
                            const SizedBox(height: 10),
                            _BackupButton(
                              label: 'Importa dati',
                              emoji: '📥',
                              color: AppColors.pantryColor,
                              isLoading: _isImporting,
                              onTap:
                                  _isExporting || _isImporting
                                      ? null
                                      : _handleImport,
                            ),

                            const SizedBox(height: 20),

                            // Logout
                            _LogoutButton(ref: ref),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error:
                (_, __) =>
                    const Center(child: Text('Errore caricamento profilo')),
          ),
        ),
      ),
      ),
    );
  }
}

// ── Widget privati ─────────────────────────────────────────────────────────────

class _Handle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _PremiumBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.homeGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.homeColor.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            AppIcon(AppIcons.premiumIcon, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Passa a Premium',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Dispensa e ricette illimitate, nessuna pubblicità',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white70,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.homeColorSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.homeColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          AppIcon(AppIcons.premiumIcon, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Piano Premium attivo',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.homeColor,
                  ),
                ),
                Text(
                  'Goditi tutte le funzionalità illimitate',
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
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final WidgetRef ref;
  const _LogoutButton({required this.ref});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          ref.read(authProvider.notifier).signOut();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(AppIcons.logout, size: 25),
            const SizedBox(width: 10),
            const Text(
              'Logout',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackupButton extends StatelessWidget {
  final String label;
  final String emoji;
  final Color color;
  final bool isLoading;
  final VoidCallback? onTap;

  const _BackupButton({
    required this.label,
    required this.emoji,
    required this.color,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child:
                    isLoading
                        ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: color,
                          ),
                        )
                        : Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color:
                      onTap != null
                          ? AppColors.textPrimary
                          : AppColors.textDisabled,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textDisabled,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final String iconPath;
  final String label;
  final Color color;
  final String? trailing;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.iconPath,
    required this.label,
    required this.color,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: AppIcon(iconPath, size: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textDisabled,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

void openProfileDrawer(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Profilo',
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder:
        (ctx, __, ___) => Material(
          color: Colors.transparent,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(ctx),
            child: const ProfileDrawer(),
          ),
        ),
    transitionBuilder: (context, animation, _, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      );
    },
  );
}
