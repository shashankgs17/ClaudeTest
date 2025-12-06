/// Jein - German Vocabulary App
///
/// Logout use case for ending user sessions.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';

import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../repositories/user_repository.dart';

/// Use case for user logout.
///
/// Ends the current user session and clears authentication state.
///
/// Usage:
/// ```dart
/// final result = await logoutUseCase(NoParams());
///
/// result.fold(
///   (failure) => print('Logout failed'),
///   (_) => print('Logged out successfully'),
/// );
/// ```
class LogoutUseCase implements UseCase<void, NoParams> {
  final UserRepository repository;

  LogoutUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.logout();
  }
}
