import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jdonuts_app/core/database/catalog_refresh.dart';
import 'package:jdonuts_app/core/network/connectivity_service.dart';
import 'package:jdonuts_app/core/router/app_router.dart';
import 'package:jdonuts_app/core/theme/app_theme.dart';
import 'package:jdonuts_app/features/settings/data/app_locale.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class JDonutsApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(onlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(_refreshOnReconnect(ref.read(catalogRefreshProvider)));
      }
    });
    return MaterialApp.router(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
      locale: ref.watch(appLocaleProvider).value,
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: MediaQuery.disableAnimationsOf(context)
              ? theme.copyWith(
                  pageTransitionsTheme: AppTheme.reducedMotionTransitions,
                )
              : theme,
          child: child!,
        );
      },
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        _BurmesePlatformFallback<MaterialLocalizations>(
          DefaultMaterialLocalizations.delegate,
        ),
        _BurmesePlatformFallback<CupertinoLocalizations>(
          DefaultCupertinoLocalizations.delegate,
        ),
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}

Future<void> _refreshOnReconnect(CatalogRefresh catalog) async {
  try {
    await catalog.refresh();
  } on Exception catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
  }
}

class _BurmesePlatformFallback<T> extends LocalizationsDelegate<T> {
  const new(this.fallback);

  final LocalizationsDelegate<T> fallback;

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'my';

  @override
  Future<T> load(Locale locale) => fallback.load(const Locale('en'));

  @override
  bool shouldReload(covariant _BurmesePlatformFallback<T> old) => false;
}
