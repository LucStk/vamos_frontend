import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:vamos_cartographie/core/network/client_config.dart';

/// La dernière version Android publiée, telle que l'annonce
/// `just android-release` côté backend dans `releases/android.json`.
class AppRelease {
  const AppRelease({
    required this.build,
    required this.version,
    required this.url,
  });

  factory AppRelease.fromJson(Map<String, dynamic> json) => AppRelease(
    build: json['build'] as int,
    version: json['version'] as String? ?? '',
    url: Uri.parse(json['url'] as String),
  );

  /// Le nombre après le `+` de `version:` dans pubspec.yaml.
  final int build;

  /// Nom affiché (ex. `0.2.0`), vide s'il n'a pas été donné.
  final String version;

  /// L'APK à télécharger.
  final Uri url;
}

/// Où l'app lit l'annonce de version : `RELEASE_URL` dans le `.env` s'il y
/// est, sinon déduite de [ClientConfig.url] comme les territoires.
abstract final class AppReleaseConfig {
  static Uri get url {
    final explicit = dotenv.env['RELEASE_URL'];
    if (explicit != null && explicit.isNotEmpty) return Uri.parse(explicit);
    return Uri.parse(
      ClientConfig.url,
    ).replace(port: 8333, path: '/images-app/releases/android.json');
  }
}

/// La version publiée si elle est plus récente que [currentBuild], sinon
/// `null`. Tout échec (réseau, fichier absent ou mal formé) donne aussi
/// `null` : pas de bandeau plutôt qu'une erreur.
Future<AppRelease?> fetchNewerRelease({
  required http.Client client,
  required Uri url,
  required int currentBuild,
}) async {
  try {
    final response = await client.get(url).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return null;
    final release = AppRelease.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
    return release.build > currentBuild ? release : null;
  } catch (_) {
    return null;
  }
}
