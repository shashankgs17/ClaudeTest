/// Jein - German Vocabulary App
///
/// Dependency Injection container using GetIt.
/// Sets up all dependencies for the application.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/user_local_datasource.dart';
import '../../data/datasources/vocabulary_local_datasource.dart';
import '../../data/models/user_model.dart';
import '../../data/models/vocabulary_model.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../data/repositories/vocabulary_repository_impl.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/register_usecase.dart';
import '../../domain/usecases/vocabulary/get_vocabulary_by_level_usecase.dart';
import '../../domain/usecases/vocabulary/get_vocabulary_for_review_usecase.dart';
import '../../domain/usecases/vocabulary/update_learning_progress_usecase.dart';
import '../../presentation/viewmodels/auth_viewmodel.dart';
import '../../presentation/viewmodels/vocabulary_viewmodel.dart';
import '../constants/app_constants.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Initializes all dependencies.
///
/// This function should be called before runApp() in main.dart.
/// It registers all services, repositories, use cases, and viewmodels.
///
/// Usage:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await init();
///   runApp(const MyApp());
/// }
/// ```
Future<void> init() async {
  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(VocabularyModelAdapter());

  // Open Hive boxes
  final userBox = await Hive.openBox<UserModel>(StorageKeys.userBox);
  final vocabularyBox =
      await Hive.openBox<VocabularyModel>(StorageKeys.vocabularyBox);

  // SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Register external dependencies
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<Box<UserModel>>(() => userBox);
  sl.registerLazySingleton<Box<VocabularyModel>>(() => vocabularyBox);

  // Register data sources
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSourceImpl(
      userBox: sl(),
      sharedPreferences: sl(),
    ),
  );

  sl.registerLazySingleton<VocabularyLocalDataSource>(
    () => VocabularyLocalDataSourceImpl(
      vocabularyBox: sl(),
      sharedPreferences: sl(),
    ),
  );

  // Register repositories
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(localDataSource: sl()),
  );

  sl.registerLazySingleton<VocabularyRepository>(
    () => VocabularyRepositoryImpl(localDataSource: sl()),
  );

  // Register use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetVocabularyByLevelUseCase(sl()));
  sl.registerLazySingleton(() => GetVocabularyForReviewUseCase(sl()));
  sl.registerLazySingleton(() => UpdateLearningProgressUseCase(sl()));

  // Register ViewModels (factory for new instances each time)
  sl.registerFactory(
    () => AuthViewModel(
      loginUseCase: sl(),
      registerUseCase: sl(),
      logoutUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => VocabularyViewModel(
      getVocabularyByLevelUseCase: sl(),
      getVocabularyForReviewUseCase: sl(),
      updateLearningProgressUseCase: sl(),
      repository: sl(),
    ),
  );
}

/// Resets all dependencies.
///
/// Useful for testing to ensure a clean state.
Future<void> resetDependencies() async {
  await sl.reset();
}
