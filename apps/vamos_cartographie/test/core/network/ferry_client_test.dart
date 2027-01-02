import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vamos_cartographie/core/network/backend_health.dart';
import 'package:vamos_cartographie/core/network/ferry_client.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/core/network/renewable_http_client.dart';
import 'package:vamos_cartographie/data/account/user_profile/data/graphql/__generated__/user_profile_queries.req.gql.dart';

void main() {
  /// Chaque client de [clients] tient lieu d'un lot de connexions.
  RenewableHttpClient pool(
    List<MockClientHandler> clients, {
    Duration? timeout,
  }) {
    var next = 0;
    return RenewableHttpClient(
      timeout: timeout,
      create: () => MockClient(clients[next++]),
    );
  }

  Future<http.Response> dead(http.Request _) =>
      Completer<http.Response>().future;
  Future<http.Response> alive(http.Request _) async => http.Response(
    '{"data": {"__typename": "Query", "me": {"__typename": "User", "id": "u1", "profile": null}}}',
    200,
  );

  test(
    'après un silence, la requête suivante part sur une connexion neuve',
    () async {
      final health = BackendHealthMonitor(probe: () async => true);
      addTearDown(health.dispose);
      final client = createClient(
        url: 'http://backend.test/graphql/',
        health: health,
        httpClient: pool([dead, alive]),
        accessToken: () async => null,
        silence: const Duration(milliseconds: 20),
      );

      await expectLater(
        client.execute(GGetMeReq(), timeout: const Duration(milliseconds: 60)),
        throwsA(isA<TimeoutException>()),
      );
      final again = await client.execute(
        GGetMeReq(),
        timeout: const Duration(seconds: 2),
      );
      expect(again.me.id, 'u1');
      expect(health.value, BackendHealth.online);
    },
  );

  for (final (status, probes) in [(403, 0), (503, 1)]) {
    test('une réponse $status demande $probes vérification', () async {
      var asked = 0;
      final health = BackendHealthMonitor(
        probe: () async {
          asked++;
          return true;
        },
      );
      addTearDown(health.dispose);
      Future<http.Response> refuse(http.Request _) async =>
          http.Response('{"errors": [{"message": "non"}]}', status);
      final client = createClient(
        url: 'http://backend.test/graphql/',
        health: health,
        httpClient: pool([refuse]),
        accessToken: () async => null,
      );
      await expectLater(client.execute(GGetMeReq()), throwsA(anything));
      expect(asked, probes);
    });
  }

  test(
    'avec une limite, une connexion morte échoue puis est remplacée',
    () async {
      final client = pool([
        dead,
        alive,
      ], timeout: const Duration(milliseconds: 20));
      final url = Uri.parse('http://auth.test/');
      await expectLater(client.get(url), throwsA(isA<TimeoutException>()));
      expect((await client.get(url)).statusCode, 200);
    },
  );
}
