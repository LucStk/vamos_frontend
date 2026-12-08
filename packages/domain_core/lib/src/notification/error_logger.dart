// Dans ton package pur (ex: lib/services/error_logger.dart)
// domain_core ou stored_file_application
import 'dart:async';

import 'package:domain_core/domain_core.dart';

abstract interface class ErrorLogger {
  void logError(Failure failure, [StackTrace? stackTrace]);
}

final Object _shownInPlace = Object();

/// Exécute [body] en marquant que ses échecs seront affichés sur place par
/// l'appelant (un panneau, un champ) : l'[ErrorLogger] les trace, sans les
/// annoncer une seconde fois. La marque suit les `await` de [body], jusqu'au
/// `logError` du runner.
Future<T> failuresShownInPlace<T>(Future<T> Function() body) =>
    runZoned(body, zoneValues: {_shownInPlace: true});

/// Vrai dans [failuresShownInPlace] : l'échec en cours est déjà affiché.
bool get failureShownInPlace => Zone.current[_shownInPlace] == true;
