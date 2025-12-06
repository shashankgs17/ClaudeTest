/// Jein - German Vocabulary App
///
/// Splash screen displayed on app launch.
/// Handles initialization and navigation to appropriate screen.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/repositories/user_repository.dart';
import '../../../domain/repositories/vocabulary_repository.dart';
import '../onboarding/onboarding_screen.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';

/// Splash screen widget.
///
/// This screen is displayed on app launch and handles:
/// - App initialization
/// - Checking authentication state
/// - Checking onboarding completion
/// - Navigating to appropriate screen
///
/// TODO: Add custom splash animation
/// TODO: Add preloading of essential data
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeApp();
  }

  /// Initializes splash screen animations.
  void _initializeAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _animationController.forward();
  }

  /// Initializes the app and navigates to appropriate screen.
  Future<void> _initializeApp() async {
    // Wait for minimum splash duration
    await Future.delayed(
      const Duration(milliseconds: AppNumbers.splashDuration),
    );

    if (!mounted) return;

    // Check if vocabulary is seeded
    final vocabRepo = context.read<VocabularyRepository>();
    final isSeededResult = await vocabRepo.isVocabularySeeded();

    await isSeededResult.fold(
      (failure) async {
        // Seed vocabulary on first launch
        await vocabRepo.seedVocabulary();
      },
      (isSeeded) async {
        if (!isSeeded) {
          await vocabRepo.seedVocabulary();
        }
      },
    );

    if (!mounted) return;

    // Check authentication and onboarding status
    final userRepo = context.read<UserRepository>();

    final isOnboardingCompleteResult = await userRepo.isOnboardingCompleted();
    final isLoggedInResult = await userRepo.isLoggedIn();

    if (!mounted) return;

    bool isOnboardingComplete = false;
    bool isLoggedIn = false;

    isOnboardingCompleteResult.fold(
      (failure) => isOnboardingComplete = false,
      (value) => isOnboardingComplete = value,
    );

    isLoggedInResult.fold(
      (failure) => isLoggedIn = false,
      (value) => isLoggedIn = value,
    );

    // Navigate to appropriate screen
    Widget targetScreen;

    if (!isOnboardingComplete) {
      targetScreen = const OnboardingScreen();
    } else if (!isLoggedIn) {
      targetScreen = const LoginScreen();
    } else {
      targetScreen = const HomeScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => targetScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              Color(0xFF2D2D44),
            ],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo/Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'J',
                      style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // App Name
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 8),

                // Tagline
                Text(
                  AppStrings.appTagline,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 48),

                // Loading indicator
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
