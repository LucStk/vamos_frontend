import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/territory_cache.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/territory_file_datasource.dart';

Uint8List _file(String version) => utf8.encode(
  jsonEncode({
    'version': version,
    'territories': [
      {
        'id': 'Monde',
        'parentId': null,
        'name': 'Monde',
        'level': 0,
        'colorIndex': 1,
        'bounds': {'minLng': 0, 'minLat': 0, 'maxLng': 10, 'maxLat': 10},
        'shape': <Object>[],
      },
    ],
  }),
);

final class _MemoryCache implements TerritoryCache {
  _MemoryCache([this.file]);

  CachedTerritories? file;

  @override
  Future<CachedTerritories?> read() async => file;

  @override
  Future<void> write(CachedTerritories file) async => this.file = file;
}

final _url = Uri.parse('https://example.test/atlas/territories.json');

void main() {
  test('sans cache : le serveur, puis écrit sur l’appareil', () async {
    final cache = _MemoryCache();
    final source = TerritoryFileDatasource(
      _url,
      cache: cache,
      client: MockClient(
        (_) async =>
            http.Response.bytes(_file('v1'), 200, headers: {'etag': '"a"'}),
      ),
    );

    final versions = await source
        .territoryAtlas()
        .map((a) => a.version)
        .toList();

    expect(versions, ['v1']);
    expect(cache.file!.etag, '"a"');
  });

  test(
    'en cache et 304 : seul l’arbre du cache, requête conditionnelle',
    () async {
      late http.Request sent;
      final source = TerritoryFileDatasource(
        _url,
        cache: _MemoryCache(
          CachedTerritories(_file('v1'), etag: '"a"', lastModified: 'hier'),
        ),
        client: MockClient((request) async {
          sent = request;
          return http.Response('', 304);
        }),
      );

      final versions = await source
          .territoryAtlas()
          .map((a) => a.version)
          .toList();

      expect(versions, ['v1']);
      expect(sent.headers['If-None-Match'], '"a"');
      expect(sent.headers['If-Modified-Since'], 'hier');
    },
  );

  test('en cache et fichier neuf : le cache, puis le neuf, gardé', () async {
    final cache = _MemoryCache(CachedTerritories(_file('v1'), etag: '"a"'));
    final source = TerritoryFileDatasource(
      _url,
      cache: cache,
      client: MockClient(
        (_) async =>
            http.Response.bytes(_file('v2'), 200, headers: {'etag': '"b"'}),
      ),
    );

    final versions = await source
        .territoryAtlas()
        .map((a) => a.version)
        .toList();

    expect(versions, ['v1', 'v2']);
    expect(cache.file!.etag, '"b"');
  });

  test('sans validateur et même fichier : rien de plus que le cache', () async {
    final source = TerritoryFileDatasource(
      _url,
      cache: _MemoryCache(CachedTerritories(_file('v1'))),
      client: MockClient((_) async => http.Response.bytes(_file('v1'), 200)),
    );

    final versions = await source
        .territoryAtlas()
        .map((a) => a.version)
        .toList();

    expect(versions, ['v1']);
  });

  test('en cache et hors ligne : le cache, sans erreur', () async {
    final source = TerritoryFileDatasource(
      _url,
      cache: _MemoryCache(CachedTerritories(_file('v1'))),
      client: MockClient((_) async => throw http.ClientException('hors ligne')),
    );

    final versions = await source
        .territoryAtlas()
        .map((a) => a.version)
        .toList();

    expect(versions, ['v1']);
  });

  test('sans cache et hors ligne : l’erreur remonte', () async {
    final source = TerritoryFileDatasource(
      _url,
      cache: _MemoryCache(),
      client: MockClient((_) async => throw http.ClientException('hors ligne')),
    );

    expect(
      source.territoryAtlas().toList(),
      throwsA(isA<http.ClientException>()),
    );
  });
}
