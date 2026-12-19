import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/l10n/app_localizations.dart';

void main() {
  test('le français accorde les jours comme avant (0 et 1 au singulier)', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    expect(fr.tripDaysCount(0), '0 jour');
    expect(fr.tripDaysCount(1), '1 jour');
    expect(fr.tripDaysCount(3), '3 jours');
  });

  test("l'anglais a ses propres textes", () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.loginSubmit, 'Sign in');
    expect(en.tripDaysCount(1), '1 day');
    expect(en.tripDaysCount(3), '3 days');
  });

  test('une variante régionale retombe sur sa langue', () {
    expect(
      lookupAppLocalizations(const Locale('fr', 'FR')).loginTitle,
      'Connexion',
    );
  });
}
