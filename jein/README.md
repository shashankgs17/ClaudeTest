# Jein - German Vocabulary App

<p align="center">
  <img src="assets/images/logo.png" alt="Jein Logo" width="120"/>
</p>

<p align="center">
  <b>Master German Vocabulary</b><br>
  A Flutter app for learning German vocabulary with flashcards and progress tracking.
</p>

---

## Features

- **Flashcard Learning**: Interactive flashcards with tap-to-flip functionality
- **Level-based Learning**: Progress through Beginner (A1) to Expert (C1-C2) levels
- **Progress Tracking**: Track words learned, accuracy, and daily streaks
- **Offline Storage**: All data stored locally - no server required
- **User Profiles**: Create accounts and track individual progress
- **Favorites**: Mark words as favorites for quick review
- **Search**: Find words by German or English text

## Screenshots

| Splash | Onboarding | Login |
|--------|------------|-------|
| ![Splash](docs/screenshots/splash.png) | ![Onboarding](docs/screenshots/onboarding.png) | ![Login](docs/screenshots/login.png) |

| Home | Flashcards | Profile |
|------|------------|---------|
| ![Home](docs/screenshots/home.png) | ![Flashcards](docs/screenshots/flashcards.png) | ![Profile](docs/screenshots/profile.png) |

## Architecture

This project follows **Clean Architecture** principles with **MVVM** pattern for the presentation layer.

```
lib/
├── core/                    # Core utilities and constants
│   ├── constants/           # App-wide constants
│   ├── di/                  # Dependency injection
│   ├── error/               # Failures and exceptions
│   ├── theme/               # App theming
│   └── usecases/            # Base use case class
│
├── data/                    # Data layer
│   ├── datasources/         # Local data sources (Hive)
│   ├── models/              # Data models with serialization
│   └── repositories/        # Repository implementations
│
├── domain/                  # Domain layer (business logic)
│   ├── entities/            # Business entities
│   ├── repositories/        # Repository interfaces
│   └── usecases/            # Use cases
│
├── presentation/            # Presentation layer
│   ├── screens/             # UI screens
│   ├── viewmodels/          # ViewModels (state management)
│   └── widgets/             # Reusable widgets
│
└── main.dart                # App entry point
```

### Layer Responsibilities

| Layer | Responsibility |
|-------|---------------|
| **Domain** | Business logic, entities, repository interfaces, use cases |
| **Data** | Data sources, models, repository implementations |
| **Presentation** | UI, ViewModels, state management |

## Tech Stack

- **Flutter** - Cross-platform UI framework
- **Provider** - State management
- **Hive** - Local NoSQL database
- **SharedPreferences** - Key-value storage
- **GetIt** - Dependency injection
- **Dartz** - Functional programming (Either type)
- **Equatable** - Value equality
- **Mocktail** - Testing mocks

## Getting Started

### Prerequisites

- Flutter SDK >= 3.2.0
- Dart SDK >= 3.2.0

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/jein.git
cd jein
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate Hive adapters (if needed):
```bash
flutter pub run build_runner build
```

4. Run the app:
```bash
flutter run
```

### Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/domain/entities/user_test.dart
```

## Project Structure

### Domain Layer

#### Entities
- `User` - Represents a learner with progress stats
- `Vocabulary` - Represents a German word with translations

#### Use Cases
- `LoginUseCase` - Authenticates users
- `RegisterUseCase` - Creates new accounts
- `LogoutUseCase` - Ends user session
- `GetVocabularyByLevelUseCase` - Fetches words by level
- `GetVocabularyForReviewUseCase` - Gets words for flashcard session
- `UpdateLearningProgressUseCase` - Updates word progress

### Data Layer

#### Models
- `UserModel` - User entity with Hive serialization
- `VocabularyModel` - Vocabulary entity with Hive serialization

#### Data Sources
- `UserLocalDataSource` - User CRUD with Hive/SharedPreferences
- `VocabularyLocalDataSource` - Vocabulary operations with Hive

### Presentation Layer

#### Screens
- `SplashScreen` - App initialization
- `OnboardingScreen` - First-time user intro
- `LoginScreen` - User authentication
- `RegisterScreen` - New account creation
- `HomeScreen` - Main dashboard
- `ProfileScreen` - User profile and settings
- `VocabularySelectionScreen` - Level selection
- `VocabularyScreen` - Word list view
- `FlashcardScreen` - Interactive flashcard practice

#### ViewModels
- `AuthViewModel` - Authentication state
- `VocabularyViewModel` - Vocabulary and flashcard state

## Vocabulary Levels

| Level | CEFR | Word Range | Description |
|-------|------|------------|-------------|
| Beginner | A1 | 0-500 | Basic everyday vocabulary |
| Intermediate | A2-B1 | 500-1,500 | Common vocabulary for daily life |
| Advanced | B2 | 1,500-3,000 | Complex vocabulary for discussions |
| Expert | C1-C2 | 3,000+ | Advanced vocabulary for fluency |

## TODOs

### Features to Implement
- [ ] Spaced repetition algorithm for flashcards
- [ ] Audio pronunciation
- [ ] Swipe gestures for flashcard actions
- [ ] Dark mode toggle in settings
- [ ] Export/import progress data
- [ ] Achievements system
- [ ] Daily reminders/notifications
- [ ] Additional vocabulary categories

### Improvements
- [ ] Add more vocabulary data (currently 25 sample words)
- [ ] Implement password recovery
- [ ] Add biometric authentication
- [ ] Optimize flashcard animations
- [ ] Add widget tests for UI components

### Known Issues
- [ ] Need to regenerate Hive adapters after model changes

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- German vocabulary data sourced from common word lists
- UI design inspired by modern language learning apps
- Built with Flutter and Clean Architecture patterns

---

<p align="center">
  Made with ❤️ for German language learners
</p>
