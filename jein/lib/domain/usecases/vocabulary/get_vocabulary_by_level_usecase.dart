/// Jein - German Vocabulary App
///
/// Use case for getting vocabulary filtered by level.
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

/// Use case for getting vocabulary words by proficiency level.
///
/// Filters vocabulary based on the user's selected learning level.
///
/// Usage:
/// ```dart
/// final result = await getVocabularyByLevel(
///   LevelParams(level: VocabularyLevel.beginner),
/// );
/// ```
class GetVocabularyByLevelUseCase
    implements UseCase<List<Vocabulary>, LevelParams> {
  final VocabularyRepository repository;

  GetVocabularyByLevelUseCase(this.repository);

  @override
  Future<Either<Failure, List<Vocabulary>>> call(LevelParams params) async {
    return await repository.getVocabularyByLevel(params.level);
  }
}

/// Parameters for the get vocabulary by level use case.
class LevelParams extends Equatable {
  /// The vocabulary level to filter by
  final VocabularyLevel level;

  const LevelParams({required this.level});

  @override
  List<Object?> get props => [level];
}
