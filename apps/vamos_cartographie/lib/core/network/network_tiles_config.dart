import 'package:vamos_cartographie/core/network/client_config.dart';

/// Où l'app apprend quelle archive de tuiles lire (véloroutes d'Europe...) :
/// le fichier que publie `just tiles-publish` dans le bucket public du
/// backend, `{"archive": "reseaux-2026-12.pmtiles"}`, à côté de l'archive.
abstract final class NetworkTilesConfig {
  /// `NETWORK_TILES_URL` dans le fichier `env/` s'il y est, sinon déduite de
  /// [ClientConfig.url] comme les territoires.
  static Uri get url {
    const explicit = String.fromEnvironment('NETWORK_TILES_URL');
    if (explicit.isNotEmpty) return Uri.parse(explicit);
    return Uri.parse(
      ClientConfig.url,
    ).replace(port: 8333, path: '/images-app/tiles/reseaux.json');
  }
}
