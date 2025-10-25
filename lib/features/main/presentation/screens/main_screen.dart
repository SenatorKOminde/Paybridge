import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../shared/widgets/custom_bottom_navigation.dart';

class MainScreen extends StatefulWidget {
  final Widget child;

  const MainScreen({
    super.key,
    required this.child,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Home',
      route: '/home',
    ),
    NavigationItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
      label: 'Invoices',
      route: '/invoices',
    ),
    NavigationItem(
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront,
      label: 'Marketplace',
      route: '/marketplace',
    ),
    NavigationItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet,
      label: 'Transactions',
      route: '/transactions',
    ),
    NavigationItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Profile',
      route: '/profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _setCurrentIndex();
  }

  void _setCurrentIndex() {
    final currentRoute = ModalRoute.of(context)?.settings.name ?? '/home';
    final index = _navigationItems.indexWhere(
      (item) => item.route == currentRoute,
    );
    if (index != -1) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (!authProvider.isAuthenticated) {
            return const SizedBox.shrink();
          }

          return CustomBottomNavigation(
            currentIndex: _currentIndex,
            items: _navigationItems,
            onItemTapped: _onItemTapped,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.greyShades.shade500,
            backgroundColor: AppColors.surface,
            elevation: 8,
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget? _buildFloatingActionButton() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isAuthenticated) {
          return const SizedBox.shrink();
        }

        final user = authProvider.currentUser;
        if (user == null) {
          return const SizedBox.shrink();
        }

        // Show FAB based on user type and current route
        if (user.isSupplier && _currentIndex == 1) {
          // Show create invoice FAB on invoices tab for suppliers
          return FloatingActionButton(
            onPressed: () {
              // Navigate to create invoice
              Navigator.of(context).pushNamed('/invoices/create');
            },
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            child: const Icon(Icons.add),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}


