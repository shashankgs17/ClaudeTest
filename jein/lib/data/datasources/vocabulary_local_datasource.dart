/// Jein - German Vocabulary App
///
/// Local data source for vocabulary operations using Hive.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/error/exceptions.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/vocabulary.dart';
import '../models/vocabulary_model.dart';

/// Abstract interface for vocabulary local data source.
abstract class VocabularyLocalDataSource {
  /// Gets all vocabulary words.
  Future<List<VocabularyModel>> getAllVocabulary();

  /// Gets vocabulary by level.
  Future<List<VocabularyModel>> getVocabularyByLevel(VocabularyLevel level);

  /// Gets vocabulary by category.
  Future<List<VocabularyModel>> getVocabularyByCategory(VocabularyCategory category);

  /// Gets a vocabulary word by ID.
  Future<VocabularyModel> getVocabularyById(String id);

  /// Searches vocabulary by query.
  Future<List<VocabularyModel>> searchVocabulary(String query);

  /// Gets vocabulary by learning status.
  Future<List<VocabularyModel>> getVocabularyByStatus(LearningStatus status);

  /// Gets favorite vocabulary.
  Future<List<VocabularyModel>> getFavoriteVocabulary();

  /// Gets vocabulary for flashcard review.
  Future<List<VocabularyModel>> getVocabularyForReview({
    VocabularyLevel? level,
    int limit = 20,
  });

  /// Updates learning progress.
  Future<VocabularyModel> updateLearningProgress({
    required String vocabularyId,
    required bool isCorrect,
  });

  /// Toggles favorite status.
  Future<VocabularyModel> toggleFavorite(String vocabularyId);

  /// Marks vocabulary as mastered.
  Future<VocabularyModel> markAsMastered(String vocabularyId);

  /// Resets vocabulary progress.
  Future<VocabularyModel> resetProgress(String vocabularyId);

  /// Seeds initial vocabulary data.
  Future<void> seedVocabulary();

  /// Checks if vocabulary is seeded.
  Future<bool> isVocabularySeeded();
}

/// Implementation of [VocabularyLocalDataSource] using Hive.
class VocabularyLocalDataSourceImpl implements VocabularyLocalDataSource {
  final Box<VocabularyModel> vocabularyBox;
  final SharedPreferences sharedPreferences;

  static const String _isSeededKey = 'vocabulary_seeded';

  VocabularyLocalDataSourceImpl({
    required this.vocabularyBox,
    required this.sharedPreferences,
  });

  @override
  Future<List<VocabularyModel>> getAllVocabulary() async {
    try {
      return vocabularyBox.values.toList();
    } catch (e) {
      throw StorageException(message: 'Failed to get vocabulary: $e');
    }
  }

  @override
  Future<List<VocabularyModel>> getVocabularyByLevel(
      VocabularyLevel level) async {
    try {
      return vocabularyBox.values
          .where((vocab) => vocab.level == level)
          .toList();
    } catch (e) {
      throw StorageException(message: 'Failed to get vocabulary by level: $e');
    }
  }

  @override
  Future<List<VocabularyModel>> getVocabularyByCategory(
      VocabularyCategory category) async {
    try {
      return vocabularyBox.values
          .where((vocab) => vocab.category == category)
          .toList();
    } catch (e) {
      throw StorageException(
          message: 'Failed to get vocabulary by category: $e');
    }
  }

  @override
  Future<VocabularyModel> getVocabularyById(String id) async {
    try {
      final vocab = vocabularyBox.get(id);
      if (vocab == null) {
        throw const NotFoundException(message: 'Vocabulary not found');
      }
      return vocab;
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw StorageException(message: 'Failed to get vocabulary: $e');
    }
  }

