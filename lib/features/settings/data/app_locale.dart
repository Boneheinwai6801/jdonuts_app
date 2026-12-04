import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';

final appLocaleProvider = AsyncNotifierProvider<AppLocale, Locale?>(
  AppLocale.new,
);

class AppLocale extends AsyncNotifier<Locale?> {
  static const _key = 'app_locale';
  static const supported = [Locale('en'), Locale('my')];

  @override
  Future<Locale?> build() async {
    try {
      final code = await ref.watch(sessionStoreProvider).read(_key);
      return supported
          .where((locale) => locale.languageCode == code)
          .firstOrNull;
    } on Exception {
      return null;
    }
  }

  Future<bool> select(Locale locale) async {
    if (!supported.contains(locale)) return false;
    try {
      await ref.read(sessionStoreProvider).write(_key, locale.languageCode);
      if (ref.mounted) state = AsyncData(locale);
      return true;
    } on Exception {
      return false;
    }
  }
}
