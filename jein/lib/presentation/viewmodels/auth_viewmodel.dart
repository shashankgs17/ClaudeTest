/// Jein - German Vocabulary App
///
/// ViewModel for authentication-related screens.
/// Manages login, registration, and logout state.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/foundation.dart';

import '../../core/usecases/usecase.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/register_usecase.dart';

/// State representing different authentication states.
enum AuthState {
  /// Initial state, not authenticated
  initial,

  /// Currently loading/processing
  loading,

  /// Successfully authenticated
  authenticated,

  /// Authentication failed or logged out
  unauthenticated,

  /// Error occurred during authentication
  error,
}

/// ViewModel for managing authentication state and operations.
///
/// This ViewModel follows the MVVM pattern and uses Provider for
/// state management. It communicates with use cases from the domain layer.
///
/// Usage:
/// ```dart
/// final authViewModel = context.read<AuthViewModel>();
/// await authViewModel.login('username', 'password');
///
/// // Check state
/// if (authViewModel.state == AuthState.authenticated) {
///   // Navigate to home
/// }
/// ```
class AuthViewModel extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;

  /// Current authentication state
  AuthState _state = AuthState.initial;
  AuthState get state => _state;

  /// Current authenticated user
  User? _user;
  User? get user => _user;

  /// Error message if authentication failed
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Whether password is visible in text field
  bool _isPasswordVisible = false;
  bool get isPasswordVisible => _isPasswordVisible;

  AuthViewModel({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase;

  /// Toggles password visibility.
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  /// Logs in a user with the given credentials.
  ///
  /// Parameters:
  /// - [username]: The user's username
  /// - [password]: The user's password
  ///
  /// Updates [state] to [AuthState.authenticated] on success,
  /// or [AuthState.error] on failure with [errorMessage] set.
  Future<void> login(String username, String password) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _loginUseCase(LoginParams(
      username: username,
      password: password,
    ));

    result.fold(
      (failure) {
        _state = AuthState.error;
        _errorMessage = failure.message ?? 'Login failed';
        _user = null;
      },
      (user) {
        _state = AuthState.authenticated;
        _user = user;
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Registers a new user with the given credentials.
  ///
  /// Parameters:
  /// - [username]: The user's chosen username
  /// - [password]: The user's chosen password
  ///
  /// Updates [state] to [AuthState.authenticated] on success,
  /// or [AuthState.error] on failure with [errorMessage] set.
  Future<void> register(String username, String password) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _registerUseCase(RegisterParams(
      username: username,
      password: password,
    ));

    result.fold(
      (failure) {
        _state = AuthState.error;
        _errorMessage = failure.message ?? 'Registration failed';
        _user = null;
      },
      (user) {
        _state = AuthState.authenticated;
        _user = user;
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Logs out the current user.
  ///
  /// Updates [state] to [AuthState.unauthenticated] on success.
  Future<void> logout() async {
    _state = AuthState.loading;
    notifyListeners();

    final result = await _logoutUseCase(const NoParams());

    result.fold(
      (failure) {
        _state = AuthState.error;
        _errorMessage = failure.message ?? 'Logout failed';
      },
      (_) {
        _state = AuthState.unauthenticated;
        _user = null;
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Clears any error messages.
  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _state = AuthState.initial;
    }
    notifyListeners();
  }

  /// Resets the ViewModel to initial state.
  void reset() {
    _state = AuthState.initial;
    _user = null;
    _errorMessage = null;
    _isPasswordVisible = false;
    notifyListeners();
  }

  /// Sets the user directly (used for session restoration).
  void setUser(User user) {
    _user = user;
    _state = AuthState.authenticated;
    notifyListeners();
  }
}
