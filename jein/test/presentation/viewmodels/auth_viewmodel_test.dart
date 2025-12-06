/// Jein - German Vocabulary App
///
/// Unit tests for AuthViewModel.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jein/core/error/failures.dart';
import 'package:jein/core/usecases/usecase.dart';
import 'package:jein/domain/entities/user.dart';
import 'package:jein/domain/usecases/auth/login_usecase.dart';
import 'package:jein/domain/usecases/auth/logout_usecase.dart';
import 'package:jein/domain/usecases/auth/register_usecase.dart';
import 'package:jein/presentation/viewmodels/auth_viewmodel.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class FakeLoginParams extends Fake implements LoginParams {}

class FakeRegisterParams extends Fake implements RegisterParams {}

class FakeNoParams extends Fake implements NoParams {}

void main() {
  late AuthViewModel viewModel;
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;
  late MockLogoutUseCase mockLogoutUseCase;

  setUpAll(() {
    registerFallbackValue(FakeLoginParams());
    registerFallbackValue(FakeRegisterParams());
    registerFallbackValue(FakeNoParams());
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    viewModel = AuthViewModel(
      loginUseCase: mockLoginUseCase,
      registerUseCase: mockRegisterUseCase,
      logoutUseCase: mockLogoutUseCase,
    );
  });

  final tUser = User(
    id: '123',
    username: 'testuser',
    createdAt: DateTime(2024, 1, 1),
  );

  group('AuthViewModel', () {
    test('initial state should be initial', () {
      expect(viewModel.state, AuthState.initial);
      expect(viewModel.user, isNull);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isPasswordVisible, false);
    });

    test('togglePasswordVisibility should toggle the flag', () {
      expect(viewModel.isPasswordVisible, false);

      viewModel.togglePasswordVisibility();
      expect(viewModel.isPasswordVisible, true);

      viewModel.togglePasswordVisibility();
      expect(viewModel.isPasswordVisible, false);
    });

    group('login', () {
      test('should emit authenticated state on successful login', () async {
        // Arrange
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => Right(tUser));

        // Act
        await viewModel.login('testuser', 'password');

        // Assert
        expect(viewModel.state, AuthState.authenticated);
        expect(viewModel.user, tUser);
        expect(viewModel.errorMessage, isNull);
      });

      test('should emit error state on failed login', () async {
        // Arrange
        const failure = AuthFailure(message: 'Invalid credentials');
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => const Left(failure));

        // Act
        await viewModel.login('testuser', 'wrongpassword');

        // Assert
        expect(viewModel.state, AuthState.error);
        expect(viewModel.user, isNull);
        expect(viewModel.errorMessage, 'Invalid credentials');
      });

      test('should emit loading state during login', () async {
        // Arrange
        when(() => mockLoginUseCase(any())).thenAnswer((_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return Right(tUser);
        });

        // Act - start login without awaiting
        final loginFuture = viewModel.login('testuser', 'password');

        // Assert - should be loading
        expect(viewModel.state, AuthState.loading);

        await loginFuture;
        expect(viewModel.state, AuthState.authenticated);
      });
    });

    group('register', () {
      test('should emit authenticated state on successful registration',
          () async {
        // Arrange
        when(() => mockRegisterUseCase(any()))
            .thenAnswer((_) async => Right(tUser));

        // Act
        await viewModel.register('newuser', 'password');

        // Assert
        expect(viewModel.state, AuthState.authenticated);
        expect(viewModel.user, tUser);
      });

      test('should emit error state on failed registration', () async {
        // Arrange
        const failure = AuthFailure(message: 'Username already exists');
        when(() => mockRegisterUseCase(any()))
            .thenAnswer((_) async => const Left(failure));

        // Act
        await viewModel.register('existinguser', 'password');

        // Assert
        expect(viewModel.state, AuthState.error);
        expect(viewModel.errorMessage, 'Username already exists');
      });
    });

    group('logout', () {
      test('should emit unauthenticated state on successful logout', () async {
        // Arrange - first login
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => Right(tUser));
        await viewModel.login('testuser', 'password');
        expect(viewModel.state, AuthState.authenticated);

        // Arrange - logout
        when(() => mockLogoutUseCase(any()))
            .thenAnswer((_) async => const Right(null));

        // Act
        await viewModel.logout();

        // Assert
        expect(viewModel.state, AuthState.unauthenticated);
        expect(viewModel.user, isNull);
      });
    });

    group('clearError', () {
      test('should clear error message and reset state', () async {
        // Arrange - create error state
        const failure = AuthFailure(message: 'Error');
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => const Left(failure));
        await viewModel.login('testuser', 'wrong');
        expect(viewModel.state, AuthState.error);
        expect(viewModel.errorMessage, isNotNull);

        // Act
        viewModel.clearError();

        // Assert
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.state, AuthState.initial);
      });
    });

    group('reset', () {
      test('should reset all state to initial values', () async {
        // Arrange - set some state
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => Right(tUser));
        await viewModel.login('testuser', 'password');
        viewModel.togglePasswordVisibility();

        // Act
        viewModel.reset();

        // Assert
        expect(viewModel.state, AuthState.initial);
        expect(viewModel.user, isNull);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.isPasswordVisible, false);
      });
    });

    group('setUser', () {
      test('should set user and update state to authenticated', () {
        // Act
        viewModel.setUser(tUser);

        // Assert
        expect(viewModel.user, tUser);
        expect(viewModel.state, AuthState.authenticated);
      });
    });
  });
}
