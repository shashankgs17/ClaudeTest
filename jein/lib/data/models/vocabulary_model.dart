/// Jein - German Vocabulary App
///
/// Vocabulary model for data layer operations with Hive support.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:hive/hive.dart';

import '../../domain/entities/user.dart';
import '../../domain/entities/vocabulary.dart';

part 'vocabulary_model.g.dart';

/// Vocabulary model for local storage with Hive.
///
/// This model extends the domain [Vocabulary] entity and adds
/// serialization support for Hive database storage.
@HiveType(typeId: 1)
class VocabularyModel extends Vocabulary {
  @override
  @HiveField(0)
  final String id;

  @override
  @HiveField(1)
  final String german;

  @override
  @HiveField(2)
  final String english;

  @override
  @HiveField(3)
  final String? pronunciation;

  @override
  @HiveField(4)
  final String? exampleGerman;

  @override
  @HiveField(5)
  final String? exampleEnglish;

  @HiveField(6)
  final int partOfSpeechIndex;

  @HiveField(7)
  final int? genderIndex;

  @override
  @HiveField(8)
  final String? plural;

  @HiveField(9)
  final int levelIndex;

  @HiveField(10)
  final int categoryIndex;

  @HiveField(11)
  final int learningStatusIndex;

  @override
  @HiveField(12)
  final int reviewCount;

  @override
  @HiveField(13)
  final int correctCount;

  @override
  @HiveField(14)
  final DateTime? lastReviewedAt;

  @override
  @HiveField(15)
  final bool isFavorite;

  const VocabularyModel({
    required this.id,
    required this.german,
    required this.english,
    this.pronunciation,
    this.exampleGerman,
    this.exampleEnglish,
    this.partOfSpeechIndex = 0,
    this.genderIndex,
    this.plural,
    required this.levelIndex,
    this.categoryIndex = 0,
    this.learningStatusIndex = 0,
    this.reviewCount = 0,
    this.correctCount = 0,
    this.lastReviewedAt,
    this.isFavorite = false,
  }) : super(
          id: id,
          german: german,
          english: english,
          pronunciation: pronunciation,
          exampleGerman: exampleGerman,
          exampleEnglish: exampleEnglish,
          partOfSpeech: PartOfSpeech.values[partOfSpeechIndex],
          gender: genderIndex != null ? GermanGender.values[genderIndex] : null,
          plural: plural,
          level: VocabularyLevel.values[levelIndex],
          category: VocabularyCategory.values[categoryIndex],
          learningStatus: LearningStatus.values[learningStatusIndex],
          reviewCount: reviewCount,
          correctCount: correctCount,
          lastReviewedAt: lastReviewedAt,
          isFavorite: isFavorite,
        );

  /// Creates a [VocabularyModel] from a domain [Vocabulary] entity.
  factory VocabularyModel.fromEntity(Vocabulary vocab) {
    return VocabularyModel(
      id: vocab.id,
      german: vocab.german,
      english: vocab.english,
      pronunciation: vocab.pronunciation,
      exampleGerman: vocab.exampleGerman,
      exampleEnglish: vocab.exampleEnglish,
      partOfSpeechIndex: vocab.partOfSpeech.index,
      genderIndex: vocab.gender?.index,
      plural: vocab.plural,
      levelIndex: vocab.level.index,
      categoryIndex: vocab.category.index,
      learningStatusIndex: vocab.learningStatus.index,
      reviewCount: vocab.reviewCount,
      correctCount: vocab.correctCount,
      lastReviewedAt: vocab.lastReviewedAt,
      isFavorite: vocab.isFavorite,
    );
  }

  /// Creates a [VocabularyModel] from a JSON map.
  factory VocabularyModel.fromJson(Map<String, dynamic> json) {
    return VocabularyModel(
      id: json['id'] as String,
      german: json['german'] as String,
      english: json['english'] as String,
      pronunciation: json['pronunciation'] as String?,
      exampleGerman: json['exampleGerman'] as String?,
      exampleEnglish: json['exampleEnglish'] as String?,
      partOfSpeechIndex: json['partOfSpeechIndex'] as int? ?? 0,
      genderIndex: json['genderIndex'] as int?,
      plural: json['plural'] as String?,
      levelIndex: json['levelIndex'] as int? ?? 0,
      categoryIndex: json['categoryIndex'] as int? ?? 0,
      learningStatusIndex: json['learningStatusIndex'] as int? ?? 0,
      reviewCount: json['reviewCount'] as int? ?? 0,
      correctCount: json['correctCount'] as int? ?? 0,
      lastReviewedAt: json['lastReviewedAt'] != null
          ? DateTime.parse(json['lastReviewedAt'] as String)
          : null,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  /// Converts this model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'german': german,
      'english': english,
      'pronunciation': pronunciation,
      'exampleGerman': exampleGerman,
      'exampleEnglish': exampleEnglish,
      'partOfSpeechIndex': partOfSpeechIndex,
      'genderIndex': genderIndex,
      'plural': plural,
      'levelIndex': levelIndex,
      'categoryIndex': categoryIndex,
      'learningStatusIndex': learningStatusIndex,
      'reviewCount': reviewCount,
      'correctCount': correctCount,
      'lastReviewedAt': lastReviewedAt?.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  /// Converts this model to a domain [Vocabulary] entity.
  Vocabulary toEntity() {
    return Vocabulary(
      id: id,
      german: german,
      english: english,
      pronunciation: pronunciation,
      exampleGerman: exampleGerman,
      exampleEnglish: exampleEnglish,
      partOfSpeech: PartOfSpeech.values[partOfSpeechIndex],
      gender: genderIndex != null ? GermanGender.values[genderIndex!] : null,
      plural: plural,
      level: VocabularyLevel.values[levelIndex],
      category: VocabularyCategory.values[categoryIndex],
      learningStatus: LearningStatus.values[learningStatusIndex],
      reviewCount: reviewCount,
      correctCount: correctCount,
      lastReviewedAt: lastReviewedAt,
      isFavorite: isFavorite,
    );
  }

  /// Creates a copy with updated fields.
  @override
  VocabularyModel copyWith({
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
    return VocabularyModel(
      id: id ?? this.id,
      german: german ?? this.german,
      english: english ?? this.english,
      pronunciation: pronunciation ?? this.pronunciation,
      exampleGerman: exampleGerman ?? this.exampleGerman,
      exampleEnglish: exampleEnglish ?? this.exampleEnglish,
      partOfSpeechIndex: partOfSpeech?.index ?? partOfSpeechIndex,
      genderIndex: gender?.index ?? genderIndex,
      plural: plural ?? this.plural,
      levelIndex: level?.index ?? levelIndex,
      categoryIndex: category?.index ?? categoryIndex,
      learningStatusIndex: learningStatus?.index ?? learningStatusIndex,
      reviewCount: reviewCount ?? this.reviewCount,
      correctCount: correctCount ?? this.correctCount,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
