import 'package:flutter/material.dart';

/// App color palette designed for high contrast, modern aesthetics,
/// and clear status hierarchy in delivery tracking flows.
class AppColors {
  // Brand Primary & Accents
  static const Color primary = Color(0xFFFF5400); // Vibrant energetic orange
  static const Color primaryDark = Color(0xFFD64400);
  static const Color primaryLight = Color(0xFFFFEDE6);
  static const Color accent = Color(
    0xFF2E6BFF,
  ); // Electric Blue for secondary actions

  // Neutrals / Surfaces
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFF3F4F6);

  // Dark Theme Palette
  static const Color backgroundDark = Color(0xFF0F1115);
  static const Color surfaceDark = Color(0xFF191D24);
  static const Color surfaceElevatedDark = Color(0xFF222731);
  static const Color borderDark = Color(0xFF2C3240);

  // Content / Typography
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textInverse = Color(0xFFFFFFFF);

  // Status Colors
  static const Color statusPending = Color(0xFFF59E0B); // Amber
  static const Color statusActive = Color(0xFFFF5400); // Brand Orange
  static const Color statusSuccess = Color(0xFF10B981); // Emerald Green
  static const Color statusInfo = Color(0xFF3B82F6); // Blue
  static const Color statusError = Color(0xFFEF4444); // Crimson
}
