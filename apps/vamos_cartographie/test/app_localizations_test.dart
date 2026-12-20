import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:domain_core/domain_core.dart';
import 'package:vamos_cartographie/core/errors/server_failures.dart';
import 'package:vamos_cartographie/data/account/auth/data/sign_in_failures.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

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

  test('les distances suivent la virgule ou le point de la langue', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(fr.kilometers(12.44), '12,4 km');
    expect(en.kilometers(12.44), '12.4 km');
    expect(fr.meters(849.6), '850 m');
  });

  test("un échec s'affiche selon son type ou son code serveur", () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.failure(InvalidCredentials()), en.errorInvalidCredentials);
    expect(
      en.failure(
        ServerFailure(
          'durée hors bornes',
          code: 'STAY_NIGHTS_OUT_OF_RANGE',
          details: {'min': 1, 'max': 365},
        ),
      ),
      'A stop lasts from 1 to 365 nights.',
    );
    // Un code inconnu ne montre pas le diagnostic du serveur.
    expect(
      en.failure(ServerFailure('trace interne', code: 'NOUVEAU_CODE')),
      en.errorServer,
    );
    expect(en.failure(UnexpectedFailure(message: 'bug')), en.errorUnexpected);
  });
}
