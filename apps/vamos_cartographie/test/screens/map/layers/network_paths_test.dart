import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:flutter_test/flutter_test.dart';
import 'package:vamos_cartographie/screens/map/layers/network_paths.dart';

/// Une carte où n'est dessinée qu'une ligne verticale, à [x].
class _Tiles extends Fake implements vt.VectorTileLayerController {
  _Tiles(this.x);

  final double x;

  @override
  List<vt.RenderedFeature> queryRenderedFeaturesInRect(
    Rect rect, {
    Iterable<String>? layerIds,
  }) => [
    if (rect.left <= x && x <= rect.right && layerIds!.contains('bike-network'))
      const vt.RenderedFeature(
        layerId: 'bike-network',
        source: 'reseaux',
        sourceLayer: 'velo',
        id: null,
        properties: {},
        geometryType: 'LineString',
      ),
  ];
}

void main() {
  test('le point trouvé est sur la ligne, pas sous le doigt', () {
    for (final x in [100.0, 101.0, 95.0, 111.0, 89.0]) {
      final at = drawnPathNear(_Tiles(x), const Offset(100, 50), const [
        'bike-network',
      ]);
      expect(at!.dx, closeTo(x, 2), reason: 'ligne à $x');
      expect(at.dy, closeTo(50, 12));
    }
  });

  test('rien de trop loin, ni des autres couches', () {
    const finger = Offset(100, 50);
    expect(drawnPathNear(_Tiles(120), finger, itineraryLayerIds), isNull);
    expect(drawnPathNear(_Tiles(100), finger, plainPathLayerIds), isNull);
  });

  test('chaque style a les couches qu\'on peut toucher', () {
    for (final style in ['vamos', 'night', 'satellite']) {
      final json =
          jsonDecode(File('assets/map/styles/$style.json').readAsStringSync())
              as Map<String, dynamic>;
      final ids = [for (final l in json['layers'] as List) (l as Map)['id']];
      expect(
        ids,
        containsAll([...itineraryLayerIds, ...plainPathLayerIds]),
        reason: style,
      );
    }
  });
}
