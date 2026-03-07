import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/profile_provider.dart';
import '../pantry/pantry_screen.dart';
import '../recipes/recipes_screen.dart';
import '../shopping/shopping_screen.dart';
import '../meal_plan/meal_plan_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_drawer.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 2;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const PantryScreen(),
      const RecipesScreen(),
      HomeScreen(
        onGoToRecipes: () => setState(() => _currentIndex = 1),
        onGoToPantry: () {
          ref.read(pantryInitialFilterProvider.notifier).state =
              '⚠️ In scadenza';
          setState(() => _currentIndex = 0);
        },
      ),
      const MealPlanScreen(),
      const ShoppingScreen(),
    ];
  }

  final List<_NavItem> _navItems = [
    _NavItem(
      label: 'Dispensa',
      icon: Icons.kitchen_outlined,
      activeIcon: Icons.kitchen,
      gradient: AppColors.pantryGradient,
    ),
    _NavItem(
      label: 'Ricette',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book,
      gradient: AppColors.recipeGradient,
    ),
    _NavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      gradient: AppColors.homeGradient,
      isCenter: true,
    ),
    _NavItem(
      label: 'Piano',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month,
      gradient: AppColors.mealPlanGradient,
    ),
    _NavItem(
      label: 'Spesa',
      icon: Icons.shopping_cart_outlined,
      activeIcon: Icons.shopping_cart,
      gradient: AppColors.shoppingGradient,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Schermata corrente
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  ),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_currentIndex),
              child: _screens[_currentIndex],
            ),
          ),

          // Avatar profilo — sempre in alto a destra
          // Non mostrato in Home (ha già il suo header)
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 16,
            child: GestureDetector(
              onTap: () => openProfileDrawer(context),
              child: profileAsync.when(
                data:
                    (profile) => Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: AppColors.profileGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.profileColor.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          profile?.name.isNotEmpty == true
                              ? profile!.name[0].toUpperCase()
                              : '👤',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                loading:
                    () => Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.profileColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: AppColors.profileColor,
                      ),
                    ),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              _navItems.length,
              (index) => _buildNavItem(index),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final isActive = _currentIndex == index;

    if (item.isCenter) {
      return GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: isActive ? item.gradient : null,
            borderRadius: BorderRadius.circular(18),
            boxShadow:
                isActive
                    ? [
                      BoxShadow(
                        color: AppColors.homeColor.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                    : null,
          ),
          child: Icon(
            isActive ? item.activeIcon : item.icon,
            color: isActive ? Colors.white : AppColors.textDisabled,
            size: 28,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          gradient: isActive ? item.gradient : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? item.activeIcon : item.icon,
              color: isActive ? Colors.white : AppColors.textDisabled,
              size: 22,
            ),
            if (isActive) ...[
              const SizedBox(width: 6),
              Text(
                item.label,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final LinearGradient gradient;
  final bool isCenter;

  _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.gradient,
    this.isCenter = false,
  });
}
