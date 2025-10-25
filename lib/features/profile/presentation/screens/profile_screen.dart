import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/custom_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().refreshUserData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.go('/edit-profile'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          if (userProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final user = userProvider.currentUser;
          if (user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_off,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No user data',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please log in to view your profile',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Profile Header
                _ProfileHeader(user: user),
                const SizedBox(height: 24),

                // Profile Information
                _ProfileSection(
                  title: 'Personal Information',
                  children: [
                    _ProfileInfoTile(
                      icon: Icons.person,
                      title: 'Full Name',
                      value: user.fullName,
                    ),
                    _ProfileInfoTile(
                      icon: Icons.email,
                      title: 'Email',
                      value: user.email,
                    ),
                    _ProfileInfoTile(
                      icon: Icons.phone,
                      title: 'Phone',
                      value: user.phone,
                    ),
                    if (user.dateOfBirth != null)
                      _ProfileInfoTile(
                        icon: Icons.cake,
                        title: 'Date of Birth',
                        value: AppUtils.formatDate(user.dateOfBirth!),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Company Information
                if (user.companyName != null || user.companyAddress != null)
                  _ProfileSection(
                    title: 'Company Information',
                    children: [
                      if (user.companyName != null)
                        _ProfileInfoTile(
                          icon: Icons.business,
                          title: 'Company Name',
                          value: user.companyName!,
                        ),
                      if (user.companyAddress != null)
                        _ProfileInfoTile(
                          icon: Icons.location_on,
                          title: 'Company Address',
                          value: user.companyAddress!,
                        ),
                      if (user.companyWebsite != null)
                        _ProfileInfoTile(
                          icon: Icons.language,
                          title: 'Website',
                          value: user.companyWebsite!,
                        ),
                      if (user.companyRegistrationNumber != null)
                        _ProfileInfoTile(
                          icon: Icons.description,
                          title: 'Registration Number',
                          value: user.companyRegistrationNumber!,
                        ),
                    ],
                  ),

                const SizedBox(height: 16),

                // Banking Information
                if (user.bankName != null || user.bankAccountNumber != null)
                  _ProfileSection(
                    title: 'Banking Information',
                    children: [
                      if (user.bankName != null)
                        _ProfileInfoTile(
                          icon: Icons.account_balance,
                          title: 'Bank Name',
                          value: user.bankName!,
                        ),
                      if (user.bankAccountNumber != null)
                        _ProfileInfoTile(
                          icon: Icons.account_number,
                          title: 'Account Number',
                          value: AppUtils.maskBankAccount(user.bankAccountNumber!),
                        ),
                      if (user.bankRoutingNumber != null)
                        _ProfileInfoTile(
                          icon: Icons.route,
                          title: 'Routing Number',
                          value: user.bankRoutingNumber!,
                        ),
                    ],
                  ),

                const SizedBox(height: 16),

                // Account Information
                _ProfileSection(
                  title: 'Account Information',
                  children: [
                    _ProfileInfoTile(
                      icon: Icons.category,
                      title: 'User Type',
                      value: user.userType.name.toUpperCase(),
                    ),
                    _ProfileInfoTile(
                      icon: Icons.verified,
                      title: 'Verification Status',
                      value: user.verificationStatus.status.name.toUpperCase(),
                      valueColor: _getVerificationStatusColor(user.verificationStatus.status),
                    ),
                    _ProfileInfoTile(
                      icon: Icons.calendar_today,
                      title: 'Member Since',
                      value: AppUtils.formatDate(user.createdAt),
                    ),
                    _ProfileInfoTile(
                      icon: Icons.update,
                      title: 'Last Updated',
                      value: AppUtils.formatDate(user.updatedAt),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlineButton(
                        text: 'Edit Profile',
                        onPressed: () => context.go('/edit-profile'),
                        icon: Icons.edit,
                        isFullWidth: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlineButton(
                        text: 'Change Password',
                        onPressed: () => context.go('/change-password'),
                        icon: Icons.lock,
                        isFullWidth: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlineButton(
                        text: 'Security Settings',
                        onPressed: () => context.go('/security-settings'),
                        icon: Icons.security,
                        isFullWidth: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DangerButton(
                        text: 'Logout',
                        onPressed: _showLogoutDialog,
                        icon: Icons.logout,
                        isFullWidth: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getVerificationStatusColor(KycStatus status) {
    switch (status) {
      case KycStatus.verified:
        return AppColors.success;
      case KycStatus.pending:
        return AppColors.warning;
      case KycStatus.rejected:
        return AppColors.error;
      case KycStatus.unverified:
        return AppColors.grey;
      default:
        return AppColors.textSecondary;
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          DangerButton(
            text: 'Logout',
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
          ),
        ],
      ),
    );
  }

  void _logout() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();
    if (mounted) {
      context.go('/login');
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  final dynamic user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(50),
            ),
            child: user.profileImageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.network(
                      user.profileImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.white,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
          ),
          const SizedBox(height: 16),

          // Name and Type
          Text(
            user.fullName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user.userType.name.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ProfileSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color? valueColor;

  const _ProfileInfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: valueColor ?? AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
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
