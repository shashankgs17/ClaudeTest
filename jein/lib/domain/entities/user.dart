/// Jein - German Vocabulary App
///
/// User entity representing a user in the domain layer.
/// This is a pure domain object without any data layer dependencies.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:equatable/equatable.dart';

/// User entity representing a learner in the application.
///
/// Contains user information and learning statistics.
/// This entity is used across the domain and presentation layers.
///
/// Example:
/// ```dart
/// final user = User(
///   id: '123',
///   username: 'learner',
///   email: 'learner@example.com',
///   createdAt: DateTime.now(),
/// );
/// ```
class User extends Equatable {
  /// Unique identifier for the user
  final String id;

  /// User's display name
  final String username;

  /// User's email address (optional for local-only storage)
  final String? email;

  /// URL or path to user's avatar image
  final String? avatarUrl;

  /// Account creation timestamp
  final DateTime createdAt;

  /// Last login timestamp
  final DateTime? lastLoginAt;

  /// Total words learned by the user
  final int wordsLearned;

  /// Current learning streak in days
  final int streakDays;

  /// User's current vocabulary level
  final VocabularyLevel currentLevel;

  /// Daily learning goal (number of words)
  final int dailyGoal;

  /// Whether the user has completed onboarding
  final bool onboardingCompleted;

  const User({
    required this.id,
    required this.username,
    this.email,
    this.avatarUrl,
    required this.createdAt,
    this.lastLoginAt,
    this.wordsLearned = 0,
    this.streakDays = 0,
    this.currentLevel = VocabularyLevel.beginner,
    this.dailyGoal = 10,
    this.onboardingCompleted = false,
  });

  /// Creates a copy of this User with the given fields replaced.
  User copyWith({
    String? id,
    String? username,
    String? email,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    int? wordsLearned,
    int? streakDays,
    VocabularyLevel? currentLevel,
    int? dailyGoal,
    bool? onboardingCompleted,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      wordsLearned: wordsLearned ?? this.wordsLearned,
      streakDays: streakDays ?? this.streakDays,
      currentLevel: currentLevel ?? this.currentLevel,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        avatarUrl,
        createdAt,
        lastLoginAt,
        wordsLearned,
        streakDays,
        currentLevel,
        dailyGoal,
        onboardingCompleted,
      ];

  @override
  String toString() => 'User(id: $id, username: $username, level: $currentLevel)';
}

/// Vocabulary proficiency levels.
///
/// Represents the user's current proficiency level in German vocabulary.
/// Each level corresponds to a range of vocabulary complexity.
enum VocabularyLevel {
  /// A1 level - Basic vocabulary (0-500 words)
  beginner,

  /// A2-B1 level - Elementary vocabulary (500-1500 words)
  intermediate,

  /// B2 level - Upper intermediate vocabulary (1500-3000 words)
  advanced,

  /// C1-C2 level - Expert vocabulary (3000+ words)
  expert,
}

/// Extension methods for [VocabularyLevel].
extension VocabularyLevelExtension on VocabularyLevel {
  /// Returns the display name for the level.
  String get displayName {
    switch (this) {
      case VocabularyLevel.beginner:
        return 'Beginner (A1)';
      case VocabularyLevel.intermediate:
        return 'Intermediate (A2-B1)';
      case VocabularyLevel.advanced:
        return 'Advanced (B2)';
      case VocabularyLevel.expert:
        return 'Expert (C1-C2)';
    }
  }

  /// Returns the description for the level.
  String get description {
    switch (this) {
      case VocabularyLevel.beginner:
        return 'Basic everyday vocabulary';
      case VocabularyLevel.intermediate:
        return 'Common vocabulary for daily life';
      case VocabularyLevel.advanced:
        return 'Complex vocabulary for discussions';
      case VocabularyLevel.expert:
        return 'Advanced vocabulary for fluency';
    }
  }

  /// Returns the word count range for the level.
  String get wordRange {
    switch (this) {
      case VocabularyLevel.beginner:
        return '0 - 500 words';
      case VocabularyLevel.intermediate:
        return '500 - 1,500 words';
      case VocabularyLevel.advanced:
        return '1,500 - 3,000 words';
      case VocabularyLevel.expert:
        return '3,000+ words';
    }
  }
}
