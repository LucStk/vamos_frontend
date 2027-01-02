import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/network/reconnection.dart';
import 'package:vamos_cartographie/core/network/network_tiles_config.dart';
import 'package:vamos_cartographie/screens/map/layers/map_style_provider.dart';

part 'network_tiles_provider.g.dart';

/// L'archive des réseaux (source `reseaux` des styles) : les véloroutes, rails,
/// ferries et bus d'Europe. `null` si elle n'est pas publiée ou injoignable : la
/// carte se contente alors des véloroutes et des rails d'OpenFreeMap.
@Riverpod(keepAlive: true)
Future<vt.VectorTileProvider?> networkTiles(Ref ref) async {
  final manifest = NetworkTilesConfig.url;
  try {
    final response = await http
        .get(manifest)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return null;
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final archive = await vt.PmTilesVectorTileProvider.open(
      manifest.resolve(json['archive'] as String).toString(),
    );
    ref.onDispose(archive.dispose);
    return archive;
  } catch (e) {
    debugPrint('Archive des réseaux : $e');
    // Redemandée au prochain retour en ligne.
    if (ref.mounted) ref.watch(reconnectionsProvider);
    return null;
  }
}

/// Les sources de tuiles du fond choisi, avec l'archive des réseaux. La même
/// instance tant que rien ne change : la carte recharge tout sinon.
@riverpod
vt.TileProviders? tileProvidersWithNetworks(Ref ref) {
  final style = ref.watch(mapStyleProvider).value;
  final networks = ref.watch(networkTilesProvider).value;
  if (style == null || networks == null) return null;
  return vt.TileProviders({
    ...style.providers.providers,
    'reseaux': networks,
  }, promoteIds: style.providers.promoteIds);
}
