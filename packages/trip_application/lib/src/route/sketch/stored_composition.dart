import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Un morceau d'un calque composé : un calque, parcouru dans son sens ou à
/// rebours.
final class CompositionPiece {
  const CompositionPiece(this.layer, {this.reversed = false});

  final Id<StoredSketch> layer;

  /// Le calque est parcouru de sa fin à son début.
  final bool reversed;

  Map<String, Object?> toJson() => {'layer': layer.value, 'reversed': reversed};

  static CompositionPiece fromJson(Object? raw) {
    if (raw is! Map ||
        raw['layer'] is! String ||
        (raw['reversed'] != null && raw['reversed'] is! bool)) {
      throw const FormatException('morceau de composition illisible');
    }
    return CompositionPiece(
      Id<StoredSketch>(raw['layer'] as String),
      reversed: raw['reversed'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CompositionPiece &&
      other.layer == layer &&
      other.reversed == reversed;

  @override
  int get hashCode => Object.hash(layer, reversed);
}

/// Un calque composé : des calques mis bout à bout, sans copie de leur
/// géométrie. Retoucher un calque change toutes les compositions qui
/// l'utilisent.
final class StoredComposition {
  const StoredComposition({
    required this.id,
    required this.pieces,
    required this.updatedAt,
    this.title,
    this.followed = false,
  });

  final Id<StoredComposition> id;

  /// L'itinéraire suivi du voyage : la route effectuée avance sur lui.
  final bool followed;
  final String? title;
  final List<CompositionPiece> pieces;
  final DateTime updatedAt;

  /// Utilise le calque [layer].
  bool uses(Id<StoredSketch> layer) => pieces.any((p) => p.layer == layer);
}

/// Les morceaux qui mettent [layers] bout à bout, dans cet ordre, chacun dans
/// le sens qui fait se toucher ses bouts et ceux de ses voisins. Null s'ils
/// ne se suivent pas : deux voisins dont aucun bout n'est à moins de
/// [toleranceM] mètres de l'autre.
///
/// [endsOf] : le début et la fin de chaque calque. Null pour un calque
/// introuvable : il ne se compose pas.
List<CompositionPiece>? chained(
  List<Id<StoredSketch>> layers,
  ({LatLng start, LatLng end})? Function(Id<StoredSketch> layer) endsOf, {
  double toleranceM = 30,
}) {
  if (layers.length < 2) return null;
  final ends = [for (final l in layers) endsOf(l)];
  if (ends.contains(null)) return null;
  const distance = Distance();
  bool near(LatLng a, LatLng b) => distance(a, b) <= toleranceM;

  // Le sens du premier se lit sur le second : le bout qui le touche est sa
  // fin. Ensuite, chaque calque part du bout où le précédent s'arrête.
  final first = ends[0]!;
  final second = ends[1]!;
  bool touchesSecond(LatLng p) => near(p, second.start) || near(p, second.end);
  final bool firstReversed;
  if (touchesSecond(first.end)) {
    firstReversed = false;
  } else if (touchesSecond(first.start)) {
    firstReversed = true;
  } else {
    return null;
  }
  final pieces = [CompositionPiece(layers[0], reversed: firstReversed)];
  var at = firstReversed ? first.start : first.end;
  for (var i = 1; i < layers.length; i++) {
    final e = ends[i]!;
    if (near(at, e.start)) {
      pieces.add(CompositionPiece(layers[i]));
      at = e.end;
    } else if (near(at, e.end)) {
      pieces.add(CompositionPiece(layers[i], reversed: true));
      at = e.start;
    } else {
      return null;
    }
  }
  return pieces;
}

/// Comme [chained], mais dans l'ordre où les calques se suivent vraiment,
/// quel que soit celui où on les a choisis : l'ordre donné d'abord, puis
/// chacun des autres. Null si aucun ordre ne les met bout à bout.
List<CompositionPiece>? chainedInAnyOrder(
  List<Id<StoredSketch>> layers,
  ({LatLng start, LatLng end})? Function(Id<StoredSketch> layer) endsOf, {
  double toleranceM = 30,
}) {
  final direct = chained(layers, endsOf, toleranceM: toleranceM);
  if (direct != null || layers.length > _maxReordered) return direct;
  for (final order in _orders(layers)) {
    final found = chained(order, endsOf, toleranceM: toleranceM);
    if (found != null) return found;
  }
  return null;
}

/// Au-delà, essayer tous les ordres coûterait trop : on garde celui donné.
const _maxReordered = 7;

Iterable<List<T>> _orders<T>(List<T> items) sync* {
  if (items.length <= 1) {
    yield items;
    return;
  }
  for (var i = 0; i < items.length; i++) {
    final rest = [...items]..removeAt(i);
    for (final tail in _orders(rest)) {
      yield [items[i], ...tail];
    }
  }
}
