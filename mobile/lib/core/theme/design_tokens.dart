import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Design tokens diselaraskan dengan sistem desain test-mobile3 (Sky Blue + Slate + Soft Cards).
class DesignTokens {
  DesignTokens._();

  // Light Mode Tokens
  static const Color bgLight = AppColors.background;
  static const Color surfaceLight = AppColors.surface;
  static const Color textPrimaryLight = AppColors.slate900;
  static const Color textSecondaryLight = AppColors.slate500;
  static const Color primaryLight = AppColors.brand500;
  static const Color xpRewardLight = AppColors.amber500;
  static const Color successLight = AppColors.emerald500;
  static const Color errorLight = AppColors.rose500;
  static const Color borderLight = AppColors.slate200;

  // Dark Mode Tokens
  static const Color bgDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color primaryDark = AppColors.brand400;
  static const Color xpRewardDark = Color(0xFFFBBF24);
  static const Color successDark = Color(0xFF34D399);
  static const Color errorDark = Color(0xFFFB7185);
  static const Color borderDark = Color(0xFF334155);

  // Page Gradients (subtle sky-tinted background matching test-mobile3)
  static const LinearGradient lightPageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.background,
      AppColors.background,
    ],
  );

  static const LinearGradient darkPageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0F172A),
      Color(0xFF0B1120),
    ],
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.brand500,
      AppColors.brand600,
    ],
  );

  // SQL Block Colors (aligned with test-mobile3 QuestScreen palette)
  static const Color blockKeyword = AppColors.brand500;
  static const Color blockColumn = AppColors.purple500;
  static const Color blockTable = AppColors.amber500;
  static const Color blockOperator = AppColors.rose500;
  static const Color blockValue = AppColors.emerald500;
  static const Color blockClosing = AppColors.slate700;

  // Radii & Spacing
  static const double cardRadius = 20.0;
  static const double largeCardRadius = 24.0;
  static const double smallRadius = 12.0;
  static const double pillRadius = 999.0;
  static const double cardPadding = 16.0;
  static const double minTouchTarget = 44.0;
}
