import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/app_controls.dart';
import 'package:jdonuts_app/core/widgets/entrance.dart';
import 'package:jdonuts_app/features/auth/presentation/registration_state.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void showPlaceholderSheet(BuildContext context, String title) {
  showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      final l = AppLocalizations.of(context);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.title),
              const SizedBox(height: AppSpacing.md),
              Text(l.comingSoon),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.close),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class OnboardingScreen extends ConsumerWidget {
  const new({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.registrationBackground,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      constraints.maxHeight - AppSpacing.screenPadding * 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const BrandArtwork(),
                    const SizedBox(height: AppSpacing.lg),
                    Entrance(
                      begin: .18,
                      end: .75,
                      child: Text(
                        l.onboardingTitle,
                        style: AppTypography.display,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Entrance(
                      begin: .32,
                      end: .85,
                      child: PrimaryButton(
                        label: l.letsGetStarted,
                        onPressed: () {
                          ref.read(registrationProvider).login = false;
                          unawaited(context.push(AppRoutes.phone));
                        },
                      ),
                    ),
                    Entrance(
                      begin: .4,
                      end: .9,
                      child: TextButton(
                        onPressed: () {
                          ref.read(registrationProvider).login = true;
                          unawaited(context.push(AppRoutes.phone));
                        },
                        child: Text('${l.alreadyHaveAccount} ${l.logIn}'),
                      ),
                    ),
                    Entrance(
                      begin: .48,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (final provider in [
                            l.google,
                            l.apple,
                            l.facebook,
                          ])
                            TextButton(
                              onPressed: () =>
                                  showPlaceholderSheet(context, provider),
                              child: Text(provider),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      l.termsNotice,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption,
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () =>
                              showPlaceholderSheet(context, l.termsOfUse),
                          child: Text(l.termsOfUse),
                        ),
                        TextButton(
                          onPressed: () =>
                              showPlaceholderSheet(context, l.privacyPolicy),
                          child: Text(l.privacyPolicy),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
