/// Jein - German Vocabulary App
///
/// Unit tests for LoginUseCase.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jein/core/error/failures.dart';
import 'package:jein/domain/entities/user.dart';
import 'package:jein/domain/repositories/user_repository.dart';
import 'package:jein/domain/usecases/auth/login_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late LoginUseCase useCase;
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
    useCase = LoginUseCase(mockRepository);
  });

  final tUser = User(
    id: '123',
    username: 'testuser',
    createdAt: DateTime(2024, 1, 1),
  );

  const tLoginParams = LoginParams(
    username: 'testuser',
    password: 'password123',
  );

  group('LoginUseCase', () {
    test('should return User when login is successful', () async {
      // Arrange
      when(() => mockRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => Right(tUser));

      // Act
      final result = await useCase(tLoginParams);

      // Assert
      expect(result, Right(tUser));
      verify(() => mockRepository.login(
            username: tLoginParams.username,
            password: tLoginParams.password,
          )).called(1);
    });

    test('should return AuthFailure when login fails', () async {
      // Arrange
      const failure = AuthFailure(message: 'Invalid credentials');
      when(() => mockRepository.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase(tLoginParams);

      // Assert
      expect(result, const Left(failure));
    });

    test('LoginParams should have correct props for equality', () {
      const params1 = LoginParams(
        username: 'user',
        password: 'pass',
      );
      const params2 = LoginParams(
        username: 'user',
        password: 'pass',
      );

      expect(params1, equals(params2));
      expect(params1.props, params2.props);
    });

    test('LoginParams with different values should not be equal', () {
      const params1 = LoginParams(
        username: 'user1',
        password: 'pass',
      );
      const params2 = LoginParams(
        username: 'user2',
        password: 'pass',
      );

      expect(params1, isNot(equals(params2)));
    });
  });
}
