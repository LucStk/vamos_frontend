import 'package:http/http.dart' as http;

/// Un client HTTP qui sait repartir sur des connexions neuves.
///
/// Un client ordinaire garde ses connexions ouvertes pour la requête
/// suivante. Quand le téléphone change de réseau ou perd le signal, elles
/// meurent sans prévenir : la requête suivante part dessus et attend une
/// réponse qui ne viendra pas, alors que le réseau est revenu.
///
/// Après un échec ou un silence, [renew] abandonne ces connexions. Les
/// requêtes encore en vol ne sont pas coupées : sur un réseau seulement lent,
/// elles peuvent aboutir.
class RenewableHttpClient extends http.BaseClient {
  RenewableHttpClient({this.timeout, http.Client Function()? create})
    : _create = create ?? http.Client.new;

  /// Silence toléré, avant la réponse comme pendant. Null : sans limite, c'est
  /// à l'appelant d'en poser une.
  final Duration? timeout;

  final http.Client Function() _create;
  late http.Client _inner = _create();

  /// Les prochaines requêtes ouvriront de nouvelles connexions.
  ///
  /// L'ancien client n'est pas fermé : `close` couperait ses requêtes en vol.
  /// Ses connexions inactives se ferment seules au bout de quelques secondes.
  void renew() => _inner = _create();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final inner = _inner;
    final limit = timeout;
    try {
      final sent = inner.send(request);
      if (limit == null) return await sent;

      final response = await sent.timeout(limit);
      return http.StreamedResponse(
        response.stream.timeout(limit),
        response.statusCode,
        contentLength: response.contentLength,
        request: response.request,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        reasonPhrase: response.reasonPhrase,
      );
    } catch (_) {
      // Plusieurs requêtes échouent souvent ensemble : un seul renouvellement.
      if (identical(inner, _inner)) renew();
      rethrow;
    }
  }
}

/// Les requêtes vers le backend. Sans limite ici : `FerryClientX.execute` pose
/// la sienne, qui dépend de la requête.
final backendHttpClient = RenewableHttpClient();

/// Les requêtes vers Supabase. Sans limite, un renouvellement de session parti
/// sur une connexion morte bloquait tous les suivants jusqu'au redémarrage.
final authHttpClient = RenewableHttpClient(
  timeout: const Duration(seconds: 15),
);
