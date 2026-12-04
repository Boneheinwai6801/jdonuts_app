import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      error: AppColors.error,
      surface: AppColors.surface,
    ),
    scaffoldBackgroundColor: AppColors.surface,
  );

  static final PageTransitionsTheme reducedMotionTransitions =
      PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const _NoMotionPageTransitions(),
        },
      );
}

class _NoMotionPageTransitions extends PageTransitionsBuilder {
  const new();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
