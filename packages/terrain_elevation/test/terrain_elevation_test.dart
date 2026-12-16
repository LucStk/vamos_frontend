import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:latlong2/latlong.dart';
import 'package:sketch_matching/sketch_matching.dart';
import 'package:terrain_elevation/terrain_elevation.dart';
import 'package:test/test.dart';

/// Une tuile Terrarium dont l'altitude ne dépend que de la colonne :
/// [west] m au bord ouest, + [perPixel] m par pixel vers l'est.
Uint8List terrariumTile({double west = 100, double perPixel = 1}) {
  final image = img.Image(width: 256, height: 256);
  for (var y = 0; y < 256; y++) {
    for (var x = 0; x < 256; x++) {
      final h = west + perPixel * (x + 0.5) + 32768;
      final r = h ~/ 256;
      final g = (h - r * 256).floor();
      final b = ((h - r * 256 - g) * 256).round().clamp(0, 255);
      image.setPixelRgb(x, y, r, g, b);
    }
  }
  return img.encodePng(image);
}

void main() {
  group('ElevationEncoding', () {
    test('Terrarium', () {
      expect(ElevationEncoding.terrarium.decode(128, 0, 0), 0);
      expect(ElevationEncoding.terrarium.decode(131, 232, 128), 1000.5);
    });

    test('Terrain-RGB', () {
      expect(ElevationEncoding.terrainRgb.decode(1, 134, 160), 0);
      expect(
        ElevationEncoding.terrainRgb.decode(1, 173, 176),
        closeTo(1000, 1e-9),
      );
    });

    test('parse', () {
      expect(ElevationEncoding.parse('Terrarium'), ElevationEncoding.terrarium);
      expect(
        ElevationEncoding.parse('terrain-rgb'),
        ElevationEncoding.terrainRgb,
      );
      expect(ElevationEncoding.parse('autre'), isNull);
    });
  });

  test('ElevationGrid.sample interpole entre les pixels', () {
    final grid = decodeElevationGrid(
      terrariumTile(),
      ElevationEncoding.terrarium,
    )!;
    expect(grid.width, 256);
    expect(grid.sample(10.5, 3), closeTo(110.5, 0.01));
    expect(grid.sample(11, 3), closeTo(111, 0.01));
    // Au bord, le pixel du bord est prolongé.
    expect(grid.sample(256, 3), closeTo(355.5, 0.01));
  });

  test('resampleByDistance : un point tous les pas, la fin comprise', () {
    final line = [const LatLng(45, 5), const LatLng(45, 5.01)]; // ~787 m
    final samples = resampleByDistance(line, 100);
    expect(samples.length, 9);
    expect(samples[1].distanceM, 100);
    expect(samples.last.point, line.last);
    expect(samples.last.distanceM, closeTo(787, 2));
  });

  group('elevationProfileOf', () {
    final line = [const LatLng(45, 5), const LatLng(45, 5.05)]; // ~3,9 km

    test('une montée régulière', () {
      final p = elevationProfileOf(
        line,
        (q) => (q.longitude - 5) / 0.05 * 300,
      )!;
      expect(p.ascentM, closeTo(300, 25));
      expect(p.descentM, 0);
      expect(p.lengthM, closeTo(3935, 10));
      expect(p.coverage, 1);
    });

    test('le bruit ne gonfle pas le dénivelé', () {
      final random = math.Random(1);
      final p = elevationProfileOf(
        line,
        (_) => 500 + (random.nextDouble() - 0.5) * 6,
      )!;
      expect(p.ascentM, lessThan(10));
      expect(p.descentM, lessThan(10));
    });

    test('une bosse : autant de montée que de descente', () {
      final p = elevationProfileOf(
        line,
        (q) => 200 + 80 * math.sin((q.longitude - 5) / 0.05 * math.pi),
      )!;
      expect(p.ascentM, closeTo(80, 8));
      expect(p.descentM, closeTo(80, 8));
      expect(p.maxElevationM, closeTo(280, 5));
    });

    test('les trous sont comblés, rien de connu donne null', () {
      final p = elevationProfileOf(
        line,
        (q) => q.longitude < 5.02 ? 100 : double.nan,
      )!;
      expect(p.coverage, closeTo(0.4, 0.05));
      expect(p.elevationsM.every((h) => h == 100), isTrue);
      expect(elevationProfileOf(line, (_) => double.nan), isNull);
    });
  });

  test('runElevationJob lit les tuiles', () {
    const z = 13;
    // Un trajet d'ouest en est au milieu d'une tuile.
    final t = tileOf(const LatLng(45.2, 5.7), z);
    final a = tilePointToLatLng(t, 20, 128, 256);
    final b = tilePointToLatLng(t, 236, 128, 256);
    final result = runElevationJob(
      ElevationJob(
        points: [a, b],
        zoom: z,
        tiles: {t: terrariumTile(west: 100, perPixel: 1)},
      ),
    )!;
    // De ~120 m à ~336 m, lissage compris.
    expect(result.ascentM, closeTo(216, 12));
    expect(result.descentM, 0);
    expect(result.coverage, 1);
  });

  test('elevationZoomFor descend pour un long trajet', () {
    final short = [const LatLng(45, 5), const LatLng(45.02, 5.02)];
    final long = [const LatLng(43, -1), const LatLng(49, 7)];
    expect(elevationZoomFor(short), 13);
    final z = elevationZoomFor(long);
    expect(z, lessThan(13));
    expect(elevationTilesFor(long, z).length, lessThanOrEqualTo(64));
  });
}
