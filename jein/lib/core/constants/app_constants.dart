/// Jein - German Vocabulary App
///
/// This file contains all application-wide constants.
/// Centralized constants help maintain consistency and ease of updates.
///
/// Author: Jein Team
/// Version: 1.0.0

/// Application-wide string constants.
class AppStrings {
  AppStrings._();

  // App Info
  static const String appName = 'Jein';
  static const String appTagline = 'Master German Vocabulary';
  static const String appVersion = '1.0.0';

  // Onboarding
  static const String onboardingTitle1 = 'Learn German Words';
  static const String onboardingDesc1 =
      'Expand your German vocabulary with our curated word collections';
  static const String onboardingTitle2 = 'Flashcard Learning';
  static const String onboardingDesc2 =
      'Study with interactive flashcards that make learning fun and effective';
  static const String onboardingTitle3 = 'Track Progress';
  static const String onboardingDesc3 =
      'Monitor your learning journey and celebrate your achievements';
  static const String getStarted = 'Get Started';
  static const String skip = 'Skip';
  static const String next = 'Next';

  // Auth
  static const String login = 'Login';
  static const String logout = 'Logout';
  static const String createAccount = 'Create Account';
  static const String username = 'Username';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String orContinueWith = 'Or continue with';
  static const String alreadyHaveAccount = 'Already have an account?';
  static const String dontHaveAccount = "Don't have an account?";
  static const String signUp = 'Sign Up';

  // Home
  static const String home = 'Home';
  static const String welcomeBack = 'Welcome back';
  static const String continuelearning = 'Continue Learning';
  static const String dailyGoal = 'Daily Goal';
  static const String wordsLearned = 'Words Learned';
  static const String streakDays = 'Streak Days';

  // Profile
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String settings = 'Settings';
  static const String statistics = 'Statistics';
  static const String achievements = 'Achievements';
  static const String notifications = 'Notifications';
  static const String darkMode = 'Dark Mode';
  static const String language = 'Language';
  static const String about = 'About';
  static const String privacyPolicy = 'Privacy Policy';
  static const String termsOfService = 'Terms of Service';

  // Vocabulary
  static const String vocabulary = 'Vocabulary';
  static const String selectLevel = 'Select Level';
  static const String beginner = 'Beginner';
  static const String intermediate = 'Intermediate';
  static const String advanced = 'Advanced';
  static const String expert = 'Expert';
  static const String allLevels = 'All Levels';

  // Flashcards
  static const String flashcards = 'Flashcards';
  static const String flipCard = 'Tap to flip';
  static const String iKnowThis = 'I know this';
  static const String stillLearning = 'Still learning';
  static const String showAnswer = 'Show Answer';
  static const String german = 'German';
  static const String english = 'English';
  static const String example = 'Example';
  static const String pronunciation = 'Pronunciation';

  // Common
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String ok = 'OK';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String noData = 'No data available';
}

/// Application-wide numeric constants.
class AppNumbers {
  AppNumbers._();

  // Animation Durations (in milliseconds)
  static const int splashDuration = 2000;
  static const int animationDuration = 300;
  static const int longAnimationDuration = 500;

  // Pagination
  static const int defaultPageSize = 20;

  // Validation
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int minPasswordLength = 6;

  // Vocabulary Levels
  static const int beginnerMaxWords = 500;
  static const int intermediateMaxWords = 1500;
  static const int advancedMaxWords = 3000;
}

/// Local storage keys for SharedPreferences and Hive.
class StorageKeys {
  StorageKeys._();

  // SharedPreferences Keys
  static const String isFirstLaunch = 'is_first_launch';
  static const String isLoggedIn = 'is_logged_in';
  static const String currentUserId = 'current_user_id';
  static const String isDarkMode = 'is_dark_mode';
  static const String selectedLanguage = 'selected_language';
  static const String onboardingCompleted = 'onboarding_completed';

  // Hive Box Names
  static const String userBox = 'user_box';
  static const String vocabularyBox = 'vocabulary_box';
  static const String progressBox = 'progress_box';
  static const String settingsBox = 'settings_box';
}

/// Route names for navigation.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String vocabularySelection = '/vocabulary/selection';
  static const String vocabulary = '/vocabulary';
  static const String flashcards = '/flashcards';
  static const String settings = '/settings';
}
