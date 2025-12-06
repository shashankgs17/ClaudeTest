/// Jein - German Vocabulary App
///
/// Local data source for user operations using Hive.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/error/exceptions.dart';
import '../models/user_model.dart';

/// Abstract interface for user local data source.
///
/// Defines the contract for local user data operations.
abstract class UserLocalDataSource {
  /// Creates a new user in local storage.
  Future<UserModel> createUser({
    required String username,
    required String password,
  });

  /// Authenticates user with credentials.
  Future<UserModel> login({
    required String username,
    required String password,
  });

  /// Logs out the current user.
  Future<void> logout();

  /// Gets the current logged-in user.
  Future<UserModel> getCurrentUser();

  /// Checks if a user is logged in.
  Future<bool> isLoggedIn();

  /// Updates user data.
  Future<UserModel> updateUser(UserModel user);

  /// Checks if onboarding is completed.
  Future<bool> isOnboardingCompleted();

  /// Marks onboarding as completed.
  Future<void> completeOnboarding(String userId);

  /// Deletes a user.
  Future<void> deleteUser(String userId);
}

/// Implementation of [UserLocalDataSource] using Hive and SharedPreferences.
class UserLocalDataSourceImpl implements UserLocalDataSource {
  final Box<UserModel> userBox;
  final SharedPreferences sharedPreferences;

  UserLocalDataSourceImpl({
    required this.userBox,
    required this.sharedPreferences,
  });

  /// Hashes a password using SHA-256.
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Generates a unique user ID.
  String _generateUserId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  @override
  Future<UserModel> createUser({
    required String username,
    required String password,
  }) async {
    try {
      // Check if username already exists
      final existingUser = userBox.values.where(
        (user) => user.username.toLowerCase() == username.toLowerCase(),
      );

      if (existingUser.isNotEmpty) {
        throw const AuthException(message: 'Username already exists');
      }

      // Create new user
      final userId = _generateUserId();
      final passwordHash = _hashPassword(password);

      final user = UserModel(
        id: userId,
        username: username,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
        passwordHash: passwordHash,
      );

      // Save to Hive
      await userBox.put(userId, user);

      // Save current user ID to SharedPreferences
      await sharedPreferences.setString(StorageKeys.currentUserId, userId);
      await sharedPreferences.setBool(StorageKeys.isLoggedIn, true);

      return user;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw StorageException(message: 'Failed to create user: $e');
    }
  }

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    try {
      // Find user by username
      final users = userBox.values.where(
        (user) => user.username.toLowerCase() == username.toLowerCase(),
      );

      if (users.isEmpty) {
        throw const AuthException(message: 'User not found');
      }

      final user = users.first;
      final passwordHash = _hashPassword(password);

      if (user.passwordHash != passwordHash) {
        throw const AuthException(message: 'Invalid password');
      }

      // Update last login
      final updatedUser = user.copyWith(lastLoginAt: DateTime.now());
      await userBox.put(user.id, updatedUser as UserModel);

      // Save session
      await sharedPreferences.setString(StorageKeys.currentUserId, user.id);
      await sharedPreferences.setBool(StorageKeys.isLoggedIn, true);

      return updatedUser;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw StorageException(message: 'Failed to login: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await sharedPreferences.remove(StorageKeys.currentUserId);
      await sharedPreferences.setBool(StorageKeys.isLoggedIn, false);
    } catch (e) {
      throw StorageException(message: 'Failed to logout: $e');
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final userId = sharedPreferences.getString(StorageKeys.currentUserId);

      if (userId == null) {
        throw const AuthException(message: 'No user logged in');
      }

      final user = userBox.get(userId);

      if (user == null) {
        throw const NotFoundException(message: 'User not found');
      }

      return user;
    } catch (e) {
      if (e is AuthException || e is NotFoundException) rethrow;
      throw StorageException(message: 'Failed to get current user: $e');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return sharedPreferences.getBool(StorageKeys.isLoggedIn) ?? false;
  }

  @override
  Future<UserModel> updateUser(UserModel user) async {
    try {
      await userBox.put(user.id, user);
      return user;
    } catch (e) {
      throw StorageException(message: 'Failed to update user: $e');
    }
  }

  @override
  Future<bool> isOnboardingCompleted() async {
    return sharedPreferences.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  @override
  Future<void> completeOnboarding(String userId) async {
    try {
      await sharedPreferences.setBool(StorageKeys.onboardingCompleted, true);

      final user = userBox.get(userId);
      if (user != null) {
        final updatedUser = user.copyWith(onboardingCompleted: true);
        await userBox.put(userId, updatedUser as UserModel);
      }
    } catch (e) {
      throw StorageException(message: 'Failed to complete onboarding: $e');
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      await userBox.delete(userId);

      final currentUserId =
          sharedPreferences.getString(StorageKeys.currentUserId);
      if (currentUserId == userId) {
        await logout();
      }
    } catch (e) {
      throw StorageException(message: 'Failed to delete user: $e');
    }
  }
}
