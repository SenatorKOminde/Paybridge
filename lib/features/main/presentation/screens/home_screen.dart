import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/widgets/dashboard_card.dart';
import '../../../../shared/widgets/quick_action_button.dart';
import '../../../../shared/widgets/stats_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            if (!authProvider.isAuthenticated) {
              return const Center(child: CircularProgressIndicator());
            }

            final user = authProvider.currentUser;
            if (user == null) {
              return const Center(child: CircularProgressIndicator());
            }

            return CustomScrollView(
              slivers: [
                // App Bar
                _buildAppBar(user),
                
                // Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome Section
                        _buildWelcomeSection(user),
                        const SizedBox(height: 24),

                        // Quick Actions
                        _buildQuickActions(user),
                        const SizedBox(height: 24),

                        // Statistics
                        _buildStatistics(user),
                        const SizedBox(height: 24),

                        // Recent Activities
                        _buildRecentActivities(user),
                        const SizedBox(height: 24),

                        // Featured Content
                        _buildFeaturedContent(user),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppBar(User user) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        title: FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            'Welcome back, ${user.firstName}!',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: AppColors.white),
          onPressed: () {
            // Navigate to notifications
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: AppColors.white),
          onPressed: () {
            context.go('/profile');
          },
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(User user) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.white.withOpacity(0.2),
                    child: Text(
                      user.firstName[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome to PayBridge',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.displayName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.userType.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(User user) {
    final actions = _getQuickActions(user);

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: actions.length,
              itemBuilder: (context, index) {
                final action = actions[index];
                return QuickActionButton(
                  title: action.title,
                  subtitle: action.subtitle,
                  icon: action.icon,
                  color: action.color,
                  onTap: action.onTap,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistics(User user) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
              ),
              itemCount: _getStatistics(user).length,
              itemBuilder: (context, index) {
                final stat = _getStatistics(user)[index];
                return StatsCard(
                  title: stat.title,
                  value: stat.value,
                  subtitle: stat.subtitle,
                  icon: stat.icon,
                  color: stat.color,
                  trend: stat.trend,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivities(User user) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activities',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to all activities
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: _getRecentActivities(user)
                    .map((activity) => RecentActivityItem(
                          title: activity.title,
                          subtitle: activity.subtitle,
                          time: activity.time,
                          icon: activity.icon,
                          color: activity.color,
                          onTap: activity.onTap,
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedContent(User user) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Featured',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildFeaturedCard(user),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(User user) {
    if (user.isSupplier) {
      return DashboardCard(
        title: 'Boost Your Cash Flow',
        subtitle: 'List your invoices and get paid faster',
        description: 'Access working capital by selling your invoices to verified financiers.',
        icon: Icons.trending_up,
        color: AppColors.success,
        actionText: 'Create Invoice',
        onAction: () => context.go('/invoices/create'),
      );
    } else if (user.isFinancier) {
      return DashboardCard(
        title: 'Investment Opportunities',
        subtitle: 'Browse verified invoices',
        description: 'Find high-quality invoices to invest in with competitive returns.',
        icon: Icons.search,
        color: AppColors.primary,
        actionText: 'Browse Marketplace',
        onAction: () => context.go('/marketplace'),
      );
    } else if (user.isLogistics) {
      return DashboardCard(
        title: 'Operational Credit',
        subtitle: 'Fuel your logistics business',
        description: 'Get credit for fuel, tolls, and operational expenses.',
        icon: Icons.local_shipping,
        color: AppColors.accent,
        actionText: 'Apply for Credit',
        onAction: () {
          // Navigate to credit application
        },
      );
    } else {
      return DashboardCard(
        title: 'Insurance Solutions',
        subtitle: 'Protect your business',
        description: 'Comprehensive insurance coverage for trade and logistics.',
        icon: Icons.security,
        color: AppColors.info,
        actionText: 'Get Quote',
        onAction: () => context.go('/insurance'),
      );
    }
  }

  List<QuickAction> _getQuickActions(User user) {
    final actions = <QuickAction>[];

    if (user.isSupplier) {
      actions.addAll([
        QuickAction(
          title: 'Create Invoice',
          subtitle: 'List new invoice',
          icon: Icons.add,
          color: AppColors.primary,
          onTap: () => context.go('/invoices/create'),
        ),
        QuickAction(
          title: 'My Invoices',
          subtitle: 'View all invoices',
          icon: Icons.receipt_long,
          color: AppColors.secondary,
          onTap: () => context.go('/invoices'),
        ),
        QuickAction(
          title: 'Request Credit',
          subtitle: 'Apply for loan',
          icon: Icons.credit_card,
          color: AppColors.accent,
          onTap: () {
            // Navigate to credit application
          },
        ),
        QuickAction(
          title: 'Analytics',
          subtitle: 'View insights',
          icon: Icons.analytics,
          color: AppColors.info,
          onTap: () {
            // Navigate to analytics
          },
        ),
      ]);
    } else if (user.isFinancier) {
      actions.addAll([
        QuickAction(
          title: 'Browse Marketplace',
          subtitle: 'Find invoices',
          icon: Icons.storefront,
          color: AppColors.primary,
          onTap: () => context.go('/marketplace'),
        ),
        QuickAction(
          title: 'My Portfolio',
          subtitle: 'View investments',
          icon: Icons.account_balance_wallet,
          color: AppColors.secondary,
          onTap: () => context.go('/transactions'),
        ),
        QuickAction(
          title: 'Analytics',
          subtitle: 'View insights',
          icon: Icons.analytics,
          color: AppColors.accent,
          onTap: () {
            // Navigate to analytics
          },
        ),
        QuickAction(
          title: 'Settings',
          subtitle: 'Preferences',
          icon: Icons.settings,
          color: AppColors.info,
          onTap: () => context.go('/profile'),
        ),
      ]);
    }

    return actions;
  }

  List<Statistic> _getStatistics(User user) {
    final stats = <Statistic>[];

    if (user.isSupplier) {
      stats.addAll([
        Statistic(
          title: 'Total Invoices',
          value: '12',
          subtitle: 'This month',
          icon: Icons.receipt_long,
          color: AppColors.primary,
          trend: '+15%',
        ),
        Statistic(
          title: 'Amount Outstanding',
          value: '₦2.5M',
          subtitle: 'Pending payment',
          icon: Icons.pending,
          color: AppColors.warning,
          trend: '+8%',
        ),
        Statistic(
          title: 'Approved Invoices',
          value: '8',
          subtitle: 'Ready for sale',
          icon: Icons.check_circle,
          color: AppColors.success,
          trend: '+12%',
        ),
        Statistic(
          title: 'Total Revenue',
          value: '₦8.2M',
          subtitle: 'This month',
          icon: Icons.trending_up,
          color: AppColors.secondary,
          trend: '+22%',
        ),
      ]);
    } else if (user.isFinancier) {
      stats.addAll([
        Statistic(
          title: 'Portfolio Value',
          value: '₦15.8M',
          subtitle: 'Total invested',
          icon: Icons.account_balance_wallet,
          color: AppColors.primary,
          trend: '+18%',
        ),
        Statistic(
          title: 'Active Investments',
          value: '24',
          subtitle: 'Current holdings',
          icon: Icons.trending_up,
          color: AppColors.secondary,
          trend: '+5',
        ),
        Statistic(
          title: 'Monthly Returns',
          value: '₦1.2M',
          subtitle: 'This month',
          icon: Icons.trending_up,
          color: AppColors.success,
          trend: '+12%',
        ),
        Statistic(
          title: 'Risk Score',
          value: 'Low',
          subtitle: 'Portfolio health',
          icon: Icons.security,
          color: AppColors.info,
          trend: 'Stable',
        ),
      ]);
    }

    return stats;
  }

  List<Activity> _getRecentActivities(User user) {
    final activities = <Activity>[];

    if (user.isSupplier) {
      activities.addAll([
        Activity(
          title: 'Invoice #INV-001 approved',
          subtitle: 'Your invoice has been approved and is now available for purchase',
          time: '2 hours ago',
          icon: Icons.check_circle,
          color: AppColors.success,
          onTap: () {},
        ),
        Activity(
          title: 'Payment received',
          subtitle: '₦500,000 received for invoice #INV-002',
          time: '1 day ago',
          icon: Icons.payment,
          color: AppColors.primary,
          onTap: () {},
        ),
        Activity(
          title: 'New invoice created',
          subtitle: 'Invoice #INV-003 has been created successfully',
          time: '2 days ago',
          icon: Icons.add_circle,
          color: AppColors.info,
          onTap: () {},
        ),
      ]);
    } else if (user.isFinancier) {
      activities.addAll([
        Activity(
          title: 'Investment successful',
          subtitle: 'Successfully purchased invoice #INV-001 for ₦750,000',
          time: '3 hours ago',
          icon: Icons.check_circle,
          color: AppColors.success,
          onTap: () {},
        ),
        Activity(
          title: 'Payment made',
          subtitle: '₦500,000 paid for invoice #INV-002',
          time: '1 day ago',
          icon: Icons.payment,
          color: AppColors.primary,
          onTap: () {},
        ),
        Activity(
          title: 'New opportunity',
          subtitle: 'New invoice available in marketplace',
          time: '2 days ago',
          icon: Icons.notifications,
          color: AppColors.warning,
          onTap: () {},
        ),
      ]);
    }

    return activities;
  }
}

// Data classes
class QuickAction {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  QuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class Statistic {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String trend;

  Statistic({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.trend,
  });
}

class Activity {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  Activity({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
