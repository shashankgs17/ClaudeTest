/// Jein - German Vocabulary App
///
/// Register use case for creating new user accounts.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/user.dart';
import '../../repositories/user_repository.dart';

/// Use case for user registration.
///
/// Creates a new user account with the provided credentials.
///
/// Usage:
/// ```dart
/// final result = await registerUseCase(RegisterParams(
///   username: 'newuser',
///   password: 'securepass',
/// ));
/// ```
class RegisterUseCase implements UseCase<User, RegisterParams> {
  final UserRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(RegisterParams params) async {
    // TODO: Validate username length and format
    // TODO: Validate password strength
    // TODO: Check if username already exists
    return await repository.createUser(
      username: params.username,
      password: params.password,
    );
  }
}

/// Parameters for the register use case.
class RegisterParams extends Equatable {
  /// User's chosen username
  final String username;

  /// User's chosen password
  final String password;

  const RegisterParams({
    required this.username,
    required this.password,
  });

  @override
  List<Object?> get props => [username, password];
}
