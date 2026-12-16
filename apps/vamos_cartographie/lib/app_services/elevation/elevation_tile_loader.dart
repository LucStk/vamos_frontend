import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:sketch_matching/sketch_matching.dart';
import 'package:vamos_cartographie/core/network/elevation_tiles_config.dart';

/// Charge les tuiles d'élévation ([ElevationTilesConfig]) et les garde en
/// mémoire (les plus récentes d'abord) : rouvrir un même parcours ne
/// retélécharge rien.
class ElevationTileLoader {
  ElevationTileLoader({
    required this.urlTemplate,
    http.Client? client,
    this.capacity = 200,
  }) : _client = client ?? http.Client();

  final String urlTemplate;
  final http.Client _client;

  /// Tuiles gardées en mémoire (PNG de ~100 Ko chacune).
  final int capacity;

  final _cache = <TileId, Uint8List>{};
  final _pending = <TileId, Future<Uint8List?>>{};

  /// Les tuiles [tiles] qu'on a pu obtenir. Une tuile manquante (réseau,
  /// erreur) laisse un trou, comblé entre ses voisines au calcul.
  Future<Map<TileId, Uint8List>> load(
    Set<TileId> tiles, {
    int concurrency = 6,
  }) async {
    final out = <TileId, Uint8List>{};
    final queue = tiles.toList();
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final t = queue.removeLast();
        final bytes = await _tile(t);
        if (bytes != null) out[t] = bytes;
      }
    }

    await Future.wait([for (var i = 0; i < concurrency; i++) worker()]);
    return out;
  }

  Future<Uint8List?> _tile(TileId t) {
    final cached = _cache.remove(t);
    if (cached != null) {
      _cache[t] = cached; // Le plus récent, à la fin.
      return Future.value(cached);
    }
    return _pending[t] ??= _fetch(t).whenComplete(() => _pending.remove(t));
  }

  Future<Uint8List?> _fetch(TileId t) async {
    final url = urlTemplate
        .replaceAll('{z}', '${t.z}')
        .replaceAll('{x}', '${t.x}')
        .replaceAll('{y}', '${t.y}');
    try {
      final response = await _client.get(Uri.parse(url));
      if (response.statusCode != 200) return null;
      final bytes = response.bodyBytes;
      _cache[t] = bytes;
      while (_cache.length > capacity) {
        _cache.remove(_cache.keys.first);
      }
      return bytes;
    } catch (e) {
      debugPrint('Altitudes : tuile $t indisponible ($e)');
      return null;
    }
  }

  void close() => _client.close();
}

final elevationTileLoaderProvider = Provider<ElevationTileLoader>((ref) {
  final loader = ElevationTileLoader(
    urlTemplate: ElevationTilesConfig.urlTemplate,
  );
  ref.onDispose(loader.close);
  return loader;
});
