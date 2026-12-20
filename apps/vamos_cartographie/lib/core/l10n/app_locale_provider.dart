// Locale importé directement : riverpod_generator doit résoudre le type que
// rend le provider, sans dépendre de ce que material_ui réexporte.
// ignore: unnecessary_import
import 'dart:ui' show Locale;

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vamos_cartographie/core/l10n/app_localizations.dart';

part 'app_locale_provider.g.dart';

/// La langue choisie dans le panneau de compte, gardée sur l'appareil
/// (`shared_preferences`) : c'est un réglage du téléphone, pas du compte.
///
/// `null` : l'app suit la langue du téléphone. C'est le défaut, et c'est aussi
/// l'état tant que le disque n'a pas répondu.
@Riverpod(keepAlive: true)
class AppLocale extends _$AppLocale {
  static const _key = 'app_locale';

  @override
  Locale? build() {
    _restore();
    return null;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null) state = Locale(code);
  }

  /// [locale] `null` : revenir à la langue du téléphone.
  Future<void> set(Locale? locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, locale.languageCode);
    }
  }
}

/// Les textes dans la langue de l'app, pour le code sans `BuildContext`
/// (notifications, états des providers). Dans un widget, préférer
/// `context.l10n`.
@Riverpod(keepAlive: true)
AppLocalizations appLocalizations(Ref ref) {
  final locale =
      ref.watch(appLocaleProvider) ??
      basicLocaleListResolution(
        WidgetsBinding.instance.platformDispatcher.locales,
        AppLocalizations.supportedLocales,
      );
  return lookupAppLocalizations(locale);
}
