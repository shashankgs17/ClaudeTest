/// Jein - German Vocabulary App
///
/// Flashcard screen for vocabulary practice.
/// Interactive flashcard UI with swipe gestures.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/vocabulary.dart';
import '../../viewmodels/vocabulary_viewmodel.dart';

/// Flashcard practice screen widget.
///
/// Displays vocabulary flashcards for learning practice.
/// Supports tap to flip and swipe/button actions.
///
/// TODO: Add swipe gestures for known/learning
/// TODO: Add pronunciation audio
/// TODO: Add spaced repetition algorithm
class FlashcardScreen extends StatefulWidget {
  final VocabularyLevel? level;

  const FlashcardScreen({
    super.key,
    this.level,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadFlashcards();
  }

  /// Initializes flip animation.
  void _initializeAnimations() {
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _flipController,
        curve: Curves.easeInOut,
      ),
    );

    _flipController.addListener(() {
      if (_flipController.value >= 0.5 && _isFront) {
        setState(() => _isFront = false);
      } else if (_flipController.value < 0.5 && !_isFront) {
        setState(() => _isFront = true);
      }
    });
  }

  /// Loads flashcards from the ViewModel.
  void _loadFlashcards() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VocabularyViewModel>().startFlashcardSession(
            level: widget.level,
          );
    });
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  /// Flips the flashcard.
  void _flipCard() {
    if (_flipController.status == AnimationStatus.completed) {
      _flipController.reverse();
    } else if (_flipController.status == AnimationStatus.dismissed) {
      _flipController.forward();
    }
  }

  /// Marks the current card as known.
  void _markAsKnown() {
    _resetCardAndAdvance(true);
  }

  /// Marks the current card as still learning.
  void _markAsLearning() {
    _resetCardAndAdvance(false);
  }

  /// Resets the card flip and advances to the next card.
  Future<void> _resetCardAndAdvance(bool isKnown) async {
    // Reset flip animation
    if (!_isFront) {
      await _flipController.reverse();
    }

    // Update progress and advance
    final viewModel = context.read<VocabularyViewModel>();
    if (isKnown) {
      await viewModel.markCurrentCardAsKnown();
    } else {
      await viewModel.markCurrentCardAsLearning();
    }
  }

  /// Restarts the session.
  void _restartSession() {
    _loadFlashcards();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.level?.displayName ?? AppStrings.allLevels,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        actions: [
          Consumer<VocabularyViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.flashcardList.isEmpty) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${viewModel.currentCardIndex + 1}/${viewModel.flashcardList.length}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<VocabularyViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.state == VocabularyState.loading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.state == VocabularyState.error) {
            return _buildErrorState(viewModel);
          }

          if (viewModel.state == VocabularyState.empty) {
            return _buildEmptyState();
          }

          if (viewModel.isSessionComplete) {
            return _buildSessionCompleteState(viewModel);
          }

          return _buildFlashcardContent(viewModel);
        },
      ),
    );
  }

  /// Builds the error state UI.
  Widget _buildErrorState(VocabularyViewModel viewModel) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.error,
          ),
          const SizedBox(height: 16),
          Text(
            viewModel.errorMessage ?? 'An error occurred',
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadFlashcards,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  /// Builds the empty state UI.
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.style_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No vocabulary to review',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try selecting a different level',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  /// Builds the session complete state UI.
  Widget _buildSessionCompleteState(VocabularyViewModel viewModel) {
    final total = viewModel.flashcardList.length;
    final accuracy = total > 0
        ? (viewModel.knownCount / total * 100).toStringAsFixed(0)
        : '0';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 60,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 32),

            // Title
            const Text(
              'Session Complete!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Great job on your practice session!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatColumn(
                  '${viewModel.knownCount}',
                  'Known',
                  AppColors.success,
                ),
                _buildStatColumn(
                  '${viewModel.learningCount}',
                  'Learning',
                  AppColors.warning,
                ),
                _buildStatColumn(
                  '$accuracy%',
                  'Accuracy',
                  AppColors.info,
                ),
              ],
            ),
            const SizedBox(height: 48),

            // Action buttons
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _restartSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Practice Again',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a stat column for session complete screen.
  Widget _buildStatColumn(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  /// Builds the main flashcard content.
  Widget _buildFlashcardContent(VocabularyViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Progress bar
          _buildProgressBar(viewModel),
          const SizedBox(height: 24),

          // Flashcard
          Expanded(
            child: GestureDetector(
              onTap: _flipCard,
              child: AnimatedBuilder(
                animation: _flipAnimation,
                builder: (context, child) {
                  final angle = _flipAnimation.value * 3.14159;
                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    alignment: Alignment.center,
                    child: _isFront
                        ? _buildCardFront(viewModel.currentCard!)
                        : Transform(
                            transform: Matrix4.identity()..rotateY(3.14159),
                            alignment: Alignment.center,
                            child: _buildCardBack(viewModel.currentCard!),
                          ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Action buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  /// Builds the progress bar.
  Widget _buildProgressBar(VocabularyViewModel viewModel) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${viewModel.currentCardIndex} of ${viewModel.flashcardList.length}',
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            Text(
              '${viewModel.sessionProgress.toStringAsFixed(0)}%',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: viewModel.sessionProgress / 100,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  /// Builds the front of the flashcard (German word).
  Widget _buildCardFront(Vocabulary vocabulary) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.flashcardFront, Color(0xFF2D2D44)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Flip hint
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.touch_app_rounded,
                    size: 16,
                    color: Colors.white.withOpacity(0.7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.flipCard,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),

            // German word
            Text(
              vocabulary.germanWithArticle,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.flashcardText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Pronunciation
            if (vocabulary.pronunciation != null)
              Text(
                '[${vocabulary.pronunciation}]',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white.withOpacity(0.7),
                  fontStyle: FontStyle.italic,
                ),
              ),
            const SizedBox(height: 16),

            // Part of speech badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                vocabulary.partOfSpeech.displayName,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  /// Builds the back of the flashcard (English translation).
  Widget _buildCardBack(Vocabulary vocabulary) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.flashcardBack, Color(0xFFB82000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // English translation
            Text(
              vocabulary.english,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.flashcardText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Example sentence
            if (vocabulary.exampleGerman != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vocabulary.exampleGerman!,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.flashcardText,
                      ),
                    ),
                    if (vocabulary.exampleEnglish != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        vocabulary.exampleEnglish!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Builds the action buttons.
  Widget _buildActionButtons() {
    return Row(
      children: [
        // Still learning button
        Expanded(
          child: SizedBox(
            height: 60,
            child: OutlinedButton.icon(
              onPressed: _markAsLearning,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.warning,
                side: const BorderSide(color: AppColors.warning, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(
                AppStrings.stillLearning,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),

        // I know this button
        Expanded(
          child: SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              onPressed: _markAsKnown,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.check_rounded, color: Colors.white),
              label: const Text(
                AppStrings.iKnowThis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
