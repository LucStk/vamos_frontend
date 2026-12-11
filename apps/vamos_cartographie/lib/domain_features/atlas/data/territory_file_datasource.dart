import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/gunzip_stub.dart'
    if (dart.library.io) 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/gunzip_io.dart';

/// L'arbre des territoires, lu dans le fichier statique du backend : plus de
/// requête GraphQL pour lui. Le serveur ne sert plus que les voyages.
class TerritoryFileDatasource {
  TerritoryFileDatasource(this.url, {http.Client? client})
    : _client = client ?? http.Client();

  final Uri url;
  final http.Client _client;

  Future<TerritoryAtlas> territoryAtlas() async {
    final response = await _client
        .get(url)
        // Quelques mégaoctets, une fois par lancement : rien n'attend dessus
        // que l'Atlas lui-même.
        .timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'territoires : HTTP ${response.statusCode}',
        url,
      );
    }
    var bytes = response.bodyBytes;
    // Encore en gzip (1f 8b) : servi compressé sans `Content-Encoding`.
    if (bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
      bytes = gunzip(Uint8List.fromList(bytes));
    }
    return decodeTerritoryFile(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );
  }
}
