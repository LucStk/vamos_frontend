// `Path` nommément et non tout `dart:ui` : celui-ci a un `TextStyle` distinct
// de celui de Flutter, et les importer tous les deux rendrait le nom ambigu.
import 'dart:ui' show Path;

import 'package:flutter/foundation.dart';
// `Path` est masqué : latlong2 en a un (générique, pour lisser une trace), et
// Dart donne la priorité à un paquet sur `dart:ui`, donc sans ça c'est le sien
// qui gagne — en silence, d'où un `Path<LatLng>` qui ne sait rien dessiner.
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/atlas/providers/atlas_providers.dart';
import 'package:vamos_cartographie/map/objects/trip/style/trip_palette.dart';

/// La planche projetée : où elle tombe dans la boîte, et le chemin de chaque
/// territoire.
///
/// Calculée une fois par (planche, taille), pas à chaque image : la projection
/// est fixe — la carte de l'Atlas n'a pas de caméra — donc rien ne bouge entre
/// deux changements de cadre. C'est aussi elle qui répond au doigt : le
/// test est fait sur les chemins déjà projetés, par `Path.contains`, sans
/// repasser par la géométrie.
final class PlateGeometry {
  PlateGeometry._(this.rect, this._projection, this.frame, this.children);

  factory PlateGeometry.of(AtlasPlate plate, Size box) {
    final projection = PlateProjection.fit(plate.frame.bounds);
    final rect = _fit(box, projection.aspect);
    Offset at(LatLng point) => _project(rect, projection, point);

    return PlateGeometry._(
      rect,
      projection,
      _outline(plate.frame.outline, at),
      {
        // Un territoire sans contour (le monde) n'entre pas dans la table :
        // le `?` écarte l'entrée au lieu d'y mettre un chemin vide.
        for (final child in plate.children)
          child.id: ?_outline(child.outline, at),
      },
    );
  }

  static Offset _project(
    Rect rect,
    PlateProjection projection,
    LatLng point,
  ) {
    final (:fx, :fy) = projection.project(point);
    return Offset(rect.left + fx * rect.width, rect.top + fy * rect.height);
  }

  /// La plus grande boîte de cet allongement, centrée : la planche remplit sa
  /// place sans déformer les formes.
  static Rect _fit(Size box, double aspect) {
    var width = box.width;
    var height = width / aspect;
    if (height > box.height) {
      height = box.height;
      width = height * aspect;
    }
    return Rect.fromLTWH(
      (box.width - width) / 2,
      (box.height - height) / 2,
      width,
      height,
    );
  }

  static Path? _outline(
    List<List<LatLng>>? rings,
    Offset Function(LatLng) at,
  ) {
    if (rings == null || rings.isEmpty) return null;
    final path = Path();
    for (final ring in rings) {
      if (ring.length < 3) continue;
      path.addPolygon([for (final point in ring) at(point)], true);
    }
    return path;
  }

  final Rect rect;
  final PlateProjection _projection;

  /// L'aplat de fond : le cadre lui-même. `null` pour le monde, dont les
  /// continents couvrent déjà la planche.
  final Path? frame;

  /// Les territoires qu'on peut toucher, par identifiant.
  final Map<TerritoryId, Path> children;

  /// Le territoire sous le doigt, ou `null` (la mer, ou hors de la planche).
  TerritoryId? hit(Offset point) {
    for (final entry in children.entries) {
      if (entry.value.contains(point)) return entry.key;
    }
    return null;
  }

