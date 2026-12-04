import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/auth/domain/auth_repository.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/features/settings/data/app_locale.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _savingLanguage = false;
  bool _signingOut = false;

  Future<void> _selectLanguage(Locale locale) async {
    setState(() => _savingLanguage = true);
    final saved = await ref.read(appLocaleProvider.notifier).select(locale);
    if (!mounted) return;
    setState(() => _savingLanguage = false);
    if (!saved) _showError();
  }

  Future<void> _logOut() async {
    setState(() => _signingOut = true);
    final result = await ref.read(sessionProvider).logOut();
    if (!mounted) return;
    setState(() => _signingOut = false);
    if (result.isSuccess) {
      context.go(AppRoutes.onboarding);
    } else {
      _showError();
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).somethingWentWrong)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final locale = ref.watch(appLocaleProvider);
    return MainScaffold(
      index: 4,
      child: Builder(
        builder: (context) => ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Semantics(
              header: true,
              child: Text(l.settings, style: AppTypography.display),
            ),
            const SizedBox(height: AppSpacing.lg),
            ListenableBuilder(
              listenable: session,
              builder: (context, _) => _AccountCard(profile: session.profile),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(l.settingsLanguage, style: AppTypography.title),
            const SizedBox(height: AppSpacing.sm),
            Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              clipBehavior: Clip.antiAlias,
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              ),
              child: Column(
                children: [
                  for (final (index, option)
                      in AppLocale.supported.indexed) ...[
                    if (index != 0) const Divider(height: 1, indent: 56),
                    _LanguageTile(
                      title: option.languageCode == 'en' ? 'English' : 'မြန်မာ',
                      selected:
                          Localizations.localeOf(context).languageCode ==
                          option.languageCode,
                      onTap: _savingLanguage || locale.isLoading
                          ? null
                          : () => _selectLanguage(option),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton.icon(
              onPressed: _signingOut ? null : _logOut,
              icon: const Icon(Icons.logout),
              label: Text(l.logOut),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: .4)),
                minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const new({required this.profile});

  final AuthProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = profile?.fullName ?? '';
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.homeSky, Color(0xFFFBE4EE)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.accountProfile, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const CircleAvatar(
                  radius: AppSpacing.lg,
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.navBlue,
                  child: Icon(Icons.person_outline_rounded, size: 28),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? l.accountProfile : name,
                        style: AppTypography.title,
                      ),
                      if (profile case final account?) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          account.phone,
                          textDirection: TextDirection.ltr,
                          style: AppTypography.body,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const new({required this.title, required this.selected, required this.onTap});

  final String title;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    selected: selected,
    selectedColor: AppColors.textPrimary,
    selectedTileColor: AppColors.homeSky.withValues(alpha: .28),
    leading: Icon(
      Icons.translate_rounded,
      color: selected ? AppColors.navBlue : AppColors.textSecondary,
    ),
    title: Text(title),
    trailing: Icon(
      selected ? Icons.check_circle : Icons.radio_button_unchecked,
      color: selected ? AppColors.navBlue : AppColors.disabled,
    ),
  );
}
