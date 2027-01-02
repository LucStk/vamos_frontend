// core/network/backend_health.dart
import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:vamos_cartographie/core/network/client_config.dart';

/// Liaison avec le backend, vue depuis l'application.
enum BackendHealth {
  /// Le backend a répondu à la dernière requête. État initial : rien ne prouve
  /// encore le contraire, et un bandeau affiché au démarrage serait un mensonge
  /// une fois sur deux.
  online,

  /// Le backend ne répond pas, vérification faite.
  offline,

  /// Vérification en cours, demandée par [BackendHealthMonitor.recheck].
  checking,
}

/// `true` si le backend est joignable. Injectable pour les tests.
typedef BackendProbe = Future<bool> Function();

/// Suit la joignabilité du backend, et y revient de lui-même.
///
/// Alimenté par le lien Ferry (voir `ferry_client.dart`) : toute réponse reçue
/// vaut [BackendHealth.online]. Un échec, lui, ne suffit pas à se dire hors
/// connexion : sur un réseau instable, une requête sur dix échoue pendant que
/// les autres passent. Il déclenche une vérification, et c'est elle qui
/// tranche. Une erreur GraphQL n'y change rien — le serveur a répondu, donc il
/// est joignable.
///
/// Hors connexion, le backend est retesté en silence, de plus en plus
/// rarement ([_retryDelays]), tant que l'app est à l'écran.
///
/// Singleton, comme `ErrorHandler.instance` : le lien Ferry est construit en
/// dehors de tout `ProviderContainer`. Via Riverpod : `reconnectionsProvider`.
class BackendHealthMonitor extends ValueNotifier<BackendHealth> {
  BackendHealthMonitor({BackendProbe? probe})
    : _probe = probe ?? pingBackend,
      super(BackendHealth.online);

  /// Instance utilisée par le client Ferry et par le bandeau de connexion.
  static final BackendHealthMonitor instance = BackendHealthMonitor();

  /// Attente avant chaque nouvel essai ; la dernière se répète.
  static const _retryDelays = [
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 15),
  ];

  /// Un test demandé à la main dure au moins ce temps : sans réseau il échoue
  /// aussitôt, et l'appui semblerait n'avoir rien fait.
  static const _minCheckDuration = Duration(milliseconds: 600);

  final BackendProbe _probe;

  final ValueNotifier<int> _reconnections = ValueNotifier(0);

  Timer? _retryTimer;
  int _retries = 0;
  bool _verifying = false;
  bool _foreground = true;
  bool _disposed = false;

  /// Nombre de réponses reçues : une réponse arrivée pendant une vérification
  /// l'emporte sur elle.
  int _answers = 0;

  /// Incrémenté à chaque retour en ligne, jamais décrémenté.
  ///
  /// Point d'accroche pour recharger des données après une coupure, sans que
  /// ce fichier connaisse les features (voir `reconnection.dart`).
  ValueListenable<int> get reconnections => _reconnections;

  bool get isOffline => value != BackendHealth.online;

  /// Le dernier test demandé à la main a échoué, et rien n'est revenu depuis.
  bool get recheckFailed => _recheckFailed;
  bool _recheckFailed = false;

  /// Le backend a parlé.
  void reportReachable() {
    _answers++;
    _goOnline();
  }

  /// Une requête n'a pas abouti (socket, DNS, TLS, 5xx, silence prolongé) :
  /// on vérifie avant de l'annoncer.
  Future<void> reportUnreachable() async {
    if (value != BackendHealth.online || _verifying) return;
    _verifying = true;
    final answers = _answers;
    final reachable = await _probe();
    _verifying = false;
    if (_disposed || reachable || answers != _answers) return;
    if (value == BackendHealth.online) _goOffline();
  }

  /// Retente une connexion. Renvoie `true` si le backend a répondu.
  Future<bool> recheck() async {
    if (value == BackendHealth.checking) return false;
    _retryTimer?.cancel();
    _recheckFailed = false;
    value = BackendHealth.checking;

    final (reachable, _) = await (
      _probe(),
      Future<void>.delayed(_minCheckDuration),
    ).wait;
    if (_disposed) return reachable;
    // Une requête a pu aboutir entre-temps.
    if (value != BackendHealth.checking) return true;
    if (reachable) {
      _goOnline();
    } else {
      _recheckFailed = true;
      _goOffline();
    }
    return reachable;
  }

  /// L'app passe à l'arrière-plan : plus d'essais, pour la batterie.
  void pause() {
    _foreground = false;
    _retryTimer?.cancel();
  }

  /// L'app revient à l'écran : si la liaison était perdue, essai immédiat.
  void resume() {
    _foreground = true;
    _retries = 0;
    if (value == BackendHealth.offline) unawaited(_retry());
  }

  void _goOnline() {
    final wasDown = value != BackendHealth.online;
    _retryTimer?.cancel();
    _recheckFailed = false;
    value = BackendHealth.online;
    if (wasDown) _reconnections.value++;
  }

  void _goOffline() {
    value = BackendHealth.offline;
    _retries = 0;
    _scheduleRetry();
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    if (!_foreground) return;
    final delay = _retryDelays[math.min(_retries, _retryDelays.length - 1)];
    _retries++;
    _retryTimer = Timer(delay, _retry);
  }

  Future<void> _retry() async {
    _retryTimer?.cancel();
    final reachable = await _probe();
    if (_disposed || value != BackendHealth.offline) return;
    reachable ? _goOnline() : _scheduleRetry();
  }

  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _reconnections.dispose();
    super.dispose();
  }
}

/// Un POST GraphQL minimal sur l'URL du backend, sur une connexion neuve.
///
/// On ne juge que la joignabilité : un code < 500 signifie que le backend a
/// répondu, même pour refuser (403 sans session, par exemple). Le contenu de
/// la réponse ne nous intéresse pas.
Future<bool> pingBackend({
  Duration timeout = const Duration(seconds: 8),
}) async {
  final url = ClientConfig.url;
  if (url.isEmpty) return false;

  final dio = Dio(
    BaseOptions(
      connectTimeout: timeout,
      sendTimeout: timeout,
      receiveTimeout: timeout,
      // Le code HTTP est une donnée, pas une erreur.
      validateStatus: (_) => true,
    ),
  );

  try {
    final response = await dio.post<Object?>(
      url,
      data: const {'query': 'query VamosPing { __typename }'},
      options: Options(contentType: Headers.jsonContentType),
    );
    final code = response.statusCode ?? 0;
    return code > 0 && code < 500;
  } catch (error) {
    debugPrint('ping backend injoignable : $error');
    return false;
  } finally {
    dio.close(force: true);
  }
}
