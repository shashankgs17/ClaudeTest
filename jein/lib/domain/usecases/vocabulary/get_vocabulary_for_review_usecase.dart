/// Jein - German Vocabulary App
///
/// Use case for getting vocabulary for flashcard review.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/user.dart';
import '../../entities/vocabulary.dart';
import '../../repositories/vocabulary_repository.dart';

/// Use case for getting vocabulary words for flashcard review session.
///
/// Returns a curated list of words based on learning algorithm.
///
/// Usage:
/// ```dart
/// final result = await getVocabularyForReview(
///   ReviewParams(level: VocabularyLevel.beginner, limit: 20),
/// );
/// ```
class GetVocabularyForReviewUseCase
    implements UseCase<List<Vocabulary>, ReviewParams> {
  final VocabularyRepository repository;

  GetVocabularyForReviewUseCase(this.repository);

  @override
  Future<Either<Failure, List<Vocabulary>>> call(ReviewParams params) async {
    return await repository.getVocabularyForReview(
      level: params.level,
      limit: params.limit,
    );
  }
}

/// Parameters for the get vocabulary for review use case.
class ReviewParams extends Equatable {
  /// Optional vocabulary level filter
  final VocabularyLevel? level;

  /// Maximum number of words to return
  final int limit;

  const ReviewParams({
    this.level,
    this.limit = 20,
  });

  @override
  List<Object?> get props => [level, limit];
}