  @override
  Future<List<VocabularyModel>> searchVocabulary(String query) async {
    try {
      final lowerQuery = query.toLowerCase();
      return vocabularyBox.values.where((vocab) {
        return vocab.german.toLowerCase().contains(lowerQuery) ||
            vocab.english.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      throw StorageException(message: 'Failed to search vocabulary: $e');
    }
  }

  @override
  Future<List<VocabularyModel>> getVocabularyByStatus(
      LearningStatus status) async {
    try {
      return vocabularyBox.values
          .where((vocab) => vocab.learningStatus == status)
          .toList();
    } catch (e) {
      throw StorageException(
          message: 'Failed to get vocabulary by status: $e');
    }
  }

  @override
  Future<List<VocabularyModel>> getFavoriteVocabulary() async {
    try {
      return vocabularyBox.values.where((vocab) => vocab.isFavorite).toList();
    } catch (e) {
      throw StorageException(message: 'Failed to get favorites: $e');
    }
  }

  @override
  Future<List<VocabularyModel>> getVocabularyForReview({
    VocabularyLevel? level,
    int limit = 20,
  }) async {
    try {
      var vocabList = vocabularyBox.values.toList();

      // Filter by level if specified
      if (level != null) {
        vocabList = vocabList.where((v) => v.level == level).toList();
      }

      // Prioritize words that need review (not mastered)
      vocabList = vocabList
          .where((v) => v.learningStatus != LearningStatus.mastered)
          .toList();

      // Sort by last reviewed (oldest first) and accuracy (lowest first)
      vocabList.sort((a, b) {
        // Words never reviewed come first
        if (a.lastReviewedAt == null && b.lastReviewedAt != null) return -1;
        if (a.lastReviewedAt != null && b.lastReviewedAt == null) return 1;

        // Then by accuracy (lower accuracy = higher priority)
        final accuracyCompare = a.accuracy.compareTo(b.accuracy);
        if (accuracyCompare != 0) return accuracyCompare;

        // Then by last reviewed date
        if (a.lastReviewedAt != null && b.lastReviewedAt != null) {
          return a.lastReviewedAt!.compareTo(b.lastReviewedAt!);
        }

        return 0;
      });

      // Take requested limit
      return vocabList.take(limit).toList();
    } catch (e) {
      throw StorageException(message: 'Failed to get vocabulary for review: $e');
    }
  }

  @override
  Future<VocabularyModel> updateLearningProgress({
    required String vocabularyId,
    required bool isCorrect,
  }) async {
    try {
      final vocab = vocabularyBox.get(vocabularyId);
      if (vocab == null) {
        throw const NotFoundException(message: 'Vocabulary not found');
      }

      final newReviewCount = vocab.reviewCount + 1;
      final newCorrectCount = isCorrect ? vocab.correctCount + 1 : vocab.correctCount;

      // Calculate new learning status
      LearningStatus newStatus;
      final accuracy = (newCorrectCount / newReviewCount) * 100;

      if (newReviewCount < 3) {
        newStatus = LearningStatus.learning;
      } else if (accuracy >= 90 && newReviewCount >= 5) {
        newStatus = LearningStatus.mastered;
      } else if (accuracy >= 70) {
        newStatus = LearningStatus.reviewing;
      } else {
        newStatus = LearningStatus.learning;
      }

      final updatedVocab = vocab.copyWith(
        reviewCount: newReviewCount,
        correctCount: newCorrectCount,
        learningStatus: newStatus,
        lastReviewedAt: DateTime.now(),
      );

      await vocabularyBox.put(vocabularyId, updatedVocab as VocabularyModel);
      return updatedVocab;
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw StorageException(message: 'Failed to update progress: $e');
    }
  }

  @override
  Future<VocabularyModel> toggleFavorite(String vocabularyId) async {
    try {
      final vocab = vocabularyBox.get(vocabularyId);
      if (vocab == null) {
        throw const NotFoundException(message: 'Vocabulary not found');
      }

      final updatedVocab = vocab.copyWith(isFavorite: !vocab.isFavorite);
      await vocabularyBox.put(vocabularyId, updatedVocab as VocabularyModel);
      return updatedVocab;
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw StorageException(message: 'Failed to toggle favorite: $e');
    }
  }

  @override
  Future<VocabularyModel> markAsMastered(String vocabularyId) async {
    try {
      final vocab = vocabularyBox.get(vocabularyId);
      if (vocab == null) {
        throw const NotFoundException(message: 'Vocabulary not found');
      }

      final updatedVocab = vocab.copyWith(
        learningStatus: LearningStatus.mastered,
      );
      await vocabularyBox.put(vocabularyId, updatedVocab as VocabularyModel);
      return updatedVocab;
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw StorageException(message: 'Failed to mark as mastered: $e');
    }
  }

  @override
  Future<VocabularyModel> resetProgress(String vocabularyId) async {
    try {
      final vocab = vocabularyBox.get(vocabularyId);
      if (vocab == null) {
        throw const NotFoundException(message: 'Vocabulary not found');
      }

      final updatedVocab = vocab.copyWith(
        learningStatus: LearningStatus.notStarted,
        reviewCount: 0,
        correctCount: 0,
        lastReviewedAt: null,
      );
      await vocabularyBox.put(vocabularyId, updatedVocab as VocabularyModel);
      return updatedVocab;
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw StorageException(message: 'Failed to reset progress: $e');
    }
  }

  @override
  Future<bool> isVocabularySeeded() async {
    return sharedPreferences.getBool(_isSeededKey) ?? false;
  }

  @override
  Future<void> seedVocabulary() async {
    try {
      // Check if already seeded
      if (await isVocabularySeeded()) return;

      // Seed with initial vocabulary data
      final vocabList = _getInitialVocabulary();

      for (final vocab in vocabList) {
        await vocabularyBox.put(vocab.id, vocab);
      }

      // Mark as seeded
      await sharedPreferences.setBool(_isSeededKey, true);
    } catch (e) {
      throw StorageException(message: 'Failed to seed vocabulary: $e');
    }
  }

  /// Returns initial vocabulary data for seeding.
  ///
  /// TODO: Load from JSON asset file for production
  List<VocabularyModel> _getInitialVocabulary() {
    return [
      // Beginner - Greetings
      const VocabularyModel(
        id: 'v001',
        german: 'Hallo',
        english: 'Hello',
        pronunciation: 'HAH-loh',
        exampleGerman: 'Hallo, wie geht es dir?',
        exampleEnglish: 'Hello, how are you?',
        partOfSpeechIndex: 10, // interjection -> phrase
        levelIndex: 0, // beginner
        categoryIndex: 1, // greetings
      ),
      const VocabularyModel(
        id: 'v002',
        german: 'Guten Morgen',
        english: 'Good morning',
        pronunciation: 'GOO-ten MOR-gen',
        exampleGerman: 'Guten Morgen! Haben Sie gut geschlafen?',
        exampleEnglish: 'Good morning! Did you sleep well?',
        partOfSpeechIndex: 10,
        levelIndex: 0,
        categoryIndex: 1,
      ),
      const VocabularyModel(
        id: 'v003',
        german: 'Auf Wiedersehen',
        english: 'Goodbye',
        pronunciation: 'owf VEE-der-zay-en',
        exampleGerman: 'Auf Wiedersehen, bis morgen!',
        exampleEnglish: 'Goodbye, see you tomorrow!',
        partOfSpeechIndex: 10,
        levelIndex: 0,
        categoryIndex: 1,
      ),
      const VocabularyModel(
        id: 'v004',
        german: 'Danke',
        english: 'Thank you',
        pronunciation: 'DAHN-kuh',
        exampleGerman: 'Danke für Ihre Hilfe!',
        exampleEnglish: 'Thank you for your help!',
        partOfSpeechIndex: 10,
        levelIndex: 0,
        categoryIndex: 1,
      ),
      const VocabularyModel(
        id: 'v005',
        german: 'Bitte',
        english: 'Please / You\'re welcome',
        pronunciation: 'BIT-tuh',
        exampleGerman: 'Bitte schön!',
        exampleEnglish: 'You\'re welcome!',
        partOfSpeechIndex: 10,
        levelIndex: 0,
        categoryIndex: 1,
      ),

      // Beginner - Family
      const VocabularyModel(
        id: 'v006',
        german: 'Mutter',
        english: 'Mother',
        pronunciation: 'MOO-ter',
        exampleGerman: 'Meine Mutter kocht sehr gut.',
        exampleEnglish: 'My mother cooks very well.',
        partOfSpeechIndex: 0,
        genderIndex: 1, // feminine
        plural: 'Mütter',
        levelIndex: 0,
        categoryIndex: 4, // family
      ),
      const VocabularyModel(
        id: 'v007',
        german: 'Vater',
        english: 'Father',
        pronunciation: 'FAH-ter',
        exampleGerman: 'Mein Vater arbeitet in einem Büro.',
        exampleEnglish: 'My father works in an office.',
        partOfSpeechIndex: 0,
        genderIndex: 0, // masculine
        plural: 'Väter',
        levelIndex: 0,
        categoryIndex: 4,
      ),
      const VocabularyModel(
        id: 'v008',
        german: 'Bruder',
        english: 'Brother',
        pronunciation: 'BROO-der',
        exampleGerman: 'Ich habe einen älteren Bruder.',
        exampleEnglish: 'I have an older brother.',
        partOfSpeechIndex: 0,
        genderIndex: 0,
        plural: 'Brüder',
        levelIndex: 0,
        categoryIndex: 4,
      ),
      const VocabularyModel(
        id: 'v009',
        german: 'Schwester',
        english: 'Sister',
        pronunciation: 'SHVES-ter',
        exampleGerman: 'Meine Schwester studiert Medizin.',
        exampleEnglish: 'My sister studies medicine.',
        partOfSpeechIndex: 0,
        genderIndex: 1,
        plural: 'Schwestern',
        levelIndex: 0,
        categoryIndex: 4,
      ),

      // Beginner - Numbers
      const VocabularyModel(
        id: 'v010',
        german: 'eins',
        english: 'one',
        pronunciation: 'ayns',
        levelIndex: 0,
        categoryIndex: 2, // numbers
        partOfSpeechIndex: 9, // numeral
      ),
      const VocabularyModel(
        id: 'v011',
        german: 'zwei',
        english: 'two',
        pronunciation: 'tsvay',
        levelIndex: 0,
        categoryIndex: 2,
        partOfSpeechIndex: 9,
      ),
      const VocabularyModel(
        id: 'v012',
        german: 'drei',
        english: 'three',
        pronunciation: 'dry',
        levelIndex: 0,
        categoryIndex: 2,
        partOfSpeechIndex: 9,
      ),

      // Beginner - Colors
      const VocabularyModel(
        id: 'v013',
        german: 'rot',
        english: 'red',
        pronunciation: 'roht',
        exampleGerman: 'Das Auto ist rot.',
        exampleEnglish: 'The car is red.',
        partOfSpeechIndex: 2, // adjective
        levelIndex: 0,
        categoryIndex: 3, // colors
      ),
      const VocabularyModel(
        id: 'v014',
        german: 'blau',
        english: 'blue',
        pronunciation: 'blow',
        exampleGerman: 'Der Himmel ist blau.',
        exampleEnglish: 'The sky is blue.',
        partOfSpeechIndex: 2,
        levelIndex: 0,
        categoryIndex: 3,
      ),
      const VocabularyModel(
        id: 'v015',
        german: 'grün',
        english: 'green',
        pronunciation: 'gruen',
        exampleGerman: 'Das Gras ist grün.',
        exampleEnglish: 'The grass is green.',
        partOfSpeechIndex: 2,
        levelIndex: 0,
        categoryIndex: 3,
      ),

      // Intermediate - Food
      const VocabularyModel(
        id: 'v016',
        german: 'Brot',
        english: 'Bread',
        pronunciation: 'broht',
        exampleGerman: 'Ich kaufe jeden Tag frisches Brot.',
        exampleEnglish: 'I buy fresh bread every day.',
        partOfSpeechIndex: 0,
        genderIndex: 2, // neuter
        plural: 'Brote',
        levelIndex: 1, // intermediate
        categoryIndex: 5, // food
      ),
      const VocabularyModel(
        id: 'v017',
        german: 'Käse',
        english: 'Cheese',
        pronunciation: 'KAY-zuh',
        exampleGerman: 'Deutscher Käse schmeckt sehr gut.',
        exampleEnglish: 'German cheese tastes very good.',
        partOfSpeechIndex: 0,
        genderIndex: 0,
        levelIndex: 1,
        categoryIndex: 5,
      ),
      const VocabularyModel(
        id: 'v018',
        german: 'Wurst',
        english: 'Sausage',
        pronunciation: 'voorst',
        exampleGerman: 'Die Bratwurst ist typisch deutsch.',
        exampleEnglish: 'Bratwurst is typically German.',
        partOfSpeechIndex: 0,
        genderIndex: 1,
        plural: 'Würste',
        levelIndex: 1,
        categoryIndex: 5,
      ),

      // Intermediate - Travel
      const VocabularyModel(
        id: 'v019',
        german: 'Flughafen',
        english: 'Airport',
        pronunciation: 'FLOOK-hah-fen',
        exampleGerman: 'Der Flughafen ist sehr groß.',
        exampleEnglish: 'The airport is very large.',
        partOfSpeechIndex: 0,
        genderIndex: 0,
        plural: 'Flughäfen',
        levelIndex: 1,
        categoryIndex: 12, // travel
      ),
      const VocabularyModel(
        id: 'v020',
        german: 'Bahnhof',
        english: 'Train station',
        pronunciation: 'BAHN-hohf',
        exampleGerman: 'Wir treffen uns am Bahnhof.',
        exampleEnglish: 'We\'ll meet at the train station.',
        partOfSpeechIndex: 0,
        genderIndex: 0,
        plural: 'Bahnhöfe',
        levelIndex: 1,
        categoryIndex: 12,
      ),

      // Advanced vocabulary
      const VocabularyModel(
        id: 'v021',
        german: 'Sehenswürdigkeit',
        english: 'Tourist attraction / Sight',
        pronunciation: 'ZAY-ens-vuer-dikh-kyte',
        exampleGerman: 'Berlin hat viele Sehenswürdigkeiten.',
        exampleEnglish: 'Berlin has many tourist attractions.',
        partOfSpeechIndex: 0,
        genderIndex: 1,
        plural: 'Sehenswürdigkeiten',
        levelIndex: 2, // advanced
        categoryIndex: 12,
      ),
      const VocabularyModel(
        id: 'v022',
        german: 'Verantwortung',
        english: 'Responsibility',
        pronunciation: 'fer-ANT-vor-toong',
        exampleGerman: 'Er übernimmt die Verantwortung.',
        exampleEnglish: 'He takes responsibility.',
        partOfSpeechIndex: 0,
        genderIndex: 1,
        plural: 'Verantwortungen',
        levelIndex: 2,
        categoryIndex: 13, // work
      ),

      // Common verbs
      const VocabularyModel(
        id: 'v023',
        german: 'sein',
        english: 'to be',
        pronunciation: 'zyne',
        exampleGerman: 'Ich bin glücklich.',
        exampleEnglish: 'I am happy.',
        partOfSpeechIndex: 1, // verb
        levelIndex: 0,
        categoryIndex: 0,
      ),
      const VocabularyModel(
        id: 'v024',
        german: 'haben',
        english: 'to have',
        pronunciation: 'HAH-ben',
        exampleGerman: 'Ich habe Zeit.',
        exampleEnglish: 'I have time.',
        partOfSpeechIndex: 1,
        levelIndex: 0,
        categoryIndex: 0,
      ),
      const VocabularyModel(
        id: 'v025',
        german: 'gehen',
        english: 'to go',
        pronunciation: 'GAY-en',
        exampleGerman: 'Ich gehe nach Hause.',
        exampleEnglish: 'I\'m going home.',
        partOfSpeechIndex: 1,
        levelIndex: 0,
        categoryIndex: 0,
      ),
    ];
  }
}
