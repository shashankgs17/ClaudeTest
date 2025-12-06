/// Jein - German Vocabulary App
///
/// Vocabulary level selection screen.
/// Allows users to choose a learning level before starting flashcards.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/user.dart';
import '../../viewmodels/vocabulary_viewmodel.dart';
import '../vocabulary/flashcard_screen.dart';

/// Vocabulary selection screen widget.
///
/// Displays available vocabulary levels with descriptions.
/// Allows users to select a level and start flashcard practice.
///
/// TODO: Add category selection
/// TODO: Add custom word count selection
/// TODO: Show progress for each level
class VocabularySelectionScreen extends StatelessWidget {
  const VocabularySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.selectLevel),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header text
            const Text(
              'Choose Your Level',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select a vocabulary level to practice',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Level cards
            ...VocabularyLevel.values.map((level) => _LevelCard(level: level)),

            const SizedBox(height: 24),

            // All levels option
            _buildAllLevelsCard(context),
          ],
        ),
      ),
    );
  }

  /// Builds the "All Levels" card option.
  Widget _buildAllLevelsCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const FlashcardScreen(level: null),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, Color(0xFF3D3D5C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.shuffle_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.allLevels,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Practice words from all levels',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white.withOpacity(0.8),
            ),
          ],
        ),
      ),
    );
  }
}

/// Level card widget for displaying a vocabulary level.
class _LevelCard extends StatelessWidget {
  final VocabularyLevel level;

  const _LevelCard({required this.level});

  /// Gets the color for this level.
  Color get levelColor {
    switch (level) {
      case VocabularyLevel.beginner:
        return AppColors.levelBeginner;
      case VocabularyLevel.intermediate:
        return AppColors.levelIntermediate;
      case VocabularyLevel.advanced:
        return AppColors.levelAdvanced;
      case VocabularyLevel.expert:
        return AppColors.levelExpert;
    }
  }

  /// Gets the icon for this level.
  IconData get levelIcon {
    switch (level) {
      case VocabularyLevel.beginner:
        return Icons.child_care_rounded;
      case VocabularyLevel.intermediate:
        return Icons.trending_up_rounded;
      case VocabularyLevel.advanced:
        return Icons.rocket_launch_rounded;
      case VocabularyLevel.expert:
        return Icons.military_tech_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => FlashcardScreen(level: level),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Level icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: levelColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  levelIcon,
                  color: levelColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),

              // Level info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.displayName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      level.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: levelColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        level.wordRange,
                        style: TextStyle(
                          fontSize: 12,
                          color: levelColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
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
