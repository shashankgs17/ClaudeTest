/// Jein - German Vocabulary App
///
/// Vocabulary entity representing a German word with its translation.
/// This is a pure domain object without any data layer dependencies.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:equatable/equatable.dart';

import 'user.dart';

/// Vocabulary entity representing a German word with its English translation.
///
/// Contains word information including pronunciation, examples, and learning status.
///
/// Example:
/// ```dart
/// final word = Vocabulary(
///   id: '1',
///   german: 'Hallo',
///   english: 'Hello',
///   level: VocabularyLevel.beginner,
///   category: VocabularyCategory.greetings,
/// );
/// ```
class Vocabulary extends Equatable {
  /// Unique identifier for the vocabulary word
  final String id;

  /// The German word
  final String german;

  /// The English translation
  final String english;

  /// Phonetic pronunciation guide
  final String? pronunciation;

  /// Example sentence in German
  final String? exampleGerman;

  /// Example sentence translation in English
  final String? exampleEnglish;

  /// Part of speech (noun, verb, adjective, etc.)
  final PartOfSpeech partOfSpeech;

  /// Gender for nouns (der, die, das)
  final GermanGender? gender;

  /// Plural form for nouns
  final String? plural;

  /// Vocabulary difficulty level
  final VocabularyLevel level;

  /// Category/topic of the word
  final VocabularyCategory category;

  /// User's learning status for this word
  final LearningStatus learningStatus;

  /// Number of times the user has reviewed this word
  final int reviewCount;

  /// Number of times the user got this word correct
  final int correctCount;

  /// Last time the word was reviewed
  final DateTime? lastReviewedAt;

  /// Whether this word is marked as favorite
  final bool isFavorite;

  const Vocabulary({
    required this.id,
    required this.german,
    required this.english,
    this.pronunciation,
    this.exampleGerman,
    this.exampleEnglish,
    this.partOfSpeech = PartOfSpeech.noun,
    this.gender,
    this.plural,
    required this.level,
    this.category = VocabularyCategory.general,
    this.learningStatus = LearningStatus.notStarted,
    this.reviewCount = 0,
    this.correctCount = 0,
    this.lastReviewedAt,
    this.isFavorite = false,
  });

