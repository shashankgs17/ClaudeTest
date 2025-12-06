/// Jein - German Vocabulary App
///
/// Main entry point of the application.
/// Initializes dependencies and runs the app.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'domain/repositories/user_repository.dart';
import 'domain/repositories/vocabulary_repository.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'presentation/viewmodels/vocabulary_viewmodel.dart';

/// Main entry point of the Jein app.
///
/// Initializes:
/// - Flutter bindings
/// - Dependency injection
/// - System UI configuration
/// - MultiProvider for state management
void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection
  await di.init();

  // Configure system UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const JeinApp());
}

/// Root widget of the Jein application.
///
/// Sets up:
/// - MultiProvider for dependency injection via Provider
/// - Material app with theme configuration
/// - Initial route to SplashScreen
class JeinApp extends StatelessWidget {
  const JeinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repositories
        Provider<UserRepository>(
          create: (_) => di.sl<UserRepository>(),
        ),
        Provider<VocabularyRepository>(
          create: (_) => di.sl<VocabularyRepository>(),
        ),

        // ViewModels
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => di.sl<AuthViewModel>(),
        ),
        ChangeNotifierProvider<VocabularyViewModel>(
          create: (_) => di.sl<VocabularyViewModel>(),
        ),
      ],
      child: MaterialApp(
        title: 'Jein',
        debugShowCheckedModeBanner: false,

        // Theme configuration
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light, // TODO: Make configurable from settings

        // Initial route
        home: const SplashScreen(),
      ),
    );
  }
}
