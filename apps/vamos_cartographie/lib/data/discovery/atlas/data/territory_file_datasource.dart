import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:discovery_application/discovery_application.dart';
import 'package:vamos_cartographie/data/discovery/atlas/data/territory_cache.dart';
import 'package:vamos_cartographie/core/network/gunzip/gunzip_stub.dart'
    if (dart.library.io) 'package:vamos_cartographie/core/network/gunzip/gunzip_io.dart';

/// L'arbre des territoires, lu dans le fichier statique du backend : plus de
/// requête GraphQL pour lui. Le serveur ne sert plus que les voyages.
///
/// **Gardé sur l'appareil** : au lancement, l'arbre du dernier passage sort
/// tout de suite du cache, puis le serveur est interrogé en arrière-plan avec
/// ses validateurs (`If-None-Match`, `If-Modified-Since`). Un 304 ne coûte
/// rien ; un fichier neuf remplace le cache et suit le premier arbre. Sans
/// validateur du serveur, le fichier est retéléchargé et comparé : identique,
/// il n'est ni redécodé ni renvoyé. Sans réseau, l'arbre en cache reste.
class TerritoryFileDatasource {
  TerritoryFileDatasource(
    this.url, {
    http.Client? client,
    TerritoryCache? cache,
  }) : _client = client ?? http.Client(),
       _cache = cache ?? TerritoryCache();

  final Uri url;
  final http.Client _client;
  final TerritoryCache _cache;

  /// Un ou deux arbres : celui du cache s'il y en a un, puis celui du
  /// serveur s'il a changé. N'échoue que si aucun arbre n'a pu sortir.
  Stream<TerritoryAtlas> territoryAtlas() async* {
    var cached = await _cache.read();
    if (cached != null) {
      try {
        yield await compute(_decode, cached.bytes);
      } catch (e) {
        debugPrint('territoires : cache illisible, ignoré ($e)');
        cached = null;
      }
    }

    final http.Response response;
    final TerritoryAtlas fresh;
    try {
      response = await _client
          .get(
            url,
            headers: {
              'If-None-Match': ?cached?.etag,
              'If-Modified-Since': ?cached?.lastModified,
            },
          )
          // Quelques mégaoctets, une fois par lancement : rien n'attend dessus
          // que l'Atlas lui-même, et plus rien du tout s'il est en cache.
          .timeout(const Duration(seconds: 60));
      if (cached != null && response.statusCode == 304) return;
      if (response.statusCode != 200) {
        throw http.ClientException(
          'territoires : HTTP ${response.statusCode}',
          url,
        );
      }
      // Pas de validateur côté serveur : le même fichier, rien de neuf.
      if (cached != null && listEquals(response.bodyBytes, cached.bytes)) {
        return;
      }
      fresh = await compute(_decode, response.bodyBytes);
    } catch (e) {
      if (cached == null) rethrow;
      debugPrint('territoires : serveur injoignable ou fichier refusé, cache gardé ($e)');
      return;
    }

    // Écrit avant de rendre l'arbre : un abonné qui s'en va aussitôt
    // n'empêche pas le prochain lancement d'en profiter.
    try {
      await _cache.write(
        CachedTerritories(
          response.bodyBytes,
          etag: response.headers['etag'],
          lastModified: response.headers['last-modified'],
        ),
      );
    } catch (e) {
      debugPrint('territoires : cache non écrit ($e)');
    }
    yield fresh;
  }

  /// À passer à `compute` : l'arbre se charge pendant que la carte s'affiche,
  /// et décoder quelques mégaoctets la figerait.
  static TerritoryAtlas _decode(Uint8List bytes) {
    // Encore en gzip (1f 8b) : servi compressé sans `Content-Encoding`.
    if (bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
      bytes = gunzip(bytes);
    }
    return decodeTerritoryFile(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );
  }
}
