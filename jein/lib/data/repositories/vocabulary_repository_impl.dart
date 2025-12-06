/// Jein - German Vocabulary App
///
/// Implementation of VocabularyRepository using local data sources.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../datasources/vocabulary_local_datasource.dart';

/// Implementation of [VocabularyRepository] using local storage.
///
/// This class bridges the domain layer with the data layer,
/// converting between entities and models, and handling errors.
class VocabularyRepositoryImpl implements VocabularyRepository {
  final VocabularyLocalDataSource localDataSource;

  VocabularyRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Vocabulary>>> getAllVocabulary() async {
    try {
      final vocabList = await localDataSource.getAllVocabulary();
      return Right(vocabList.map((v) => v.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<Vocabulary>>> getVocabularyByLevel(
    VocabularyLevel level,
  ) async {
    try {
      final vocabList = await localDataSource.getVocabularyByLevel(level);
      return Right(vocabList.map((v) => v.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<Vocabulary>>> getVocabularyByCategory(
    VocabularyCategory category,
  ) async {
    try {
      final vocabList = await localDataSource.getVocabularyByCategory(category);
      return Right(vocabList.map((v) => v.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Vocabulary>> getVocabularyById(String id) async {
    try {
      final vocab = await localDataSource.getVocabularyById(id);
      return Right(vocab.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<Vocabulary>>> searchVocabulary(
    String query,
  ) async {
    try {
      final vocabList = await localDataSource.searchVocabulary(query);
      return Right(vocabList.map((v) => v.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<Vocabulary>>> getVocabularyByStatus(
    LearningStatus status,
  ) async {
    try {
      final vocabList = await localDataSource.getVocabularyByStatus(status);
      return Right(vocabList.map((v) => v.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<Vocabulary>>> getFavoriteVocabulary() async {
    try {
      final vocabList = await localDataSource.getFavoriteVocabulary();
      return Right(vocabList.map((v) => v.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<Vocabulary>>> getVocabularyForReview({
    VocabularyLevel? level,
    int limit = 20,
  }) async {
    try {
      final vocabList = await localDataSource.getVocabularyForReview(
        level: level,
        limit: limit,
      );
      return Right(vocabList.map((v) => v.toEntity()).toList());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Vocabulary>> updateLearningProgress({
    required String vocabularyId,
    required bool isCorrect,
  }) async {
    try {
      final vocab = await localDataSource.updateLearningProgress(
        vocabularyId: vocabularyId,
        isCorrect: isCorrect,
      );
      return Right(vocab.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Vocabulary>> toggleFavorite(
    String vocabularyId,
  ) async {
    try {
      final vocab = await localDataSource.toggleFavorite(vocabularyId);
      return Right(vocab.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Vocabulary>> markAsMastered(
    String vocabularyId,
  ) async {
    try {
      final vocab = await localDataSource.markAsMastered(vocabularyId);
      return Right(vocab.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Vocabulary>> resetProgress(
    String vocabularyId,
  ) async {
    try {
      final vocab = await localDataSource.resetProgress(vocabularyId);
      return Right(vocab.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, VocabularyStats>> getVocabularyStats() async {
    try {
      final allVocab = await localDataSource.getAllVocabulary();

      int notStartedCount = 0;
      int learningCount = 0;
      int reviewingCount = 0;
      int masteredCount = 0;
      int favoriteCount = 0;
      int totalReviews = 0;
      int totalCorrect = 0;

      for (final vocab in allVocab) {
        switch (vocab.learningStatus) {
          case LearningStatus.notStarted:
            notStartedCount++;
            break;
          case LearningStatus.learning:
            learningCount++;
            break;
          case LearningStatus.reviewing:
            reviewingCount++;
            break;
          case LearningStatus.mastered:
            masteredCount++;
            break;
        }

        if (vocab.isFavorite) favoriteCount++;
        totalReviews += vocab.reviewCount;
        totalCorrect += vocab.correctCount;
      }

      final overallAccuracy =
          totalReviews > 0 ? (totalCorrect / totalReviews) * 100 : 0.0;

      return Right(VocabularyStats(
        totalWords: allVocab.length,
        notStartedCount: notStartedCount,
        learningCount: learningCount,
        reviewingCount: reviewingCount,
        masteredCount: masteredCount,
        favoriteCount: favoriteCount,
        totalReviews: totalReviews,
        overallAccuracy: overallAccuracy,
      ));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> seedVocabulary() async {
    try {
      await localDataSource.seedVocabulary();
      return const Right(null);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, bool>> isVocabularySeeded() async {
    try {
      final isSeeded = await localDataSource.isVocabularySeeded();
      return Right(isSeeded);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }
}
