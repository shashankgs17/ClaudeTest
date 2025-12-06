/// Jein - German Vocabulary App
///
/// This file contains exception classes used in the data layer.
/// Exceptions are caught in repositories and converted to failures.
///
/// Author: Jein Team
/// Version: 1.0.0

/// Base exception class for all app-specific exceptions.
class AppException implements Exception {
  final String? message;

  const AppException({this.message});

  @override
  String toString() => message ?? 'An error occurred';
}

/// Exception thrown when local storage operations fail.
///
/// This includes Hive database errors, file system errors, etc.
class StorageException extends AppException {
  const StorageException({super.message});
}

/// Exception thrown when cache operations fail.
///
/// Thrown when data is not found in cache or cache is corrupted.
class CacheException extends AppException {
  const CacheException({super.message});
}

/// Exception thrown when authentication fails.
///
/// Used for local authentication failures (PIN, biometrics, etc.).
class AuthException extends AppException {
  const AuthException({super.message});
}

/// Exception thrown when validation fails.
///
/// Used for input validation in data sources.
class ValidationException extends AppException {
  const ValidationException({super.message});
}

/// Exception thrown when a resource is not found.
class NotFoundException extends AppException {
  const NotFoundException({super.message});
}
