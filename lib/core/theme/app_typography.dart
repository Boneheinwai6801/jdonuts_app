import 'package:flutter/painting.dart';

import 'package:jdonuts_app/core/theme/app_colors.dart';

/// Swap [fontFamily] for the closest match to the design font and
/// bundle it under assets/fonts (note the choice in the README).
abstract final class AppTypography {
  static const String? fontFamily = null;

  static const TextStyle display = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );
  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: AppColors.textPrimary,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 11,
    color: AppColors.textSecondary,
  );
  static const TextStyle homeName = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );
  static const TextStyle shopHeading = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.surface,
  );
  static const TextStyle shopAction = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: AppColors.primary,
  );
  static const TextStyle shopLink = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.accent,
  );
  static const TextStyle bannerTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.surface,
  );
  static const TextStyle productName = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle navigation = TextStyle(
    fontSize: 12,
    color: AppColors.surface,
  );
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.8,
    color: AppColors.surface,
  );
}
