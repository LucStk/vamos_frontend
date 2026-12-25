import 'package:vamos_cartographie/core/network/territories_config.dart';

/// Où l'app apprend quelle archive de tuiles lire (véloroutes d'Europe...) :
/// le fichier que publie `just tiles-publish` dans le bucket public du
/// backend, `{"archive": "reseaux-2026-12.pmtiles"}`, à côté de l'archive.
abstract final class NetworkTilesConfig {
  /// `NETWORK_TILES_URL` dans le fichier `env/` s'il y est, sinon à côté des
  /// territoires ([TerritoriesConfig.url]) : les deux sont dans le même bucket.
  static Uri get url {
    const explicit = String.fromEnvironment('NETWORK_TILES_URL');
    if (explicit.isNotEmpty) return Uri.parse(explicit);
    return TerritoriesConfig.url.resolve('../tiles/reseaux.json');
  }
}
