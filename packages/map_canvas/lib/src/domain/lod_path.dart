import 'dart:math' as math;
import 'dart:ui';

/// Construit les sommets dessinés d'une polyligne à partir des sommets
/// gardés.
///
/// [points] : tous les sommets, en unités monde. [kept] : les indices des
/// sommets à relier, dans l'ordre, le premier et le dernier toujours inclus.
/// Le constructeur peut regarder les sommets écartés (par exemple pour ne
/// pas arrondir un angle plus que la géométrie d'origine ne le permet).
/// [tolerance] : l'écart permis, en unités monde, pour aplatir une courbe.
///
/// Il renvoie une suite de points reliés par des segments droits : une
/// courbe y est déjà aplatie. Le pointillé se calcule alors sur ces points,
/// sans découper de `Path`.
typedef PolylineBuilder =
    List<Offset> Function(
      List<Offset> points,
      List<int> kept,
      double tolerance,
    );

/// Un niveau de détail : ses polylignes, et le `Path` qui les relie.
final class LodLevel {
  LodLevel(this.lines) : path = _pathOf(lines);

  /// Les polylignes dessinées, en unités monde, courbes aplaties.
  final List<List<Offset>> lines;

  final Path path;

  static Path _pathOf(List<List<Offset>> lines) {
    final path = Path();
    for (final line in lines) {
      if (line.isEmpty) continue;
      path.moveTo(line.first.dx, line.first.dy);
      for (final p in line.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path;
  }
}

/// Le tracé d'une polyligne à plusieurs niveaux de détail.
///
/// Une géométrie routière a un sommet tous les quelques mètres : au zoom 10,
/// des dizaines tombent dans le même pixel, et chacun coûte à la
/// tessellation, à chaque frame du pan (le moteur rejoue l'image sous la
/// nouvelle matrice). Ici, la polyligne est simplifiée (Douglas-Peucker)
/// pour chaque palier de zoom entier, à moins d'un demi-pixel d'écart, et le
/// résultat est gardé : il ne se recalcule qu'au premier passage par un
/// palier.
///
/// Les items décrivent toujours leurs formes avec un `Path` : [polylines]
/// renvoie le tracé complet et lui attache ses niveaux de détail. La passe
/// dépendante du zoom les retrouve avec [of] et dessine celui du zoom
/// courant ; tout autre usage voit le tracé complet, sans rien changer.
final class LodPath {
  LodPath._(this._lines, this._build);

  /// Le tracé complet des [lines], avec ses niveaux de détail attachés.
  static Path polylines(
    List<List<Offset>> lines, {
    PolylineBuilder build = straightPolyline,
  }) {
    final lod = LodPath._(lines, build);
    final full = lod._compose(null).path;
    _attached[full] = lod;
    return full;
  }

  /// Les niveaux de détail de [path], s'il vient de [polylines].
  static LodPath? of(Path path) => _attached[path];

  static final _attached = Expando<LodPath>('LodPath');

  /// Écart maximal toléré, en pixels écran, au zoom entier du palier. Entre
  /// deux paliers, le pixel rétrécit jusqu'à moitié : l'écart réel reste
  /// sous le demi-pixel.
  static const tolerancePx = 0.25;

  final List<List<Offset>> _lines;
  final PolylineBuilder _build;
  final _byLevel = <int, LodLevel>{};

  /// Le niveau de détail pour l'échelle monde → écran [zoomScale].
  LodLevel at(double zoomScale) {
    final level = (math.log(zoomScale) / math.ln2).floor();
    return _byLevel[level] ??= _compose(
      tolerancePx / math.pow(2, level).toDouble(),
    );
  }

  /// Le tracé complet garde tous les sommets, et aplatit ses courbes comme
  /// au zoom 22 : plus fin que tout ce que la carte affiche.
  static final _fullTolerance = tolerancePx / math.pow(2, 22).toDouble();

  /// [tolerance] en unités monde ; null : tous les sommets.
  LodLevel _compose(double? tolerance) => LodLevel([
    for (final line in _lines)
      if (line.isNotEmpty)
        _build(
          line,
          tolerance == null
              ? List<int>.generate(line.length, (i) => i)
              : simplifiedIndices(line, tolerance),
          tolerance ?? _fullTolerance,
        ),
  ]);
}

/// Les sommets gardés, reliés par des segments droits.
List<Offset> straightPolyline(
  List<Offset> points,
  List<int> kept,
  double tolerance,
) => [for (final i in kept) points[i]];

/// Indices des sommets gardés par Douglas-Peucker : aucun sommet écarté
/// n'est à plus de [tolerance] du tracé simplifié. Le premier et le dernier
/// sont toujours gardés. Itératif : pas de récursion sur une longue trace.
List<int> simplifiedIndices(List<Offset> points, double tolerance) {
  final n = points.length;
  if (n <= 2) return List<int>.generate(n, (i) => i);

  final keep = List<bool>.filled(n, false)
    ..[0] = true
    ..[n - 1] = true;
  final tol2 = tolerance * tolerance;
  final stack = <int>[0, n - 1];

  while (stack.isNotEmpty) {
    final last = stack.removeLast();
    final first = stack.removeLast();
    if (last - first < 2) continue;

    var farthest = -1;
    var max2 = tol2;
    for (var i = first + 1; i < last; i++) {
      final d2 = _distanceToSegmentSquared(
        points[i],
        points[first],
        points[last],
      );
      if (d2 > max2) {
        max2 = d2;
        farthest = i;
      }
    }
    if (farthest < 0) continue;
    keep[farthest] = true;
    stack
      ..add(first)
      ..add(farthest)
      ..add(farthest)
      ..add(last);
  }

  return [
    for (var i = 0; i < n; i++)
      if (keep[i]) i,
  ];
}

double _distanceToSegmentSquared(Offset p, Offset a, Offset b) {
  final ab = b - a;
  final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
  if (len2 == 0) return (p - a).distanceSquared;
  final ap = p - a;
  final t = ((ap.dx * ab.dx + ap.dy * ab.dy) / len2).clamp(0.0, 1.0);
  return (p - (a + ab * t)).distanceSquared;
}

/// Regroupe des segments en polylignes : un segment qui part de la fin du
/// précédent le prolonge, sinon il en commence une nouvelle.
List<List<Offset>> polylineRuns(Iterable<(Offset, Offset)> segments) {
  final runs = <List<Offset>>[];
  for (final (a, b) in segments) {
    if (runs.isEmpty || runs.last.last != a) runs.add([a]);
    if (b != runs.last.last) runs.last.add(b);
  }
  return runs;
}
