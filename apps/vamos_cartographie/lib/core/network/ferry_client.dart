import 'dart:async';

import 'package:ferry/ferry.dart';
import 'package:gql_exec/gql_exec.dart' show Response;
import 'package:gql_http_link/gql_http_link.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vamos_cartographie/core/network/backend_health.dart';
import 'package:vamos_cartographie/core/network/client_config.dart';
import 'package:vamos_cartographie/core/network/renewable_http_client.dart';

/// Passé ce délai sans la moindre réponse, la liaison est vérifiée. Sans ce
/// garde-fou, un serveur qui accepte la connexion puis se tait n'est jamais
/// signalé : le `timeout` de `FerryClientX.execute` annule le flux, et une
/// annulation n'est pas une erreur.
const _silenceBeforeOffline = Duration(seconds: 8);

/// Les paramètres n'existent que pour les tests : par défaut le client
/// alimente le moniteur global, celui que lit le bandeau de connexion.
Client createClient({
  String? url,
  BackendHealthMonitor? health,
  RenewableHttpClient? httpClient,
  Future<String?> Function() accessToken = _freshAccessToken,
  Duration silence = _silenceBeforeOffline,
}) {
  if (url == null) ClientConfig.validate();
  final http = httpClient ?? backendHttpClient;
  final httpLink = HttpLink(url ?? ClientConfig.url, httpClient: http);

  // Remplace AuthLink par Link.function
  final authLink = Link.function((request, [forward]) async* {
    final token = await accessToken();
    final updatedRequest = request.updateContextEntry<HttpLinkHeaders>(
      (headers) => HttpLinkHeaders(
        headers: {
          ...?headers?.headers,
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ),
    );

    yield* forward!(updatedRequest);
  });

  final link = Link.from([
    // En tête de chaîne : il voit tout ce qui part et tout ce qui revient.
    _healthLink(health ?? BackendHealthMonitor.instance, http, silence),
    authLink,
    httpLink,
  ]);

  return Client(
    link: link,
    cache: Cache(),
    defaultFetchPolicies: {OperationType.query: FetchPolicy.NetworkOnly},
  );
}

/// Le jeton de la session, renouvelé s'il a expiré pendant une coupure ou en
/// arrière-plan : le backend répondrait sinon comme à un visiteur.
Future<String?> _freshAccessToken() async {
  final auth = Supabase.instance.client.auth;
  final session = auth.currentSession;
  if (session == null || !session.isExpired) return session?.accessToken;
  try {
    await auth.refreshSession().timeout(_silenceBeforeOffline);
  } on AuthRetryableFetchException catch (error, stackTrace) {
    throw _unreachable(error, stackTrace);
  } on TimeoutException catch (error, stackTrace) {
    throw _unreachable(error, stackTrace);
  } on AuthException {
    // Session refusée : Supabase l'a fermée, on continue en visiteur.
  }
  return auth.currentSession?.accessToken;
}

ServerException _unreachable(Object error, StackTrace stackTrace) =>
    ServerException(
      originalException: error,
      originalStackTrace: stackTrace,
      parsedResponse: null,
    );

Link _healthLink(
  BackendHealthMonitor health,
  RenewableHttpClient http,
  Duration silence,
) => Link.function(
  (request, [forward]) => _watch(forward!(request), health, http, silence),
);

/// Observe le flux sans le modifier : une réponse vaut « joignable », une
/// erreur de transport ou un silence trop long demandent une vérification.
Stream<Response> _watch(
  Stream<Response> upstream,
  BackendHealthMonitor health,
  RenewableHttpClient http,
  Duration silence,
) {
  late StreamSubscription<Response> subscription;
  late StreamController<Response> controller;
  Timer? watchdog;

  void stopWatchdog() {
    watchdog?.cancel();
    watchdog = null;
  }

  controller = StreamController<Response>(
    onListen: () {
      watchdog = Timer(silence, () {
        // La connexion est peut-être morte : les suivantes en ouvrent une autre.
        http.renew();
        health.reportUnreachable();
      });
      subscription = upstream.listen(
        (response) {
          stopWatchdog();
          health.reportReachable();
          controller.add(response);
        },
        onError: (Object error, StackTrace stackTrace) {
          stopWatchdog();
          if (_reachedBackend(error)) {
            health.reportReachable();
          } else {
            health.reportUnreachable();
          }
          controller.addError(error, stackTrace);
        },
        onDone: () {
          stopWatchdog();
          controller.close();
        },
      );
    },
    onPause: () => subscription.pause(),
    onResume: () => subscription.resume(),
    // Requête abandonnée (timeout de `execute`, écran fermé) : on ne conclut
    // rien, mais on éteint le minuteur.
    onCancel: () {
      stopWatchdog();
      return subscription.cancel();
    },
  );

  return controller.stream;
}

/// Une réponse illisible vient quand même du backend : il est joignable, c'est
/// son contenu qui est en cause. Un refus (4xx) aussi. Tout le reste (socket,
/// DNS, TLS, 5xx) non.
bool _reachedBackend(Object error) => switch (error) {
  ResponseFormatException() => true,
  ServerException(:final statusCode?) => statusCode < 500,
  _ => false,
};
