import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/app_controls.dart';
import 'package:jdonuts_app/core/widgets/entrance.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeScreen extends StatelessWidget {
  const new({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.registrationBackground,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.lg * 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      alignment: WrapAlignment.center,
                      children: [
                        for (var index = 0; index < 4; index++)
                          Entrance(
                            begin: index * .12,
                            end: .6 + index * .1,
                            child: Container(
                              width: AppSpacing.xl * 4,
                              height: AppSpacing.xl * 4,
                              decoration: BoxDecoration(
                                color: index.isEven
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusCard,
                                ),
                              ),
                              child: const BrandLogo(),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Entrance(
                      begin: .55,
                      child: Text(
                        l.welcomeTitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.display,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Entrance(
                      begin: .65,
                      child: PrimaryButton(
                        label: l.letsExplore,
                        onPressed: () => context.go(AppRoutes.home),
                      ),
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
