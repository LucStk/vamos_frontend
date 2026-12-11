import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vamos_cartographie/core/network/client_config.dart';

/// Où l'app lit l'arbre des territoires de l'Atlas : le fichier que publie
/// `just territories-export` dans le bucket public du backend.
abstract final class TerritoriesConfig {
  /// `TERRITORIES_URL` dans le `.env` s'il y est. Sinon déduite de
  /// [ClientConfig.url] : même machine, port du S3 (8333), comme les images.
  /// Basculer le backend par `--dart-define=BACKEND_URL=...` bascule donc
  /// aussi ce fichier.
  static Uri get url {
    final explicit = dotenv.env['TERRITORIES_URL'];
    if (explicit != null && explicit.isNotEmpty) return Uri.parse(explicit);
    return Uri.parse(ClientConfig.url).replace(
      port: 8333,
      path: '/images-app/atlas/territories.json',
    );
  }
}
