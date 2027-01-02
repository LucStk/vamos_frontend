import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:tile_analysis/matching.dart';
import 'package:vamos_cartographie/core/network/gunzip/gunzip_stub.dart'
    if (dart.library.io) 'package:vamos_cartographie/core/network/gunzip/gunzip_io.dart';

/// La source des tuiles : la même que la carte (`assets/map/styles/vamos.json`,
/// source `openmaptiles`). Son TileJSON donne l'adresse versionnée des tuiles.
const kMatchTileJsonUrl = 'https://tiles.openfreemap.org/planet';

/// Charge les tuiles (z12 ou z14) nécessaires au recalage local, et les
/// garde en mémoire (les plus récentes d'abord) : redessiner au même endroit
/// ne retélécharge rien.
class MatchTileLoader {
  MatchTileLoader({http.Client? client, this.capacity = 400})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// Tuiles gardées en mémoire (~50 à 300 Ko chacune).
  final int capacity;

  /// Un réseau muet est un réseau absent : on le dit plutôt que d'attendre.
  static const _timeout = Duration(seconds: 15);

  final _cache = <TileId, Uint8List>{};
  final _pending = <TileId, Future<Uint8List?>>{};
  Future<String>? _template;

  /// Les tuiles [tiles]. À la première qui manque (réseau, erreur), ou dès que
  /// [stop] aboutit, les suivantes ne sont plus demandées : il en manque alors
  /// dans la réponse. Celles déjà obtenues resserviront.
  Future<Map<TileId, Uint8List>> load(
    Set<TileId> tiles, {
    required Future<void> stop,
    int concurrency = 8,
  }) async {
    final out = <TileId, Uint8List>{};
    final queue = tiles.toList();
    unawaited(stop.then((_) => queue.clear()));
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final t = queue.removeLast();
        final bytes = await _tile(t);
        if (bytes == null) return queue.clear();
        out[t] = bytes;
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
    try {
      final template = await (_template ??= _resolveTemplate());
      final url = template
          .replaceAll('{z}', '${t.z}')
          .replaceAll('{x}', '${t.x}')
          .replaceAll('{y}', '${t.y}');
      final response = await _client.get(Uri.parse(url)).timeout(_timeout);
      // 204, 404 : tuile vide (mer, désert).
      if (response.statusCode case 204 || 404) {
        return _remember(t, Uint8List(0));
      }
      if (response.statusCode != 200) return null;
      var bytes = response.bodyBytes;
      // Encore en gzip (1f 8b) : servie compressée sans le dire.
      if (bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
        bytes = gunzip(bytes);
      }
      return _remember(t, bytes);
    } catch (e) {
      debugPrint('Recalage local : tuile $t indisponible ($e)');
      return null;
    }
  }

  Uint8List _remember(TileId t, Uint8List bytes) {
    _cache[t] = bytes;
    while (_cache.length > capacity) {
      _cache.remove(_cache.keys.first);
    }
    return bytes;
  }

  Future<String> _resolveTemplate() async {
    try {
      final response = await _client
          .get(Uri.parse(kMatchTileJsonUrl))
          .timeout(_timeout);
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final tiles = json['tiles'] as List<dynamic>;
      return tiles.first as String;
    } catch (_) {
      // Réessayer au prochain appel plutôt que de garder l'échec.
      _template = null;
      rethrow;
    }
  }

  void close() => _client.close();
}

final matchTileLoaderProvider = Provider<MatchTileLoader>((ref) {
  final loader = MatchTileLoader();
  ref.onDispose(loader.close);
  return loader;
});
