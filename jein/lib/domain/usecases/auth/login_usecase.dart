/// Jein - German Vocabulary App
///
/// Login use case for authenticating users.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/user.dart';
import '../../repositories/user_repository.dart';

/// Use case for user login.
///
/// Authenticates a user with username and password through the repository.
///
/// Usage:
/// ```dart
/// final result = await loginUseCase(LoginParams(
///   username: 'user',
///   password: 'password',
/// ));
///
/// result.fold(
///   (failure) => print('Login failed: ${failure.message}'),
///   (user) => print('Welcome, ${user.username}!'),
/// );
/// ```
class LoginUseCase implements UseCase<User, LoginParams> {
  final UserRepository repository;

  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(LoginParams params) async {
    // TODO: Add input validation
    // TODO: Add rate limiting for failed attempts
    return await repository.login(
      username: params.username,
      password: params.password,
    );
  }
}

/// Parameters for the login use case.
class LoginParams extends Equatable {
  /// User's username
  final String username;

  /// User's password
  final String password;

  const LoginParams({
    required this.username,
    required this.password,
  });

  @override
  List<Object?> get props => [username, password];
}
