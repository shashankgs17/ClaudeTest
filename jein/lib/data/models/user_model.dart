/// Jein - German Vocabulary App
///
/// User model for data layer operations with Hive support.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:hive/hive.dart';

import '../../domain/entities/user.dart';

part 'user_model.g.dart';

/// User model for local storage with Hive.
///
/// This model extends the domain [User] entity and adds
/// serialization support for Hive database storage.
///
/// The model uses Hive type adapters for efficient local storage.
@HiveType(typeId: 0)
class UserModel extends User {
  @override
  @HiveField(0)
  final String id;

  @override
  @HiveField(1)
  final String username;

  @override
  @HiveField(2)
  final String? email;

  @override
  @HiveField(3)
  final String? avatarUrl;

  @override
  @HiveField(4)
  final DateTime createdAt;

  @override
  @HiveField(5)
  final DateTime? lastLoginAt;

  @override
  @HiveField(6)
  final int wordsLearned;

  @override
  @HiveField(7)
  final int streakDays;

  @HiveField(8)
  final int currentLevelIndex;

  @override
  @HiveField(9)
  final int dailyGoal;

  @override
  @HiveField(10)
  final bool onboardingCompleted;

  /// Hashed password for local authentication
  @HiveField(11)
  final String passwordHash;

  const UserModel({
    required this.id,
    required this.username,
    this.email,
    this.avatarUrl,
    required this.createdAt,
    this.lastLoginAt,
    this.wordsLearned = 0,
    this.streakDays = 0,
    this.currentLevelIndex = 0,
    this.dailyGoal = 10,
    this.onboardingCompleted = false,
    required this.passwordHash,
  }) : super(
          id: id,
          username: username,
          email: email,
          avatarUrl: avatarUrl,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
          wordsLearned: wordsLearned,
          streakDays: streakDays,
          currentLevel: VocabularyLevel.values[currentLevelIndex],
          dailyGoal: dailyGoal,
          onboardingCompleted: onboardingCompleted,
        );

  /// Creates a [UserModel] from a domain [User] entity.
  factory UserModel.fromEntity(User user, String passwordHash) {
    return UserModel(
      id: user.id,
      username: user.username,
      email: user.email,
      avatarUrl: user.avatarUrl,
      createdAt: user.createdAt,
      lastLoginAt: user.lastLoginAt,
      wordsLearned: user.wordsLearned,
      streakDays: user.streakDays,
      currentLevelIndex: user.currentLevel.index,
      dailyGoal: user.dailyGoal,
      onboardingCompleted: user.onboardingCompleted,
      passwordHash: passwordHash,
    );
  }

  /// Creates a [UserModel] from a JSON map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      wordsLearned: json['wordsLearned'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 0,
      currentLevelIndex: json['currentLevelIndex'] as int? ?? 0,
      dailyGoal: json['dailyGoal'] as int? ?? 10,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      passwordHash: json['passwordHash'] as String,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'wordsLearned': wordsLearned,
      'streakDays': streakDays,
      'currentLevelIndex': currentLevelIndex,
      'dailyGoal': dailyGoal,
      'onboardingCompleted': onboardingCompleted,
      'passwordHash': passwordHash,
    };
  }

  /// Converts this model to a domain [User] entity.
  User toEntity() {
    return User(
      id: id,
      username: username,
      email: email,
      avatarUrl: avatarUrl,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt,
      wordsLearned: wordsLearned,
      streakDays: streakDays,
      currentLevel: VocabularyLevel.values[currentLevelIndex],
      dailyGoal: dailyGoal,
      onboardingCompleted: onboardingCompleted,
    );
  }

  /// Creates a copy with updated fields.
  @override
  UserModel copyWith({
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
    String? passwordHash,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      wordsLearned: wordsLearned ?? this.wordsLearned,
      streakDays: streakDays ?? this.streakDays,
      currentLevelIndex: currentLevel?.index ?? currentLevelIndex,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }
}
