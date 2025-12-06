/// Jein - German Vocabulary App
///
/// Use case for updating vocabulary learning progress.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/vocabulary.dart';
import '../../repositories/vocabulary_repository.dart';

/// Use case for updating learning progress of a vocabulary word.
///
/// Records whether the user correctly recalled the word during flashcard review.
///
/// Usage:
/// ```dart
/// final result = await updateLearningProgress(
///   ProgressParams(vocabularyId: 'word-1', isCorrect: true),
/// );
/// ```
class UpdateLearningProgressUseCase
    implements UseCase<Vocabulary, ProgressParams> {
  final VocabularyRepository repository;

  UpdateLearningProgressUseCase(this.repository);

  @override
  Future<Either<Failure, Vocabulary>> call(ProgressParams params) async {
    return await repository.updateLearningProgress(
      vocabularyId: params.vocabularyId,
      isCorrect: params.isCorrect,
    );
  }
}

/// Parameters for the update learning progress use case.
class ProgressParams extends Equatable {
  /// The vocabulary item ID
  final String vocabularyId;

  /// Whether the user answered correctly
  final bool isCorrect;

  const ProgressParams({
    required this.vocabularyId,
    required this.isCorrect,
  });

  @override
  List<Object?> get props => [vocabularyId, isCorrect];
}
