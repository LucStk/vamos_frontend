import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/route_source.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Un morceau d'un calque composé : un calque, parcouru dans son sens ou à
/// rebours, entier ou entre deux raccords au milieu de lui.
final class CompositionPiece {
  const CompositionPiece(
    this.layer, {
    this.reversed = false,
    this.entry,
    this.exit,
  });

  final Id<StoredSketch> layer;

  /// Le calque est parcouru de sa fin à son début.
  final bool reversed;

  /// Le raccord où l'on y entre, au milieu de lui ; null : à son début.
  final LatLng? entry;

  /// Le raccord où on le quitte pour le suivant ; null : à sa fin.
  final LatLng? exit;

  CompositionPiece withExit(LatLng exit) =>
      CompositionPiece(layer, reversed: reversed, entry: entry, exit: exit);

  Map<String, Object?> toJson() => {
    'layer': layer.value,
    'reversed': reversed,
    if (entry case final p?) 'entry': {'lng': p.longitude, 'lat': p.latitude},
    if (exit case final p?) 'exit': {'lng': p.longitude, 'lat': p.latitude},
  };

  static CompositionPiece fromJson(Object? raw) {
    if (raw is! Map ||
        raw['layer'] is! String ||
        (raw['reversed'] != null && raw['reversed'] is! bool)) {
      throw const FormatException('morceau de composition illisible');
    }
    return CompositionPiece(
      Id<StoredSketch>(raw['layer'] as String),
      reversed: raw['reversed'] as bool? ?? false,
      entry: _point(raw['entry']),
      exit: _point(raw['exit']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CompositionPiece &&
      other.layer == layer &&
      other.reversed == reversed &&
      other.entry == entry &&
      other.exit == exit;

  @override
  int get hashCode => Object.hash(layer, reversed, entry, exit);
}

LatLng? _point(Object? raw) {
  if (raw == null) return null;
  if (raw is Map && raw['lat'] is num && raw['lng'] is num) {
    return LatLng(
      (raw['lat'] as num).toDouble(),
      (raw['lng'] as num).toDouble(),
    );
  }
  throw const FormatException('raccord de composition illisible');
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

/// Les morceaux qui mettent [layers] à la suite, dans cet ordre, chacun
/// dans le sens qui le fait toucher ses voisins. Deux voisins se touchent
/// bout à bout (à [toleranceM] mètres près), ou à un raccord au milieu de
/// l'un d'eux : le suivant part du milieu du précédent (qui prend un
/// [CompositionPiece.exit]), ou le précédent finit au milieu du suivant (qui
/// prend un [CompositionPiece.entry]). Rien n'est inventé entre eux. Null
/// s'ils ne se suivent pas.
///
/// [lineOf] : la ligne de chaque calque. Null pour un calque introuvable :
/// il ne se compose pas.
List<CompositionPiece>? chained(
  List<Id<StoredSketch>> layers,
  List<LatLng>? Function(Id<StoredSketch> layer) lineOf, {
  double toleranceM = 30,
}) {
  if (layers.length < 2) return null;
  final lines = [for (final l in layers) lineOf(l)];
  if (lines.any((l) => l == null || l.length < 2)) return null;
  const distance = Distance();
  bool near(LatLng a, LatLng b) => distance(a, b) <= toleranceM;
  List<LatLng> oriented(int i, bool reversed) =>
      reversed ? lines[i]!.reversed.toList() : lines[i]!;

  // Le morceau i, dans ce sens, où l'on est entré en [entry] (null : à son
  // début), et ceux qui le suivent ; null si on ne va pas plus loin.
  List<CompositionPiece>? from(int i, bool reversed, LatLng? entry) {
    final piece = CompositionPiece(layers[i], reversed: reversed, entry: entry);
    if (i == layers.length - 1) return [piece];
    final line = oriented(i, reversed);
    final last = line.length - 1;
    final at = entry == null ? 0.0 : junctionOn(line, entry)?.position ?? 0.0;
    for (final next in [false, true]) {
      if (!near(line.last, oriented(i + 1, next).first)) continue;
      if (from(i + 1, next, null) case final rest?) return [piece, ...rest];
    }
    for (final next in [false, true]) {
      final b = junctionOn(line, oriented(i + 1, next).first);
      if (b == null || b.position <= at + 1e-9 || b.position >= last - 1e-9) {
        continue;
      }
      if (from(i + 1, next, null) case final rest?) {
        return [piece.withExit(b.point), ...rest];
      }
    }
    for (final next in [false, true]) {
      final ahead = oriented(i + 1, next);
      final j = junctionOn(ahead, line.last);
      if (j == null ||
          j.position <= 1e-9 ||
          j.position >= ahead.length - 1 - 1e-9) {
        continue;
      }
      if (from(i + 1, next, j.point) case final rest?) return [piece, ...rest];
    }
    return null;
  }

  for (final reversed in [false, true]) {
    if (from(0, reversed, null) case final found?) return found;
  }
  return null;
}

/// Comme [chained], mais dans l'ordre où les calques se suivent vraiment,
/// quel que soit celui où on les a choisis : l'ordre donné d'abord, puis
/// chacun des autres. Null si aucun ordre ne les met à la suite.
List<CompositionPiece>? chainedInAnyOrder(
  List<Id<StoredSketch>> layers,
  List<LatLng>? Function(Id<StoredSketch> layer) lineOf, {
  double toleranceM = 30,
}) {
  final direct = chained(layers, lineOf, toleranceM: toleranceM);
  if (direct != null || layers.length > _maxReordered) return direct;
  for (final order in _orders(layers)) {
    final found = chained(order, lineOf, toleranceM: toleranceM);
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
