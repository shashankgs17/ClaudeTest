/// Jein - German Vocabulary App
///
/// This file contains the base use case interface following clean architecture.
/// All use cases in the domain layer should implement this interface.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// Base interface for all use cases in the application.
///
/// Type parameters:
/// - [Type]: The return type of the use case
/// - [Params]: The parameters required by the use case
///
/// Usage:
/// ```dart
/// class GetVocabulary implements UseCase<List<Vocabulary>, VocabularyParams> {
///   @override
///   Future<Either<Failure, List<Vocabulary>>> call(VocabularyParams params) async {
///     // Implementation
///   }
/// }
/// ```
abstract class UseCase<Type, Params> {
  /// Executes the use case with the given parameters.
  ///
  /// Returns [Either] with [Failure] on the left side for errors,
  /// or [Type] on the right side for successful results.
  Future<Either<Failure, Type>> call(Params params);
}

/// Parameters class for use cases that don't require any parameters.
///
/// Usage:
/// ```dart
/// class GetAllVocabulary implements UseCase<List<Vocabulary>, NoParams> {
///   @override
///   Future<Either<Failure, List<Vocabulary>>> call(NoParams params) async {
///     // Implementation
///   }
/// }
///
/// // Call with:
/// getAllVocabulary(NoParams());
/// ```
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