  /// Creates a copy of this Vocabulary with the given fields replaced.
  Vocabulary copyWith({
    String? id,
    String? german,
    String? english,
    String? pronunciation,
    String? exampleGerman,
    String? exampleEnglish,
    PartOfSpeech? partOfSpeech,
    GermanGender? gender,
    String? plural,
    VocabularyLevel? level,
    VocabularyCategory? category,
    LearningStatus? learningStatus,
    int? reviewCount,
    int? correctCount,
    DateTime? lastReviewedAt,
    bool? isFavorite,
  }) {
    return Vocabulary(
      id: id ?? this.id,
      german: german ?? this.german,
      english: english ?? this.english,
      pronunciation: pronunciation ?? this.pronunciation,
      exampleGerman: exampleGerman ?? this.exampleGerman,
      exampleEnglish: exampleEnglish ?? this.exampleEnglish,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      gender: gender ?? this.gender,
      plural: plural ?? this.plural,
      level: level ?? this.level,
      category: category ?? this.category,
      learningStatus: learningStatus ?? this.learningStatus,
      reviewCount: reviewCount ?? this.reviewCount,
      correctCount: correctCount ?? this.correctCount,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// Calculates the accuracy percentage for this word.
  double get accuracy {
    if (reviewCount == 0) return 0;
    return (correctCount / reviewCount) * 100;
  }

  /// Returns the full German word with article if applicable.
  String get germanWithArticle {
    if (partOfSpeech == PartOfSpeech.noun && gender != null) {
      return '${gender!.article} $german';
    }
    return german;
  }

  @override
  List<Object?> get props => [
        id,
        german,
        english,
        pronunciation,
        exampleGerman,
        exampleEnglish,
        partOfSpeech,
        gender,
        plural,
        level,
        category,
        learningStatus,
        reviewCount,
        correctCount,
        lastReviewedAt,
        isFavorite,
      ];

  @override
  String toString() => 'Vocabulary(german: $german, english: $english)';
}

/// German noun genders.
enum GermanGender {
  /// Masculine (der)
  masculine,

  /// Feminine (die)
  feminine,

  /// Neuter (das)
  neuter,
}

/// Extension methods for [GermanGender].
extension GermanGenderExtension on GermanGender {
  /// Returns the German article for this gender.
  String get article {
    switch (this) {
      case GermanGender.masculine:
        return 'der';
      case GermanGender.feminine:
        return 'die';
      case GermanGender.neuter:
        return 'das';
    }
  }

  /// Returns the display name for this gender.
  String get displayName {
    switch (this) {
      case GermanGender.masculine:
        return 'Masculine (der)';
      case GermanGender.feminine:
        return 'Feminine (die)';
      case GermanGender.neuter:
        return 'Neuter (das)';
    }
  }
}

/// Parts of speech for vocabulary words.
enum PartOfSpeech {
  noun,
  verb,
  adjective,
  adverb,
  pronoun,
  preposition,
  conjunction,
  interjection,
  article,
  numeral,
  phrase,
}

/// Extension methods for [PartOfSpeech].
extension PartOfSpeechExtension on PartOfSpeech {
  /// Returns the display name for this part of speech.
  String get displayName {
    switch (this) {
      case PartOfSpeech.noun:
        return 'Noun';
      case PartOfSpeech.verb:
        return 'Verb';
      case PartOfSpeech.adjective:
        return 'Adjective';
      case PartOfSpeech.adverb:
        return 'Adverb';
      case PartOfSpeech.pronoun:
        return 'Pronoun';
      case PartOfSpeech.preposition:
        return 'Preposition';
      case PartOfSpeech.conjunction:
        return 'Conjunction';
      case PartOfSpeech.interjection:
        return 'Interjection';
      case PartOfSpeech.article:
        return 'Article';
      case PartOfSpeech.numeral:
        return 'Numeral';
      case PartOfSpeech.phrase:
        return 'Phrase';
    }
  }

  /// Returns the German translation for this part of speech.
  String get germanName {
    switch (this) {
      case PartOfSpeech.noun:
        return 'Substantiv';
      case PartOfSpeech.verb:
        return 'Verb';
      case PartOfSpeech.adjective:
        return 'Adjektiv';
      case PartOfSpeech.adverb:
        return 'Adverb';
      case PartOfSpeech.pronoun:
        return 'Pronomen';
      case PartOfSpeech.preposition:
        return 'Präposition';
      case PartOfSpeech.conjunction:
        return 'Konjunktion';
      case PartOfSpeech.interjection:
        return 'Interjektion';
      case PartOfSpeech.article:
        return 'Artikel';
      case PartOfSpeech.numeral:
        return 'Zahlwort';
      case PartOfSpeech.phrase:
        return 'Redewendung';
    }
  }
}

/// Vocabulary categories/topics.
enum VocabularyCategory {
  general,
  greetings,
  numbers,
  colors,
  family,
  food,
  clothing,
  body,
  animals,
  nature,
  weather,
  time,
  travel,
  work,
  education,
  health,
  sports,
  hobbies,
  technology,
  emotions,
}

/// Extension methods for [VocabularyCategory].
extension VocabularyCategoryExtension on VocabularyCategory {
  /// Returns the display name for this category.
  String get displayName {
    switch (this) {
      case VocabularyCategory.general:
        return 'General';
      case VocabularyCategory.greetings:
        return 'Greetings';
      case VocabularyCategory.numbers:
        return 'Numbers';
      case VocabularyCategory.colors:
        return 'Colors';
      case VocabularyCategory.family:
        return 'Family';
      case VocabularyCategory.food:
        return 'Food & Drinks';
      case VocabularyCategory.clothing:
        return 'Clothing';
      case VocabularyCategory.body:
        return 'Body Parts';
      case VocabularyCategory.animals:
        return 'Animals';
      case VocabularyCategory.nature:
        return 'Nature';
      case VocabularyCategory.weather:
        return 'Weather';
      case VocabularyCategory.time:
        return 'Time & Dates';
      case VocabularyCategory.travel:
        return 'Travel';
      case VocabularyCategory.work:
        return 'Work & Business';
      case VocabularyCategory.education:
        return 'Education';
      case VocabularyCategory.health:
        return 'Health';
      case VocabularyCategory.sports:
        return 'Sports';
      case VocabularyCategory.hobbies:
        return 'Hobbies';
      case VocabularyCategory.technology:
        return 'Technology';
      case VocabularyCategory.emotions:
        return 'Emotions';
    }
  }

  /// Returns an icon code point for this category.
  int get iconCodePoint {
    switch (this) {
      case VocabularyCategory.general:
        return 0xe0b7; // chat
      case VocabularyCategory.greetings:
        return 0xe7fd; // waving_hand
      case VocabularyCategory.numbers:
        return 0xe94b; // numbers
      case VocabularyCategory.colors:
        return 0xe40a; // palette
      case VocabularyCategory.family:
        return 0xe7ef; // family_restroom
      case VocabularyCategory.food:
        return 0xea61; // restaurant
      case VocabularyCategory.clothing:
        return 0xe0be; // checkroom
      case VocabularyCategory.body:
        return 0xe7fb; // accessibility
      case VocabularyCategory.animals:
        return 0xe91d; // pets
      case VocabularyCategory.nature:
        return 0xe56e; // park
      case VocabularyCategory.weather:
        return 0xebdb; // cloud
      case VocabularyCategory.time:
        return 0xe8b5; // schedule
      case VocabularyCategory.travel:
        return 0xe539; // flight
      case VocabularyCategory.work:
        return 0xe943; // work
      case VocabularyCategory.education:
        return 0xe80c; // school
      case VocabularyCategory.health:
        return 0xe3f3; // health_and_safety
      case VocabularyCategory.sports:
        return 0xeb44; // sports_soccer
      case VocabularyCategory.hobbies:
        return 0xea65; // interests
      case VocabularyCategory.technology:
        return 0xe1e1; // devices
      case VocabularyCategory.emotions:
        return 0xe7f2; // mood
    }
  }
}

/// Learning status for vocabulary words.
enum LearningStatus {
  /// Word has not been studied yet
  notStarted,

  /// Word is currently being learned
  learning,

  /// Word has been reviewed but needs more practice
  reviewing,

  /// Word has been mastered
  mastered,
}

/// Extension methods for [LearningStatus].
extension LearningStatusExtension on LearningStatus {
  /// Returns the display name for this status.
  String get displayName {
    switch (this) {
      case LearningStatus.notStarted:
        return 'Not Started';
      case LearningStatus.learning:
        return 'Learning';
      case LearningStatus.reviewing:
        return 'Reviewing';
      case LearningStatus.mastered:
        return 'Mastered';
    }
  }

  /// Returns a color code point for this status.
  int get colorValue {
    switch (this) {
      case LearningStatus.notStarted:
        return 0xFF9E9E9E; // grey
      case LearningStatus.learning:
        return 0xFF2196F3; // blue
      case LearningStatus.reviewing:
        return 0xFFFF9800; // orange
      case LearningStatus.mastered:
        return 0xFF4CAF50; // green
    }
  }
}
