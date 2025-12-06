/// Jein - German Vocabulary App
///
/// This file contains failure classes used throughout the application
/// for error handling following clean architecture principles.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:equatable/equatable.dart';

/// Base class for all failures in the application.
///
/// All specific failure types should extend this class to maintain
/// consistency in error handling across the app.
abstract class Failure extends Equatable {
  /// Optional message describing the failure
  final String? message;

  const Failure({this.message});

  @override
  List<Object?> get props => [message];
}

/// Failure related to local storage operations.
///
/// Thrown when there's an issue reading from or writing to local storage.
/// Example: Hive database errors, SharedPreferences failures.
class StorageFailure extends Failure {
  const StorageFailure({super.message});
}

/// Failure related to cache operations.
///
/// Thrown when cached data is not available or corrupted.
class CacheFailure extends Failure {
  const CacheFailure({super.message});
}

/// Failure related to authentication operations.
///
/// Thrown when user authentication fails locally.
class AuthFailure extends Failure {
  const AuthFailure({super.message});
}

/// Failure related to validation operations.
///
/// Thrown when input validation fails.
class ValidationFailure extends Failure {
  const ValidationFailure({super.message});
}

/// Failure when a requested resource is not found.
///
/// Thrown when vocabulary, user profile, or other data is not found.
class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message});
}
