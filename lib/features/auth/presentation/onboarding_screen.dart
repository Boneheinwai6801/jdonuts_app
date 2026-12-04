import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/entrance.dart';
import 'package:jdonuts_app/features/auth/presentation/registration_state.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void showPlaceholderSheet(BuildContext context, String title) {
  showModalBottomSheet<void>(
    context: context,
    sheetAnimationStyle: AppMotion.sheetStyle(context),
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
    final buttonTextStyle = Theme.of(context).textTheme.labelLarge
        ?.merge(AppTypography.button)
        .copyWith(fontSize: 16, letterSpacing: 1.1);

    void openPhone({required bool login}) {
      ref.read(registrationProvider).login = login;
      unawaited(context.push(AppRoutes.phone));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: AppColors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF2F8),
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _OnboardingBackground(),
            SafeArea(
              minimum: const EdgeInsets.only(bottom: 20),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: constraints.maxWidth < constraints.maxHeight
                              ? constraints.maxWidth * 1.26
                              : constraints.maxHeight * .55,
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            children: [
                              Entrance(
                                begin: .18,
                                end: .8,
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
                                  onPressed: () => openPhone(login: false),
                                  child: Text(
                                    l.letsGetStarted.toUpperCase(),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Entrance(
                                begin: .3,
                                end: .9,
                                child: TextButton(
                                  onPressed: () => openPhone(login: true),
                                  child: Text.rich(
                                    TextSpan(
                                      text: '${l.alreadyHaveAccount} ',
                                      children: [
                                        TextSpan(
                                          text: l.logIn,
                                          style: const TextStyle(
                                            color: AppColors.accent,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    style: AppTypography.body.copyWith(
                                      fontSize: 15,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Entrance(
                                begin: .42,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _SocialButton(
                                      label: l.google,
                                      icon: Image.asset(
                                        'assets/images/google_mark.png',
                                        width: 19,
                                        height: 19,
                                        excludeFromSemantics: true,
                                      ),
                                    ),
                                    const SizedBox(width: 28),
                                    _SocialButton(
                                      label: l.facebook,
                                      icon: const Icon(
                                        Icons.facebook,
                                        size: 26,
                                        color: Color(0xFF0877E9),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 26),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: _TermsNotice(),
                              ),
                            ],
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

class _OnboardingBackground extends StatelessWidget {
  const new();

  static const double _imageWidth = 810;
  static const double _imageHeight = 1801;
  // The supplied illustration includes the status bar from a screen capture.
  static const double _statusBarCrop = 60;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: constraints.maxWidth < constraints.maxHeight
          ? BoxFit.cover
          : BoxFit.fitHeight,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.hardEdge,
      child: ClipRect(
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: (_imageHeight - _statusBarCrop) / _imageHeight,
          child: Image.asset(
            'assets/images/image.png',
            width: _imageWidth,
            height: _imageHeight,
            semanticLabel: AppLocalizations.of(context).appTitle,
          ),
        ),
      ),
    ),
  );
}

class _SocialButton extends StatelessWidget {
  const new({required this.label, required this.icon});

  final String label;
  final Widget icon;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: label,
    onPressed: () => showPlaceholderSheet(context, label),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.surface,
      fixedSize: const Size.square(44),
    ),
    icon: icon,
  );
}

class _TermsNotice extends StatefulWidget {
  const new();

  @override
  State<_TermsNotice> createState() => _TermsNoticeState();
}

class _TermsNoticeState extends State<_TermsNotice> {
  final TapGestureRecognizer _terms = TapGestureRecognizer();
  final TapGestureRecognizer _privacy = TapGestureRecognizer();

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    _terms.onTap = () => showPlaceholderSheet(context, l.termsOfUse);
    _privacy.onTap = () => showPlaceholderSheet(context, l.privacyPolicy);
    final notice = l.termsNotice(l.termsOfUse, l.privacyPolicy);
    final links = RegExp(
      '${RegExp.escape(l.termsOfUse)}|${RegExp.escape(l.privacyPolicy)}',
    );
    final spans = <TextSpan>[];
    var start = 0;
    for (final match in links.allMatches(notice)) {
      final label = match[0]!;
      spans.addAll([
        TextSpan(text: notice.substring(start, match.start)),
        TextSpan(
          text: label,
          style: const TextStyle(color: AppColors.accent),
          recognizer: label == l.termsOfUse ? _terms : _privacy,
        ),
      ]);
      start = match.end;
    }
    spans.add(TextSpan(text: notice.substring(start)));
    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.center,
      style: AppTypography.caption.copyWith(fontSize: 13, height: 1.45),
    );
  }
}
