/// Jein - German Vocabulary App
///
/// Implementation of UserRepository using local data sources.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_local_datasource.dart';
import '../models/user_model.dart';

/// Implementation of [UserRepository] using local storage.
///
/// This class bridges the domain layer with the data layer,
/// converting between entities and models, and handling errors.
class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource localDataSource;

  UserRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, User>> createUser({
    required String username,
    required String password,
  }) async {
    try {
      final user = await localDataSource.createUser(
        username: username,
        password: password,
      );
      return Right(user.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  }) async {
    try {
      final user = await localDataSource.login(
        username: username,
        password: password,
      );
      return Right(user.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await localDataSource.logout();
      return const Right(null);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final user = await localDataSource.getCurrentUser();
      return Right(user.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, bool>> isLoggedIn() async {
    try {
      final isLoggedIn = await localDataSource.isLoggedIn();
      return Right(isLoggedIn);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User>> updateUser(User user) async {
    try {
      // Get current user model to preserve password hash
      final currentUser = await localDataSource.getCurrentUser();
      final userModel = UserModel.fromEntity(user, currentUser.passwordHash);
      final updatedUser = await localDataSource.updateUser(userModel);
      return Right(updatedUser.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User>> updateProgress({
    required String userId,
    int? wordsLearned,
    int? streakDays,
  }) async {
    try {
      final currentUser = await localDataSource.getCurrentUser();

      final updatedUser = currentUser.copyWith(
        wordsLearned: wordsLearned ?? currentUser.wordsLearned,
        streakDays: streakDays ?? currentUser.streakDays,
      ) as UserModel;

      final result = await localDataSource.updateUser(updatedUser);
      return Right(result.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User>> updateLevel({
    required String userId,
    required VocabularyLevel level,
  }) async {
    try {
      final currentUser = await localDataSource.getCurrentUser();

      final updatedUser = currentUser.copyWith(
        currentLevel: level,
      ) as UserModel;

      final result = await localDataSource.updateUser(updatedUser);
      return Right(result.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> completeOnboarding(String userId) async {
    try {
      await localDataSource.completeOnboarding(userId);
      return const Right(null);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, bool>> isOnboardingCompleted() async {
    try {
      final isCompleted = await localDataSource.isOnboardingCompleted();
      return Right(isCompleted);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser(String userId) async {
    try {
      await localDataSource.deleteUser(userId);
      return const Right(null);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(StorageFailure(message: 'An unexpected error occurred'));
    }
  }
}
