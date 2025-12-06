/// Jein - German Vocabulary App
///
/// Vocabulary repository interface defining the contract for vocabulary operations.
/// Implementation is in the data layer.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/user.dart';
import '../entities/vocabulary.dart';

/// Repository interface for vocabulary-related operations.
///
/// This abstract class defines the contract that must be implemented
/// by the data layer for all vocabulary CRUD and learning operations.
abstract class VocabularyRepository {
  /// Gets all vocabulary words.
  ///
  /// Returns a list of all [Vocabulary] items stored locally.
  Future<Either<Failure, List<Vocabulary>>> getAllVocabulary();

  /// Gets vocabulary words filtered by level.
  ///
  /// Parameters:
  /// - [level]: The vocabulary level to filter by
  ///
  /// Returns a list of [Vocabulary] items matching the level.
  Future<Either<Failure, List<Vocabulary>>> getVocabularyByLevel(
    VocabularyLevel level,
  );

  /// Gets vocabulary words filtered by category.
  ///
  /// Parameters:
  /// - [category]: The vocabulary category to filter by
  ///
  /// Returns a list of [Vocabulary] items matching the category.
  Future<Either<Failure, List<Vocabulary>>> getVocabularyByCategory(
    VocabularyCategory category,
  );

  /// Gets a single vocabulary word by ID.
  ///
  /// Parameters:
  /// - [id]: The vocabulary item ID
  ///
  /// Returns the [Vocabulary] item if found.
  Future<Either<Failure, Vocabulary>> getVocabularyById(String id);

  /// Searches vocabulary by German or English text.
  ///
  /// Parameters:
  /// - [query]: The search query string
  ///
  /// Returns a list of matching [Vocabulary] items.
  Future<Either<Failure, List<Vocabulary>>> searchVocabulary(String query);

  /// Gets vocabulary words by learning status.
  ///
  /// Parameters:
  /// - [status]: The learning status to filter by
  ///
  /// Returns a list of [Vocabulary] items with the specified status.
  Future<Either<Failure, List<Vocabulary>>> getVocabularyByStatus(
    LearningStatus status,
  );

  /// Gets favorite vocabulary words.
  ///
  /// Returns a list of [Vocabulary] items marked as favorites.
  Future<Either<Failure, List<Vocabulary>>> getFavoriteVocabulary();

  /// Gets vocabulary words for flashcard review.
  ///
  /// Parameters:
  /// - [level]: Optional level filter
  /// - [limit]: Maximum number of words to return
  ///
  /// Returns a list of [Vocabulary] items for review.
  Future<Either<Failure, List<Vocabulary>>> getVocabularyForReview({
    VocabularyLevel? level,
    int limit = 20,
  });

  /// Updates the learning progress for a vocabulary word.
  ///
  /// Parameters:
  /// - [vocabularyId]: The vocabulary item ID
  /// - [isCorrect]: Whether the user answered correctly
  ///
  /// Returns the updated [Vocabulary] item.
  Future<Either<Failure, Vocabulary>> updateLearningProgress({
    required String vocabularyId,
    required bool isCorrect,
  });

  /// Toggles the favorite status of a vocabulary word.
  ///
  /// Parameters:
  /// - [vocabularyId]: The vocabulary item ID
  ///
  /// Returns the updated [Vocabulary] item.
  Future<Either<Failure, Vocabulary>> toggleFavorite(String vocabularyId);

  /// Marks a vocabulary word as mastered.
  ///
  /// Parameters:
  /// - [vocabularyId]: The vocabulary item ID
  ///
  /// Returns the updated [Vocabulary] item.
  Future<Either<Failure, Vocabulary>> markAsMastered(String vocabularyId);

  /// Resets the learning progress for a vocabulary word.
  ///
  /// Parameters:
  /// - [vocabularyId]: The vocabulary item ID
  ///
  /// Returns the updated [Vocabulary] item.
  Future<Either<Failure, Vocabulary>> resetProgress(String vocabularyId);

  /// Gets vocabulary statistics for the user.
  ///
  /// Returns [VocabularyStats] containing learning statistics.
  Future<Either<Failure, VocabularyStats>> getVocabularyStats();

  /// Seeds the database with initial vocabulary data.
  ///
  /// This is called on first app launch to populate the vocabulary.
  Future<Either<Failure, void>> seedVocabulary();

  /// Checks if vocabulary data has been seeded.
  ///
  /// Returns `true` if vocabulary data exists.
  Future<Either<Failure, bool>> isVocabularySeeded();
}

/// Statistics about vocabulary learning progress.
///
/// Contains aggregate data about the user's learning journey.
class VocabularyStats {
  /// Total number of vocabulary words available
  final int totalWords;

  /// Number of words not yet started
  final int notStartedCount;

  /// Number of words currently being learned
  final int learningCount;

  /// Number of words in review
  final int reviewingCount;

  /// Number of words mastered
  final int masteredCount;

  /// Number of favorite words
  final int favoriteCount;

  /// Total number of reviews done
  final int totalReviews;

  /// Overall accuracy percentage
  final double overallAccuracy;

  const VocabularyStats({
    required this.totalWords,
    required this.notStartedCount,
    required this.learningCount,
    required this.reviewingCount,
    required this.masteredCount,
    required this.favoriteCount,
    required this.totalReviews,
    required this.overallAccuracy,
  });

  /// Calculates the learning progress percentage.
  double get progressPercentage {
    if (totalWords == 0) return 0;
    return ((learningCount + reviewingCount + masteredCount) / totalWords) * 100;
  }

  /// Calculates the mastery percentage.
  double get masteryPercentage {
    if (totalWords == 0) return 0;
    return (masteredCount / totalWords) * 100;
  }
}
