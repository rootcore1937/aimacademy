import 'package:flutter/material.dart';

/// AIM Academy brand color palette and gradients.
///
/// Every screen in the app must use these constants.
/// Do NOT hardcode colors inside widgets.
class AppColors {
  AppColors._();

  // ── Brand palette ────────────────────────────────────────────────
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryPurple = Color(0xFF6366F1); // Softer indigo
  static const Color deepPurple = Color(0xFF4F46E5); // Rich indigo
  static const Color accentPink = Color(0xFFEC4899); // Elegant rose

  // ── Gradients ────────────────────────────────────────────────────
  /// Official AIM Academy full-screen background gradient.
  /// Light pastel aurora — soft periwinkle → lavender → white.
  /// Slightly deeper than pure white so white glass cards and text pop
  /// with good contrast while keeping the airy light aesthetic.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE6EAF8), Color(0xFFF1F0FC), Color(0xFFFBFBFE)],
    stops: [0.0, 0.45, 1.0],
  );

  /// Gradient used on primary action buttons and icon tiles.
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4338CA), Color(0xFF7E22CE)],
  );

  // ── Surfaces & text ──────────────────────────────────────────────
  static const Color cardBackground = Colors.white;
  static const Color borderColor = Colors.white;
  static const Color textPrimary = Color(0xFF0F172A); // slate-900 (strongest)
  static const Color textSecondary = Color(0xFF334155); // slate-700
  static const Color textMuted = Color(0xFF475569); // slate-600

  /// Text/icons drawn on top of colored gradient fills (buttons, badges, avatars).
  static const Color onGradient = Colors.white;

  /// Subtle divider for light surfaces.
  static const Color dividerColor = Color(0xFFE2E8F0);

  // ── Semantic helpers ─────────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFEF5350);
}
