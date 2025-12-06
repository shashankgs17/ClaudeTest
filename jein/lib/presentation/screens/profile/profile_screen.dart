/// Jein - German Vocabulary App
///
/// Profile screen displaying user information and settings.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/vocabulary_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/vocabulary_viewmodel.dart';
import '../auth/login_screen.dart';

/// Profile screen widget.
///
/// Displays:
/// - User avatar and information
/// - Learning statistics
/// - Settings options
/// - Logout functionality
///
/// TODO: Add edit profile functionality
/// TODO: Add theme switching
/// TODO: Add language selection
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Load stats when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VocabularyViewModel>().loadStats();
    });
  }

  /// Handles logout action.
  Future<void> _onLogoutPressed() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final viewModel = context.read<AuthViewModel>();
    await viewModel.logout();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: Consumer<AuthViewModel>(
        builder: (context, authViewModel, child) {
          final user = authViewModel.user;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Profile header
                _buildProfileHeader(user),
                const SizedBox(height: 32),

                // Statistics section
                _buildStatisticsSection(),
                const SizedBox(height: 24),

                // Settings section
                _buildSettingsSection(),
                const SizedBox(height: 24),

                // Logout button
                _buildLogoutButton(),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the profile header with avatar and name.
  Widget _buildProfileHeader(User? user) {
    return Column(
      children: [
        // Avatar
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: Text(
              (user?.username ?? 'U')[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Username
        Text(
          user?.username ?? 'Guest',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),

        // Level badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _getLevelColor(user?.currentLevel).withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            user?.currentLevel.displayName ?? 'Beginner',
            style: TextStyle(
              color: _getLevelColor(user?.currentLevel),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  /// Gets color for vocabulary level.
  Color _getLevelColor(VocabularyLevel? level) {
    switch (level) {
      case VocabularyLevel.beginner:
        return AppColors.levelBeginner;
      case VocabularyLevel.intermediate:
        return AppColors.levelIntermediate;
      case VocabularyLevel.advanced:
        return AppColors.levelAdvanced;
      case VocabularyLevel.expert:
        return AppColors.levelExpert;
      default:
        return AppColors.levelBeginner;
    }
  }

  /// Builds the statistics section.
  Widget _buildStatisticsSection() {
    return Consumer<VocabularyViewModel>(
      builder: (context, viewModel, child) {
        final stats = viewModel.stats;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppStrings.statistics,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.school_rounded,
                      value: '${stats?.totalWords ?? 0}',
                      label: 'Total Words',
                      color: AppColors.info,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.check_circle_rounded,
                      value: '${stats?.masteredCount ?? 0}',
                      label: 'Mastered',
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.replay_rounded,
                      value: '${stats?.totalReviews ?? 0}',
                      label: 'Reviews',
                      color: AppColors.warning,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.percent_rounded,
                      value: '${stats?.overallAccuracy.toStringAsFixed(0) ?? 0}%',
                      label: 'Accuracy',
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds a single stat item.
  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  /// Builds the settings section.
  Widget _buildSettingsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.person_outline_rounded,
            title: AppStrings.editProfile,
            onTap: () {
              // TODO: Navigate to edit profile
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coming soon!')),
              );
            },
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.notifications_outlined,
            title: AppStrings.notifications,
            onTap: () {
              // TODO: Navigate to notifications settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coming soon!')),
              );
            },
          ),
          _buildDivider(),
          _buildSettingsTile(
            icon: Icons.info_outline_rounded,
            title: AppStrings.about,
            onTap: () {
              _showAboutDialog();
            },
          ),
        ],
      ),
    );
  }

  /// Builds a settings tile.
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }

  /// Builds a divider.
  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 70,
      endIndent: 20,
      color: Colors.grey[200],
    );
  }

  /// Builds the logout button.
  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton.icon(
        onPressed: _onLogoutPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: const Icon(Icons.logout_rounded),
        label: const Text(
          AppStrings.logout,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// Shows the about dialog.
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.appName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: ${AppStrings.appVersion}'),
            const SizedBox(height: 8),
            const Text(
              'A German vocabulary learning app with flashcards and progress tracking.',
            ),
            const SizedBox(height: 16),
            const Text(
              'Built with Flutter and Clean Architecture.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
