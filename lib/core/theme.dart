import 'package:flutter/material.dart';

const collegeName = 'TRR College of Technology';

class AppColors {
  static const background = Color(0xFFF5F7FB);
  static const primary = Color(0xFF173F73);
  static const accent = Color(0xFF3B82F6);
  static const text = Color(0xFF172033);
  static const textMuted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const urgent = Color(0xFFDC2626);

  static Color categoryColor(String category) {
    switch (category) {
      case 'Exams':
        return const Color(0xFFF97316); // orange
      case 'Events':
        return const Color(0xFF8B5CF6); // purple
      case 'Placements':
        return const Color(0xFF16A34A); // green
      case 'Holidays':
        return const Color(0xFF0D9488); // teal
      default:
        return accent; // General
    }
  }

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Exams':
        return Icons.edit_note;
      case 'Events':
        return Icons.event_outlined;
      case 'Placements':
        return Icons.work_outline;
      case 'Holidays':
        return Icons.beach_access_outlined;
      default:
        return Icons.campaign_outlined;
    }
  }
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary)
            .copyWith(primary: AppColors.primary, surface: Colors.white),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.text,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
}