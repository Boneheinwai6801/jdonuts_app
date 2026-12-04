import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class OfflineBanner extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      color: AppColors.error,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Text(
        AppLocalizations.of(context).offlineBanner,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.surface),
      ),
    ),
  );
}
