/// Jein - German Vocabulary App
///
/// This file contains all color definitions used throughout the app.
/// Uses a palette inspired by German flag colors with modern accents.
///
/// Author: Jein Team
/// Version: 1.0.0

import 'package:flutter/material.dart';

/// Application color palette.
///
/// Contains all colors used in the app, organized by category:
/// - Primary colors (German flag inspired)
/// - Background colors
/// - Surface colors
/// - Text colors
/// - Semantic colors (success, error, warning)
class AppColors {
  AppColors._();

  // ============== Primary Colors ==============
  // Inspired by German flag: Black, Red, Gold

  /// Primary color - Deep charcoal black (German flag)
  static const Color primary = Color(0xFF1A1A2E);

  /// Secondary color - Vibrant red (German flag)
  static const Color secondary = Color(0xFFDD2C00);

  /// Accent color - Golden yellow (German flag)
  static const Color accent = Color(0xFFFFD600);

  /// Primary color for dark mode
  static const Color primaryDark = Color(0xFF4A9DFF);

  /// Secondary color for dark mode
  static const Color secondaryDark = Color(0xFFFF6E40);

  // ============== Background Colors ==============

  /// Light mode background
  static const Color backgroundLight = Color(0xFFF5F5F7);

  /// Dark mode background
  static const Color backgroundDark = Color(0xFF121212);

  // ============== Surface Colors ==============

  /// Light mode surface (cards, dialogs)
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Dark mode surface
  static const Color surfaceDark = Color(0xFF1E1E1E);

  // ============== Text Colors ==============

  /// Primary text color for light mode
  static const Color textPrimary = Color(0xFF1A1A2E);

  /// Secondary text color for light mode
  static const Color textSecondary = Color(0xFF757575);

  /// Primary text color for dark mode
  static const Color textPrimaryDark = Color(0xFFE0E0E0);

  /// Secondary text color for dark mode
  static const Color textSecondaryDark = Color(0xFF9E9E9E);

  // ============== Border Colors ==============

  /// Border color for light mode
  static const Color border = Color(0xFFE0E0E0);

  /// Border color for dark mode
  static const Color borderDark = Color(0xFF424242);

  // ============== Semantic Colors ==============

  /// Success color (green)
  static const Color success = Color(0xFF4CAF50);

  /// Error color (red)
  static const Color error = Color(0xFFE53935);

  /// Warning color (orange)
  static const Color warning = Color(0xFFFF9800);

  /// Info color (blue)
  static const Color info = Color(0xFF2196F3);

  // ============== Vocabulary Level Colors ==============

  /// Beginner level color (green)
  static const Color levelBeginner = Color(0xFF66BB6A);

  /// Intermediate level color (blue)
  static const Color levelIntermediate = Color(0xFF42A5F5);

  /// Advanced level color (orange)
  static const Color levelAdvanced = Color(0xFFFF9800);

  /// Expert level color (red)
  static const Color levelExpert = Color(0xFFEF5350);

  // ============== Gradient Colors ==============

  /// Primary gradient for buttons and cards
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF2D2D44)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Accent gradient for highlights
  static const LinearGradient accentGradient = LinearGradient(
    colors: [secondary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Success gradient
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============== Flashcard Colors ==============

  /// Flashcard front background
  static const Color flashcardFront = Color(0xFF1A1A2E);

  /// Flashcard back background
  static const Color flashcardBack = Color(0xFFDD2C00);

  /// Flashcard text color
  static const Color flashcardText = Colors.white;
}
