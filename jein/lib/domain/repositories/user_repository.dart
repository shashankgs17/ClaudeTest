/// Jein - German Vocabulary App
///
/// User repository interface defining the contract for user data operations.
/// Implementation is in the data layer.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/user.dart';

/// Repository interface for user-related operations.
///
/// This abstract class defines the contract that must be implemented
/// by the data layer. It follows the dependency inversion principle,
/// allowing the domain layer to remain independent of data sources.
///
/// All methods return [Either] with [Failure] on the left for errors,
/// or the result type on the right for success.
abstract class UserRepository {
  /// Creates a new user account with local storage.
  ///
  /// Parameters:
  /// - [username]: The user's chosen display name
  /// - [password]: The user's password (hashed for storage)
  ///
  /// Returns the created [User] on success.
  Future<Either<Failure, User>> createUser({
    required String username,
    required String password,
  });

  /// Authenticates a user with username and password.
  ///
  /// Parameters:
  /// - [username]: The user's username
  /// - [password]: The user's password
  ///
  /// Returns the authenticated [User] on success.
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  });

  /// Logs out the current user.
  ///
  /// Clears the current session and updates last login timestamp.
  Future<Either<Failure, void>> logout();

  /// Gets the currently logged-in user.
  ///
  /// Returns the current [User] if logged in, or a failure if not.
  Future<Either<Failure, User>> getCurrentUser();

  /// Checks if a user is currently logged in.
  ///
  /// Returns `true` if a user session exists.
  Future<Either<Failure, bool>> isLoggedIn();

  /// Updates the user's profile information.
  ///
  /// Parameters:
  /// - [user]: The updated user object
  ///
  /// Returns the updated [User] on success.
  Future<Either<Failure, User>> updateUser(User user);

  /// Updates the user's learning progress.
  ///
  /// Parameters:
  /// - [userId]: The user's ID
  /// - [wordsLearned]: New total words learned count
  /// - [streakDays]: New streak days count
  ///
  /// Returns the updated [User] on success.
  Future<Either<Failure, User>> updateProgress({
    required String userId,
    int? wordsLearned,
    int? streakDays,
  });

  /// Updates the user's vocabulary level.
  ///
  /// Parameters:
  /// - [userId]: The user's ID
  /// - [level]: The new vocabulary level
  ///
  /// Returns the updated [User] on success.
  Future<Either<Failure, User>> updateLevel({
    required String userId,
    required VocabularyLevel level,
  });

  /// Marks onboarding as completed for the user.
  ///
  /// Parameters:
  /// - [userId]: The user's ID
  Future<Either<Failure, void>> completeOnboarding(String userId);

  /// Checks if onboarding has been completed.
  ///
  /// Returns `true` if onboarding is complete.
  Future<Either<Failure, bool>> isOnboardingCompleted();

  /// Deletes the user account and all associated data.
  ///
  /// Parameters:
  /// - [userId]: The user's ID to delete
  Future<Either<Failure, void>> deleteUser(String userId);
}
