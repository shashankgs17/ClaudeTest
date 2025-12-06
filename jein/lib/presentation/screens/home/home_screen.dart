/// Jein - German Vocabulary App
///
/// Home screen displaying user progress and quick actions.
/// Main entry point after authentication.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/user_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/vocabulary_viewmodel.dart';
import '../profile/profile_screen.dart';
import '../vocabulary_selection/vocabulary_selection_screen.dart';
import '../vocabulary/vocabulary_screen.dart';

/// Home screen widget.
///
/// Displays:
/// - User greeting and profile access
/// - Learning statistics
/// - Quick action cards
/// - Continue learning section
///
/// TODO: Add daily streak widget
/// TODO: Add achievements section
/// TODO: Add recommended words section
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  /// Loads the current user data.
  Future<void> _loadUserData() async {
    final userRepo = context.read<UserRepository>();
    final result = await userRepo.getCurrentUser();

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
        });
      },
      (user) {
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });

        // Set user in auth viewmodel
        context.read<AuthViewModel>().setUser(user);
      },
    );

    // Load vocabulary stats
    await context.read<VocabularyViewModel>().loadStats();
  }

  /// Navigates to the vocabulary level selection screen.
  void _navigateToVocabularySelection() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const VocabularySelectionScreen(),
      ),
    );
  }

  /// Navigates to the profile screen.
  void _navigateToProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  /// Navigates to vocabulary list for a specific level.
  void _navigateToVocabulary(VocabularyLevel level) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VocabularyScreen(level: level),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with greeting and profile
              _buildHeader(),
              const SizedBox(height: 24),

              // Stats cards
              _buildStatsSection(),
              const SizedBox(height: 24),

              // Quick actions
              _buildQuickActionsSection(),
              const SizedBox(height: 24),

              // Learning levels
              _buildLearningLevelsSection(),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the header with greeting and profile button.
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.welcomeBack,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _currentUser?.username ?? 'Learner',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: _navigateToProfile,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Text(
                (_currentUser?.username ?? 'U')[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the statistics section.
  Widget _buildStatsSection() {
    return Consumer<VocabularyViewModel>(
      builder: (context, viewModel, child) {
        final stats = viewModel.stats;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.local_fire_department_rounded,
                iconColor: AppColors.secondary,
                title: '${_currentUser?.streakDays ?? 0}',
                subtitle: 'Day Streak',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.school_rounded,
                iconColor: AppColors.success,
                title: '${stats?.masteredCount ?? 0}',
                subtitle: 'Mastered',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.auto_graph_rounded,
                iconColor: AppColors.info,
                title: '${stats?.overallAccuracy.toStringAsFixed(0) ?? 0}%',
                subtitle: 'Accuracy',
              ),
            ),
          ],
        );
      },
    );
  }

  /// Builds a single stat card.
  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the quick actions section.
  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.style_rounded,
                title: 'Flashcards',
                subtitle: 'Practice vocabulary',
                color: AppColors.primary,
                onTap: _navigateToVocabularySelection,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionCard(
                icon: Icons.menu_book_rounded,
                title: 'All Words',
                subtitle: 'Browse vocabulary',
                color: AppColors.secondary,
                onTap: () => _navigateToVocabulary(
                  _currentUser?.currentLevel ?? VocabularyLevel.beginner,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds an action card.
  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the learning levels section.
  Widget _buildLearningLevelsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Learning Levels',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...VocabularyLevel.values.map((level) => _buildLevelCard(level)),
      ],
    );
  }

  /// Builds a level card.
  Widget _buildLevelCard(VocabularyLevel level) {
    final colors = {
      VocabularyLevel.beginner: AppColors.levelBeginner,
      VocabularyLevel.intermediate: AppColors.levelIntermediate,
      VocabularyLevel.advanced: AppColors.levelAdvanced,
      VocabularyLevel.expert: AppColors.levelExpert,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => _navigateToVocabulary(level),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: colors[level]!.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    level.displayName.split(' ')[0][0],
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colors[level],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      level.wordRange,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.grey[400],
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
