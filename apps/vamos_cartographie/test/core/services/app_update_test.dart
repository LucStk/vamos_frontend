import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vamos_cartographie/core/services/app_update/app_update.dart';

void main() {
  final url = Uri.parse('https://s3.example/vamos/releases/android.json');
  const apk = 'https://s3.example/vamos/releases/vamos-0.2.0+3.apk';

  MockClient serving(Object body, {int status = 200}) =>
      MockClient((_) async => http.Response(jsonEncode(body), status));

  test('propose une version publiée plus récente', () async {
    final release = await fetchNewerRelease(
      client: serving({'build': 3, 'version': '0.2.0', 'url': apk}),
      url: url,
      currentBuild: 2,
    );
    expect(release?.build, 3);
    expect(release?.version, '0.2.0');
    expect(release?.url, Uri.parse(apk));
  });

  test('rien quand l\'app est déjà à jour', () async {
    final release = await fetchNewerRelease(
      client: serving({'build': 3, 'version': '', 'url': apk}),
      url: url,
      currentBuild: 3,
    );
    expect(release, isNull);
  });

  test('rien quand l\'annonce manque ou est illisible', () async {
    expect(
      await fetchNewerRelease(
        client: serving({}, status: 404),
        url: url,
        currentBuild: 1,
      ),
      isNull,
    );
    expect(
      await fetchNewerRelease(
        client: serving({'build': 'x'}),
        url: url,
        currentBuild: 1,
      ),
      isNull,
    );
  });
}
