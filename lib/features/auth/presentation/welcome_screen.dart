import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/entrance.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeScreen extends StatelessWidget {
  const new({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final buttonTextStyle = Theme.of(context).textTheme.labelLarge
        ?.merge(AppTypography.button)
        .copyWith(fontSize: 16, letterSpacing: 1.1);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFDEEF1),
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _WelcomeArtwork(),
            SafeArea(
              minimum: const EdgeInsets.only(bottom: 48),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Entrance(
                          end: .75,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 310),
                            child: Text(
                              l.welcomeTitle,
                              textAlign: TextAlign.center,
                              style: AppTypography.display.copyWith(
                                fontSize: 34,
                                height: 1.3,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        Entrance(
                          begin: .18,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.navBlue,
                              foregroundColor: AppColors.surface,
                              minimumSize: const Size.fromHeight(54),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.sm,
                              ),
                              textStyle: buttonTextStyle,
                            ),
                            onPressed: () => context.go(AppRoutes.home),
                            child: Text(
                              l.letsExplore.toUpperCase(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeArtwork extends StatelessWidget {
  const new();

  static const double _imageWidth = 810;
  static const double _imageHeight = 1801;
  // The title printed in the asset starts below the artwork.
  static const double _artworkFraction = 1360 / _imageHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Align(
      alignment: Alignment.topCenter,
      child: FractionallySizedBox(
        widthFactor: 1,
        heightFactor: _artworkFraction,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.transparent],
            stops: [.86, 1],
          ).createShader(bounds),
          child: FittedBox(
            alignment: Alignment.topCenter,
            fit: constraints.maxWidth < constraints.maxHeight
                ? BoxFit.cover
                : BoxFit.fitHeight,
            clipBehavior: Clip.hardEdge,
            child: ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: _artworkFraction,
                child: Image.asset(
                  'assets/images/image copy.png',
                  width: _imageWidth,
                  height: _imageHeight,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
