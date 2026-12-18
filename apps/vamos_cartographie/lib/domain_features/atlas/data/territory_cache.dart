import 'dart:typed_data';

import 'package:vamos_cartographie/domain_features/atlas/data/territory_cache_stub.dart'
    if (dart.library.io) 'package:vamos_cartographie/domain_features/atlas/data/territory_cache_io.dart';

/// Le dernier `territories.json` reçu, tel qu'il est arrivé, et de quoi
/// demander au serveur s'il a changé.
final class CachedTerritories {
  const CachedTerritories(this.bytes, {this.etag, this.lastModified});

  final Uint8List bytes;
  final String? etag;
  final String? lastModified;
}

/// Où l'arbre des territoires survit à la fermeture de l'app.
abstract interface class TerritoryCache {
  /// Le cache de la plateforme : un fichier sur mobile et bureau, rien sur le
  /// web, où le navigateur garde déjà le fichier dans son cache HTTP.
  factory TerritoryCache() = PlatformTerritoryCache;

  Future<CachedTerritories?> read();
  Future<void> write(CachedTerritories file);
}
