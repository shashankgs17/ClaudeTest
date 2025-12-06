/// Jein - German Vocabulary App
///
/// ViewModel for vocabulary-related screens.
/// Manages vocabulary list, flashcard, and learning state.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/foundation.dart';

import '../../domain/entities/user.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../../domain/usecases/vocabulary/get_vocabulary_by_level_usecase.dart';
import '../../domain/usecases/vocabulary/get_vocabulary_for_review_usecase.dart';
import '../../domain/usecases/vocabulary/update_learning_progress_usecase.dart';

/// State representing different vocabulary loading states.
enum VocabularyState {
  /// Initial state
  initial,

  /// Loading vocabulary
  loading,

  /// Vocabulary loaded successfully
  loaded,

  /// No vocabulary available
  empty,

  /// Error occurred
  error,
}

/// ViewModel for managing vocabulary and flashcard state.
///
/// This ViewModel follows the MVVM pattern and handles:
/// - Loading vocabulary by level
/// - Flashcard session management
/// - Progress tracking
///
/// Usage:
/// ```dart
/// final vocabViewModel = context.read<VocabularyViewModel>();
/// await vocabViewModel.loadVocabularyByLevel(VocabularyLevel.beginner);
///
/// // For flashcards
/// await vocabViewModel.startFlashcardSession();
/// vocabViewModel.markCurrentCardAsKnown();
/// ```
class VocabularyViewModel extends ChangeNotifier {
  final GetVocabularyByLevelUseCase _getVocabularyByLevelUseCase;
  final GetVocabularyForReviewUseCase _getVocabularyForReviewUseCase;
  final UpdateLearningProgressUseCase _updateLearningProgressUseCase;
  final VocabularyRepository _repository;

  /// Current loading state
  VocabularyState _state = VocabularyState.initial;
  VocabularyState get state => _state;

  /// All vocabulary for current level
  List<Vocabulary> _vocabularyList = [];
  List<Vocabulary> get vocabularyList => _vocabularyList;

  /// Vocabulary for current flashcard session
  List<Vocabulary> _flashcardList = [];
  List<Vocabulary> get flashcardList => _flashcardList;

  /// Current flashcard index
  int _currentCardIndex = 0;
  int get currentCardIndex => _currentCardIndex;

  /// Currently selected vocabulary level
  VocabularyLevel _selectedLevel = VocabularyLevel.beginner;
  VocabularyLevel get selectedLevel => _selectedLevel;

  /// Whether current flashcard is flipped (showing answer)
  bool _isCardFlipped = false;
  bool get isCardFlipped => _isCardFlipped;

  /// Statistics for current session
  int _knownCount = 0;
  int get knownCount => _knownCount;

  int _learningCount = 0;
  int get learningCount => _learningCount;

  /// Vocabulary statistics
  VocabularyStats? _stats;
  VocabularyStats? get stats => _stats;

