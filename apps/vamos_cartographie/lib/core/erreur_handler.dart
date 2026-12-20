import 'package:dartz/dartz.dart';
import 'package:flutter/rendering.dart';
import "package:domain_core/domain_core.dart";

import 'package:stack_trace/stack_trace.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/core/errors/exceptions_mappers/exceptions_mappers.dart';
import 'package:vamos_cartographie/core/errors/exceptions_mappers/graphql_error_mapper.dart';
import 'package:vamos_cartographie/core/domain/notification_type.dart';
import 'package:vamos_cartographie/core/injection/notification_provider.dart';
import 'package:vamos_cartographie/core/l10n/app_locale_provider.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

Future<Either<Failure, T>> guard<T>(
  Future<T> Function() action, {
  GraphQLErrorsMapper? graphqlMapper,
}) async {
  try {
    return Right(await action());
  } catch (e, s) {
    final failure = ExceptionMapper.fromException(
      e,
      stackTrace: s,
      graphqlMapper: graphqlMapper,
    );
    debugPrint('guard caught: $failure');
    return Left(failure);
  }
}

class ErrorHandler implements ErrorLogger {
  // Pattern Singleton classique
  ErrorHandler._privateConstructor();
  static final ErrorHandler instance = ErrorHandler._privateConstructor();

  /// Le conteneur Riverpod de l'app, pour atteindre les notifications.
  ProviderContainer? _container;
  void init(ProviderContainer container) {
    _container = container;
  }

  /// L'échec d'une action de l'utilisateur : c'est par ici que passent les
  /// modifications optimistes annulées (route, étapes, pins, voyages,
  /// fichiers, profil). Tracé, puis annoncé : sans la notification,
  /// l'interface revenait en arrière sans rien dire.
  ///
  /// Sauf si l'appelant l'affiche déjà sur place ([failuresShownInPlace]) :
  /// un panneau d'édition, un champ modifiable.
  @override
  void logError(Failure failure, [StackTrace? stackTrace]) {
    handle(failure, stackTrace);
    if (failureShownInPlace) return;
    _container
        ?.read(notificationQueueProvider.notifier)
        .show(
          message: _userMessage(failure),
          type: NotificationType.error,
          duration: const Duration(seconds: 5),
        );
  }

  /// Le texte traduit de l'échec : un échec inattendu ne porte qu'un
  /// message technique, qu'on ne montre pas tel quel.
  String _userMessage(Failure failure) {
    final container = _container;
    if (container == null) return failure.message;
    return container.read(appLocalizationsProvider).failure(failure);
  }

  /// Une exception non rattrapée (Flutter, zone) : la console seulement. En
  /// faire une notification en montrerait aussi pour chaque erreur de mise en
  /// page.
  void handle(Object error, StackTrace? stackTrace) {
    if (stackTrace != null) {
      // Convertit en objet Trace puis prend les 15 premiers frames
      final trace = Trace.from(stackTrace);
      final limitedTrace = Trace(trace.frames.take(150));

      debugPrint('Erreur capturée : $error ->\n$limitedTrace');
    } else {
      debugPrint('Erreur capturée : $error -> Pas de StackTrace');
    }
  }
}
