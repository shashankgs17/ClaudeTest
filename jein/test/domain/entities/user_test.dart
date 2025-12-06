/// Jein - German Vocabulary App
///
/// Unit tests for User entity.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter_test/flutter_test.dart';
import 'package:jein/domain/entities/user.dart';

void main() {
  group('User Entity', () {
    late User user;

    setUp(() {
      user = User(
        id: '123',
        username: 'testuser',
        email: 'test@example.com',
        createdAt: DateTime(2024, 1, 1),
        wordsLearned: 50,
        streakDays: 5,
        currentLevel: VocabularyLevel.intermediate,
        dailyGoal: 10,
        onboardingCompleted: true,
      );
    });

    test('should create User with required properties', () {
      expect(user.id, '123');
      expect(user.username, 'testuser');
      expect(user.email, 'test@example.com');
      expect(user.wordsLearned, 50);
      expect(user.streakDays, 5);
      expect(user.currentLevel, VocabularyLevel.intermediate);
    });

    test('should create User with default values', () {
      final newUser = User(
        id: '456',
        username: 'newuser',
        createdAt: DateTime.now(),
      );

      expect(newUser.wordsLearned, 0);
      expect(newUser.streakDays, 0);
      expect(newUser.currentLevel, VocabularyLevel.beginner);
      expect(newUser.dailyGoal, 10);
      expect(newUser.onboardingCompleted, false);
      expect(newUser.email, isNull);
      expect(newUser.avatarUrl, isNull);
    });

    test('copyWith should create new User with updated properties', () {
      final updatedUser = user.copyWith(
        username: 'updateduser',
        wordsLearned: 100,
      );

      expect(updatedUser.username, 'updateduser');
      expect(updatedUser.wordsLearned, 100);
      expect(updatedUser.id, user.id); // unchanged
      expect(updatedUser.email, user.email); // unchanged
    });

    test('copyWith should preserve original values when not specified', () {
      final copiedUser = user.copyWith();

      expect(copiedUser.id, user.id);
      expect(copiedUser.username, user.username);
      expect(copiedUser.email, user.email);
      expect(copiedUser.wordsLearned, user.wordsLearned);
      expect(copiedUser.streakDays, user.streakDays);
    });

    test('props should return all properties for equality comparison', () {
      final sameUser = User(
        id: '123',
        username: 'testuser',
        email: 'test@example.com',
        createdAt: DateTime(2024, 1, 1),
        wordsLearned: 50,
        streakDays: 5,
        currentLevel: VocabularyLevel.intermediate,
        dailyGoal: 10,
        onboardingCompleted: true,
      );

      expect(user.props, sameUser.props);
    });

    test('two Users with same properties should be equal', () {
      final sameUser = User(
        id: '123',
        username: 'testuser',
        email: 'test@example.com',
        createdAt: DateTime(2024, 1, 1),
        wordsLearned: 50,
        streakDays: 5,
        currentLevel: VocabularyLevel.intermediate,
        dailyGoal: 10,
        onboardingCompleted: true,
      );

      expect(user, equals(sameUser));
    });

    test('toString should return readable representation', () {
      final result = user.toString();

      expect(result, contains('User'));
      expect(result, contains('123'));
      expect(result, contains('testuser'));
    });
  });

  group('VocabularyLevel', () {
    test('displayName should return correct label', () {
      expect(VocabularyLevel.beginner.displayName, 'Beginner (A1)');
      expect(VocabularyLevel.intermediate.displayName, 'Intermediate (A2-B1)');
      expect(VocabularyLevel.advanced.displayName, 'Advanced (B2)');
      expect(VocabularyLevel.expert.displayName, 'Expert (C1-C2)');
    });

    test('description should return correct description', () {
      expect(VocabularyLevel.beginner.description, 'Basic everyday vocabulary');
      expect(
          VocabularyLevel.intermediate.description, 'Common vocabulary for daily life');
      expect(VocabularyLevel.advanced.description,
          'Complex vocabulary for discussions');
      expect(VocabularyLevel.expert.description,
          'Advanced vocabulary for fluency');
    });

    test('wordRange should return correct range', () {
      expect(VocabularyLevel.beginner.wordRange, '0 - 500 words');
      expect(VocabularyLevel.intermediate.wordRange, '500 - 1,500 words');
      expect(VocabularyLevel.advanced.wordRange, '1,500 - 3,000 words');
      expect(VocabularyLevel.expert.wordRange, '3,000+ words');
    });
  });
}