  /// Error message if any
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Search query
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// Filtered vocabulary based on search
  List<Vocabulary> get filteredVocabulary {
    if (_searchQuery.isEmpty) return _vocabularyList;
    return _vocabularyList.where((vocab) {
      return vocab.german.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          vocab.english.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  VocabularyViewModel({
    required GetVocabularyByLevelUseCase getVocabularyByLevelUseCase,
    required GetVocabularyForReviewUseCase getVocabularyForReviewUseCase,
    required UpdateLearningProgressUseCase updateLearningProgressUseCase,
    required VocabularyRepository repository,
  })  : _getVocabularyByLevelUseCase = getVocabularyByLevelUseCase,
        _getVocabularyForReviewUseCase = getVocabularyForReviewUseCase,
        _updateLearningProgressUseCase = updateLearningProgressUseCase,
        _repository = repository;

  /// Gets the current flashcard.
  Vocabulary? get currentCard {
    if (_flashcardList.isEmpty || _currentCardIndex >= _flashcardList.length) {
      return null;
    }
    return _flashcardList[_currentCardIndex];
  }

  /// Whether there are more cards in the session.
  bool get hasMoreCards => _currentCardIndex < _flashcardList.length - 1;

  /// Whether the flashcard session is complete.
  bool get isSessionComplete => _currentCardIndex >= _flashcardList.length;

  /// Progress percentage through current session.
  double get sessionProgress {
    if (_flashcardList.isEmpty) return 0;
    return (_currentCardIndex / _flashcardList.length) * 100;
  }

  /// Sets the selected vocabulary level.
  void setSelectedLevel(VocabularyLevel level) {
    _selectedLevel = level;
    notifyListeners();
  }

  /// Sets search query for filtering.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Loads vocabulary for the selected level.
  Future<void> loadVocabularyByLevel(VocabularyLevel level) async {
    _state = VocabularyState.loading;
    _selectedLevel = level;
    _errorMessage = null;
    notifyListeners();

    final result = await _getVocabularyByLevelUseCase(LevelParams(level: level));

    result.fold(
      (failure) {
        _state = VocabularyState.error;
        _errorMessage = failure.message ?? 'Failed to load vocabulary';
        _vocabularyList = [];
      },
      (vocabulary) {
        _vocabularyList = vocabulary;
        _state =
            vocabulary.isEmpty ? VocabularyState.empty : VocabularyState.loaded;
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Loads all vocabulary.
  Future<void> loadAllVocabulary() async {
    _state = VocabularyState.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getAllVocabulary();

    result.fold(
      (failure) {
        _state = VocabularyState.error;
        _errorMessage = failure.message ?? 'Failed to load vocabulary';
        _vocabularyList = [];
      },
      (vocabulary) {
        _vocabularyList = vocabulary;
        _state =
            vocabulary.isEmpty ? VocabularyState.empty : VocabularyState.loaded;
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Starts a flashcard review session.
  ///
  /// Parameters:
  /// - [level]: Optional level filter
  /// - [limit]: Maximum number of cards (default 20)
  Future<void> startFlashcardSession({
    VocabularyLevel? level,
    int limit = 20,
  }) async {
    _state = VocabularyState.loading;
    _errorMessage = null;
    _currentCardIndex = 0;
    _knownCount = 0;
    _learningCount = 0;
    _isCardFlipped = false;
    notifyListeners();

    final result = await _getVocabularyForReviewUseCase(
      ReviewParams(level: level ?? _selectedLevel, limit: limit),
    );

    result.fold(
      (failure) {
        _state = VocabularyState.error;
        _errorMessage = failure.message ?? 'Failed to load flashcards';
        _flashcardList = [];
      },
      (vocabulary) {
        _flashcardList = vocabulary;
        _state =
            vocabulary.isEmpty ? VocabularyState.empty : VocabularyState.loaded;
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Flips the current flashcard.
  void flipCard() {
    _isCardFlipped = !_isCardFlipped;
    notifyListeners();
  }

  /// Marks the current card as known and moves to next.
  Future<void> markCurrentCardAsKnown() async {
    if (currentCard == null) return;

    // Update progress in storage
    await _updateLearningProgressUseCase(ProgressParams(
      vocabularyId: currentCard!.id,
      isCorrect: true,
    ));

    _knownCount++;
    _moveToNextCard();
  }

  /// Marks the current card as still learning and moves to next.
  Future<void> markCurrentCardAsLearning() async {
    if (currentCard == null) return;

    // Update progress in storage
    await _updateLearningProgressUseCase(ProgressParams(
      vocabularyId: currentCard!.id,
      isCorrect: false,
    ));

    _learningCount++;
    _moveToNextCard();
  }

  /// Moves to the next flashcard.
  void _moveToNextCard() {
    _currentCardIndex++;
    _isCardFlipped = false;
    notifyListeners();
  }

  /// Toggles favorite status for a vocabulary word.
  Future<void> toggleFavorite(String vocabularyId) async {
    final result = await _repository.toggleFavorite(vocabularyId);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (updatedVocab) {
        // Update in local list
        final index = _vocabularyList.indexWhere((v) => v.id == vocabularyId);
        if (index != -1) {
          _vocabularyList[index] = updatedVocab;
        }
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Loads vocabulary statistics.
  Future<void> loadStats() async {
    final result = await _repository.getVocabularyStats();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _stats = null;
      },
      (stats) {
        _stats = stats;
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Seeds initial vocabulary data.
  Future<void> seedVocabulary() async {
    final result = await _repository.seedVocabulary();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (_) {
        _errorMessage = null;
      },
    );

    notifyListeners();
  }

  /// Resets the flashcard session.
  void resetSession() {
    _currentCardIndex = 0;
    _knownCount = 0;
    _learningCount = 0;
    _isCardFlipped = false;
    _flashcardList = [];
    _state = VocabularyState.initial;
    notifyListeners();
  }

  /// Clears any error messages.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