  /// Le tracé d'un voyage, découpé par le serveur sur le territoire. Plusieurs
  /// morceaux si le voyage sort du territoire et y revient.
  Path trace(List<List<LatLng>> preview) {
    final path = Path();
    for (final part in preview) {
      if (part.length < 2) continue;
      final points = [for (final point in part) _at(point)];
      path.moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path;
  }

  /// Où poser le numéro d'un voyage : au milieu de son plus long morceau.
  Offset? label(List<List<LatLng>> preview) {
    var longest = const <LatLng>[];
    for (final part in preview) {
      if (part.length > longest.length) longest = part;
    }
    if (longest.isEmpty) return null;
    return _at(longest[longest.length ~/ 2]);
  }

  Offset _at(LatLng point) => _project(rect, _projection, point);
}

/// Dessine la planche : l'aplat du cadre, les contours de ses territoires, les
/// tracés des voyages visibles en bas.
///
/// **Le cadre est peint en aplat et ses enfants seulement au trait.** Chaque
/// contour est simplifié pour lui-même côté serveur, ce qui désaligne les
/// frontières partagées ; des enfants remplis laisseraient voir des
/// craquelures entre voisins. Avec un aplat dessous, il n'y a rien à voir au
/// travers. Seul un territoire sélectionné est rempli, et sa teinte couvre
/// l'écart.
class PlatePainter extends CustomPainter {
  PlatePainter({
    required this.geometry,
    required this.selected,
    required this.pending,
    required this.trips,
    required this.colors,
  });

  final PlateGeometry geometry;

  /// Sélection validée (le doigt est levé).
  final Set<TerritoryId> selected;

  /// Sélection en cours de tracé, tant que le doigt n'est pas levé.
  final Set<TerritoryId> pending;

  final List<AtlasTripRow> trips;
  final PlateColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (geometry.frame case final frame?) {
      canvas.drawPath(frame, Paint()..color = colors.land);
    }

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colors.border;
    final chosen = Paint()..color = colors.chosen;
    final marked = Paint()..color = colors.pending;

    // Le monde n'a pas d'aplat de cadre : ce sont ses continents qui se
    // peignent eux-mêmes, sinon la planche serait vide.
    final fillChildren = geometry.frame == null
        ? (Paint()..color = colors.land)
        : null;

    for (final entry in geometry.children.entries) {
      if (fillChildren != null) {
        canvas.drawPath(entry.value, fillChildren);
      }
      if (pending.contains(entry.key)) {
        canvas.drawPath(entry.value, marked);
      } else if (selected.contains(entry.key)) {
        canvas.drawPath(entry.value, chosen);
      }
      canvas.drawPath(entry.value, border);
    }

    for (final row in trips) {
      _trace(canvas, row);
    }
  }

  void _trace(Canvas canvas, AtlasTripRow row) {
    final color = tripColor(row.trip.id);
    final path = geometry.trace(row.trip.preview);
    // Un liseré clair sous le tracé : il reste lisible sur un aplat comme sur
    // une sélection teintée.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = colors.halo,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = color,
    );

    if (geometry.label(row.trip.preview) case final at?) {
      _number(canvas, at, row.index + 1, color);
    }
  }

  /// Le numéro de légende, le même que sur la carte résumé : dix couleurs ne
  /// distinguent pas huit tracés à coup sûr.
  void _number(Canvas canvas, Offset at, int number, Color color) {
    final text = TextPainter(
      text: TextSpan(
        text: '$number',
        style: TextStyle(
          color: colors.halo,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    canvas.drawCircle(at, 9, Paint()..color = color);
    text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
  }

  @override
  bool shouldRepaint(PlatePainter old) =>
      old.geometry != geometry ||
      old.colors != colors ||
      !setEquals(old.selected, selected) ||
      !setEquals(old.pending, pending) ||
      !listEquals(old.trips, trips);
}

/// Les couleurs de la planche, prises du thème une fois par image.
final class PlateColors {
  const PlateColors({
    required this.land,
    required this.border,
    required this.chosen,
    required this.pending,
    required this.halo,
  });

  factory PlateColors.of(ColorScheme scheme) => PlateColors(
    land: scheme.surfaceContainerHighest,
    border: scheme.outlineVariant,
    chosen: scheme.primaryContainer,
    pending: scheme.primary.withValues(alpha: 0.35),
    halo: scheme.surface,
  );

  final Color land;
  final Color border;
  final Color chosen;
  final Color pending;
  final Color halo;

  @override
  bool operator ==(Object other) =>
      other is PlateColors &&
      other.land == land &&
      other.border == border &&
      other.chosen == chosen &&
      other.pending == pending &&
      other.halo == halo;

  @override
  int get hashCode => Object.hash(land, border, chosen, pending, halo);
}
