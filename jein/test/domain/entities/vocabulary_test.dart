/// Jein - German Vocabulary App
///
/// Unit tests for Vocabulary entity.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter_test/flutter_test.dart';
import 'package:jein/domain/entities/user.dart';
import 'package:jein/domain/entities/vocabulary.dart';

void main() {
  group('Vocabulary Entity', () {
    late Vocabulary vocabulary;

    setUp(() {
      vocabulary = const Vocabulary(
        id: 'v001',
        german: 'Hund',
        english: 'Dog',
        pronunciation: 'hoont',
        exampleGerman: 'Der Hund ist groß.',
        exampleEnglish: 'The dog is big.',
        partOfSpeech: PartOfSpeech.noun,
        gender: GermanGender.masculine,
        plural: 'Hunde',
        level: VocabularyLevel.beginner,
        category: VocabularyCategory.animals,
        learningStatus: LearningStatus.learning,
        reviewCount: 5,
        correctCount: 4,
        isFavorite: true,
      );
    });

    test('should create Vocabulary with all properties', () {
      expect(vocabulary.id, 'v001');
      expect(vocabulary.german, 'Hund');
      expect(vocabulary.english, 'Dog');
      expect(vocabulary.pronunciation, 'hoont');
      expect(vocabulary.partOfSpeech, PartOfSpeech.noun);
      expect(vocabulary.gender, GermanGender.masculine);
      expect(vocabulary.plural, 'Hunde');
      expect(vocabulary.level, VocabularyLevel.beginner);
      expect(vocabulary.category, VocabularyCategory.animals);
      expect(vocabulary.learningStatus, LearningStatus.learning);
      expect(vocabulary.reviewCount, 5);
      expect(vocabulary.correctCount, 4);
      expect(vocabulary.isFavorite, true);
    });

    test('should create Vocabulary with default values', () {
      const newVocab = Vocabulary(
        id: 'v002',
        german: 'ja',
        english: 'yes',
        level: VocabularyLevel.beginner,
      );

      expect(newVocab.partOfSpeech, PartOfSpeech.noun);
      expect(newVocab.gender, isNull);
      expect(newVocab.category, VocabularyCategory.general);
      expect(newVocab.learningStatus, LearningStatus.notStarted);
      expect(newVocab.reviewCount, 0);
      expect(newVocab.correctCount, 0);
      expect(newVocab.isFavorite, false);
    });

    test('accuracy should calculate correct percentage', () {
      expect(vocabulary.accuracy, 80.0);

      const noReviews = Vocabulary(
        id: 'v003',
        german: 'test',
        english: 'test',
        level: VocabularyLevel.beginner,
        reviewCount: 0,
        correctCount: 0,
      );
      expect(noReviews.accuracy, 0.0);
    });

    test('germanWithArticle should return word with article for nouns', () {
      expect(vocabulary.germanWithArticle, 'der Hund');

      const feminineNoun = Vocabulary(
        id: 'v004',
        german: 'Katze',
        english: 'Cat',
        partOfSpeech: PartOfSpeech.noun,
        gender: GermanGender.feminine,
        level: VocabularyLevel.beginner,
      );
      expect(feminineNoun.germanWithArticle, 'die Katze');

      const neuterNoun = Vocabulary(
        id: 'v005',
        german: 'Kind',
        english: 'Child',
        partOfSpeech: PartOfSpeech.noun,
        gender: GermanGender.neuter,
        level: VocabularyLevel.beginner,
      );
      expect(neuterNoun.germanWithArticle, 'das Kind');
    });

    test('germanWithArticle should return just word for non-nouns', () {
      const verb = Vocabulary(
        id: 'v006',
        german: 'gehen',
        english: 'to go',
        partOfSpeech: PartOfSpeech.verb,
        level: VocabularyLevel.beginner,
      );
      expect(verb.germanWithArticle, 'gehen');
    });

    test('copyWith should create new Vocabulary with updated properties', () {
      final updatedVocab = vocabulary.copyWith(
        english: 'Canine',
        isFavorite: false,
      );

      expect(updatedVocab.english, 'Canine');
      expect(updatedVocab.isFavorite, false);
      expect(updatedVocab.german, vocabulary.german); // unchanged
      expect(updatedVocab.id, vocabulary.id); // unchanged
    });

    test('two Vocabularies with same properties should be equal', () {
      const sameVocab = Vocabulary(
        id: 'v001',
        german: 'Hund',
        english: 'Dog',
        pronunciation: 'hoont',
        exampleGerman: 'Der Hund ist groß.',
        exampleEnglish: 'The dog is big.',
        partOfSpeech: PartOfSpeech.noun,
        gender: GermanGender.masculine,
        plural: 'Hunde',
        level: VocabularyLevel.beginner,
        category: VocabularyCategory.animals,
        learningStatus: LearningStatus.learning,
        reviewCount: 5,
        correctCount: 4,
        isFavorite: true,
      );

      expect(vocabulary, equals(sameVocab));
    });
  });

  group('GermanGender', () {
    test('article should return correct article', () {
      expect(GermanGender.masculine.article, 'der');
      expect(GermanGender.feminine.article, 'die');
      expect(GermanGender.neuter.article, 'das');
    });

    test('displayName should return correct label', () {
      expect(GermanGender.masculine.displayName, 'Masculine (der)');
      expect(GermanGender.feminine.displayName, 'Feminine (die)');
      expect(GermanGender.neuter.displayName, 'Neuter (das)');
    });
  });

  group('PartOfSpeech', () {
    test('displayName should return correct English name', () {
      expect(PartOfSpeech.noun.displayName, 'Noun');
      expect(PartOfSpeech.verb.displayName, 'Verb');
      expect(PartOfSpeech.adjective.displayName, 'Adjective');
      expect(PartOfSpeech.adverb.displayName, 'Adverb');
    });

    test('germanName should return correct German name', () {
      expect(PartOfSpeech.noun.germanName, 'Substantiv');
      expect(PartOfSpeech.verb.germanName, 'Verb');
      expect(PartOfSpeech.adjective.germanName, 'Adjektiv');
    });
  });

  group('VocabularyCategory', () {
    test('displayName should return correct name', () {
      expect(VocabularyCategory.greetings.displayName, 'Greetings');
      expect(VocabularyCategory.food.displayName, 'Food & Drinks');
      expect(VocabularyCategory.family.displayName, 'Family');
    });
  });

  group('LearningStatus', () {
    test('displayName should return correct name', () {
      expect(LearningStatus.notStarted.displayName, 'Not Started');
      expect(LearningStatus.learning.displayName, 'Learning');
      expect(LearningStatus.reviewing.displayName, 'Reviewing');
      expect(LearningStatus.mastered.displayName, 'Mastered');
    });
  });
}
