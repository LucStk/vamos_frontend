import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:tile_analysis/src/elevation/elevation_encoding.dart';

/// Les altitudes d'une tuile, une par pixel, ligne après ligne (y vers le
/// sud).
class ElevationGrid {
  ElevationGrid(this.width, this.height, this.heights)
    : assert(heights.length == width * height);

  final int width;
  final int height;
  final Float32List heights;

  double _at(int x, int y) =>
      heights[y.clamp(0, height - 1) * width + x.clamp(0, width - 1)];

  /// L'altitude au point ([px], [py]) de la tuile, en pixels depuis son coin
  /// nord-ouest (0 à [width]). Interpolée entre les quatre pixels voisins ;
  /// au bord, le pixel du bord est prolongé.
  double sample(double px, double py) {
    // Le centre du pixel i est en i + 0,5.
    final x = px - 0.5;
    final y = py - 0.5;
    final x0 = x.floor();
    final y0 = y.floor();
    final fx = x - x0;
    final fy = y - y0;
    final top = _at(x0, y0) * (1 - fx) + _at(x0 + 1, y0) * fx;
    final bottom = _at(x0, y0 + 1) * (1 - fx) + _at(x0 + 1, y0 + 1) * fx;
    return top * (1 - fy) + bottom * fy;
  }
}

/// Décode une tuile d'élévation (PNG, ou tout format que lit `image`). Null
/// si les octets ne sont pas une image.
ElevationGrid? decodeElevationGrid(
  Uint8List bytes,
  ElevationEncoding encoding,
) {
  final image = img.decodeImage(bytes);
  if (image == null) return null;
  final w = image.width;
  final h = image.height;
  final heights = Float32List(w * h);
  var i = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = image.getPixel(x, y);
      heights[i++] = encoding.decode(p.r.toInt(), p.g.toInt(), p.b.toInt());
    }
  }
  return ElevationGrid(w, h, heights);
}
