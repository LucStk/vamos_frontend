// `Path` nommément et non tout `dart:ui` : celui-ci a un `TextStyle` distinct
// de celui de Flutter, et les importer tous les deux rendrait le nom ambigu.
import 'dart:ui' show Path;

import 'package:domain_core/domain_core.dart' show WorldOffset;
import 'package:flutter/foundation.dart';
// `Path` est masqué : latlong2 en a un (générique, pour lisser une trace), et
// Dart donne la priorité à un paquet sur `dart:ui`, donc sans ça c'est le sien
// qui gagne — en silence, d'où un `Path<LatLng>` qui ne sait rien dessiner.
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/atlas/providers/atlas_providers.dart';
import 'package:vamos_cartographie/map/camera/flutter_map_camera.dart';
import 'package:vamos_cartographie/map/objects/trip/style/trip_palette.dart';

/// Un enfant du cadre, projeté : sa forme et sa teinte.
///
/// La teinte vient du serveur, seul à savoir qui touche qui — voir
/// `territory/coloring.py`. `null` quand il n'en a pas reçu.
typedef PlateChild = ({Path shape, int? color});

/// La planche projetée dans le repère **monde** de la caméra.
///
/// C'est la projection fixe de flutter_map, prise à son zoom de référence :
/// elle ne dépend donc ni du centre ni du zoom courants, et les contours ne se
/// reprojettent pas quand on déplace ou qu'on pince. C'est le `Transform` de
/// la caméra qui les suit, comme pour la scène de l'Explorer — sans quoi il
/// faudrait refaire neuf cents communes à chaque image.
///
/// Une seule construction par planche, donc. Le test au doigt se fait sur ces
/// mêmes chemins, par `Path.contains`, après avoir ramené le point de l'écran
/// au monde.
final class PlateGeometry {
  PlateGeometry._(this._camera, this.frame, this.children, this.surroundings);

  factory PlateGeometry.of(AtlasPlate plate, FlutterMapCamera camera) {
    Offset at(LatLng point) => camera.latLngToWorldOffset(point).value;

    return PlateGeometry._(
      camera,
      _outline(plate.frame.outline, at),
      {
        // Un territoire sans contour (le monde) n'entre pas dans la table :
        // le `?` écarte l'entrée au lieu d'y mettre un chemin vide.
        for (final child in plate.children)
          if (_outline(child.outline, at) case final shape?)
            child.id: (shape: shape, color: child.colorIndex),
      },
      {
        for (final near in plate.surroundings)
          near.id: ?_outline(near.outline, at),
      },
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

  final FlutterMapCamera _camera;

  /// L'aplat de fond : le cadre lui-même. `null` pour le monde, dont les
  /// continents couvrent déjà la planche.
  final Path? frame;

  /// Les territoires qu'on peut toucher, par identifiant.
  final Map<TerritoryId, PlateChild> children;

  /// Les territoires du même niveau autour du cadre, du plus grand au plus
  /// petit.
  final Map<TerritoryId, Path> surroundings;

  /// Le territoire sous le doigt, ou `null` si c'est la mer.
  ///
  /// Les enfants d'abord : ils sont dans le cadre, donc par-dessus les
  /// voisins, et un voisin qui mord sur le cadre ne doit pas leur voler
  /// l'appui. Un voisin touché devient le cadre à son tour — un déplacement
  /// latéral, là où un enfant descend d'une échelle.
  TerritoryId? hit(Offset world) {
    for (final entry in children.entries) {
      if (entry.value.shape.contains(world)) return entry.key;
    }
    for (final entry in surroundings.entries) {
      if (entry.value.contains(world)) return entry.key;
    }
    return null;
  }

  /// Le tracé d'un voyage, découpé par le serveur sur le territoire. Plusieurs
  /// morceaux si le voyage sort du territoire et y revient.
  Path trace(List<List<LatLng>> preview) {
    final path = Path();
    for (final part in preview) {
      if (part.length < 2) continue;
      final points = [for (final point in part) world(point)];
      path.moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path;
  }

  /// Où poser le numéro d'un voyage : au milieu de son plus long morceau.
  LatLng? label(List<List<LatLng>> preview) {
    var longest = const <LatLng>[];
    for (final part in preview) {
      if (part.length > longest.length) longest = part;
    }
    if (longest.isEmpty) return null;
    return longest[longest.length ~/ 2];
  }

  Offset world(LatLng point) => _camera.latLngToWorldOffset(point).value;
}

/// Dessine la planche par-dessus le fond de carte : les voisins en
/// transparence, l'aplat du cadre, les contours de ses territoires, les tracés
/// des voyages visibles en bas.
///
/// Les voisins restent en transparence bien qu'ils soient touchables : ils ne
/// sont pas le sujet de la planche, et c'est le cadre qui doit se lire.
///
/// **Le cadre est peint en aplat et ses enfants seulement au trait.** Chaque
/// contour est simplifié pour lui-même côté serveur, ce qui désaligne les
/// frontières partagées ; des enfants remplis laisseraient voir des
/// craquelures entre voisins. Avec un aplat dessous, il n'y a rien à voir au
/// travers. Seul un territoire sélectionné est rempli, et sa teinte couvre
/// l'écart.
///
/// Le canvas est dessiné **dans le repère monde**, donc à l'échelle de la
/// caméra : toute épaisseur voulue en pixels d'écran est divisée par
/// [scale] avant d'être posée. Les numéros de légende, eux, ne peuvent pas
/// suivre — un texte agrandi par un `Transform` est flou — et sont peints à
/// part par [PlateLabelsPainter], en pixels d'écran.
class PlatePainter extends CustomPainter {
  PlatePainter({
    required this.geometry,
    required this.selected,
    required this.pending,
    required this.trips,
    required this.colors,
    required this.scale,
  }) : super(repaint: scale);

  final PlateGeometry geometry;

  /// Sélection validée (le doigt est levé).
  final Set<TerritoryId> selected;

  /// Sélection en cours de tracé, tant que le doigt n'est pas levé.
  final Set<TerritoryId> pending;

  final List<AtlasTripRow> trips;
  final PlateColors colors;

  /// Pixels d'écran par unité du repère monde.
  final ValueListenable<double> scale;

  @override
  void paint(Canvas canvas, Size size) {
    final zoom = scale.value;
    if (zoom <= 0) return;
    double px(double screen) => screen / zoom;

    // Les voisins d'abord, sous tout le reste : ils situent le cadre sans
    // jamais lui disputer la lecture.
    final around = Paint()..color = colors.surrounding;
    final aroundBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = px(1)
      ..color = colors.surroundingBorder;
    for (final path in geometry.surroundings.values) {
      canvas.drawPath(path, around);
      canvas.drawPath(path, aroundBorder);
    }

    if (geometry.frame case final frame?) {
      canvas.drawPath(frame, Paint()..color = colors.land);
    }

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = px(1)
      ..color = colors.border;
    final chosen = Paint()..color = colors.chosen;
    final marked = Paint()..color = colors.pending;

    for (final entry in geometry.children.entries) {
      final child = entry.value;
      // Chaque enfant a son aplat pastel, et deux voisins n'ont jamais le
      // même : c'est le serveur qui l'a décidé, seul à savoir qui touche qui.
      // Faute de teinte, l'aplat du cadre — le monde, dont les continents se
      // peignent eux-mêmes, serait sinon vide.
      canvas.drawPath(child.shape, Paint()..color = colors.region(child.color));
      if (pending.contains(entry.key)) {
        canvas.drawPath(child.shape, marked);
      } else if (selected.contains(entry.key)) {
        canvas.drawPath(child.shape, chosen);
      }
      canvas.drawPath(child.shape, border);
    }

    for (final row in trips) {
      _trace(canvas, row, px);
    }
  }

  void _trace(Canvas canvas, AtlasTripRow row, double Function(double) px) {
    final path = geometry.trace(row.trip.preview);
    // Un liseré clair sous le tracé : il reste lisible sur un aplat comme sur
    // une sélection teintée.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = px(5)
        ..strokeCap = StrokeCap.round
        ..color = colors.halo,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = px(2.5)
        ..strokeCap = StrokeCap.round
        ..color = tripColor(row.trip.id),
    );
  }

  @override
  bool shouldRepaint(PlatePainter old) =>
      old.geometry != geometry ||
      old.colors != colors ||
      !setEquals(old.selected, selected) ||
      !setEquals(old.pending, pending) ||
      !listEquals(old.trips, trips);
}

/// Les numéros de légende, en pixels d'écran et non dans le repère monde.
///
/// Les mêmes que sur la carte résumé : dix couleurs ne distinguent pas huit
/// tracés à coup sûr, c'est le numéro qui tranche. Ils ne peuvent pas vivre
/// dans le canvas transformé — un texte et un disque agrandis par la caméra
/// seraient flous et démesurés — donc ils se reprojettent à chaque
/// mouvement. Ils sont au plus une poignée : c'est sans conséquence.
class PlateLabelsPainter extends CustomPainter {
  // `repaint` sur les mouvements de caméra : les numéros sont en pixels
  // d'écran, donc contrairement aux contours ils ne sont pas emportés par le
  // `Transform` — sans ça, ils resteraient collés où ils ont été peints.
  PlateLabelsPainter({
    required this.geometry,
    required this.camera,
    required this.trips,
    required this.colors,
  }) : super(repaint: camera.changes);

  final PlateGeometry geometry;
  final FlutterMapCamera camera;
  final List<AtlasTripRow> trips;
  final PlateColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    for (final row in trips) {
      final at = geometry.label(row.trip.preview);
      if (at == null) continue;
      final screen = camera.worldToScreen(WorldOffset(geometry.world(at)));
      if (!size.contains(screen.value)) continue;
      _number(canvas, screen.value, row.index + 1, tripColor(row.trip.id));
    }
  }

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
  bool shouldRepaint(PlateLabelsPainter old) =>
      old.geometry != geometry ||
      old.colors != colors ||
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
    required this.veil,
    required this.surrounding,
    required this.surroundingBorder,
    required this.regions,
  });

  factory PlateColors.of(ColorScheme scheme) => PlateColors(
    land: scheme.surfaceContainerHighest.withValues(alpha: 0.88),
    border: scheme.outlineVariant,
    // Franchement différent des pastels des enfants, sinon une sélection
    // passerait pour une teinte de plus. D'où `primary` et non un conteneur.
    chosen: scheme.primary.withValues(alpha: 0.55),
    pending: scheme.primary.withValues(alpha: 0.3),
    halo: scheme.surface,
    // Le voile posé sur les tuiles : le fond sert à se situer, pas à se lire.
    // Un aplat de surface à demi opaque suffit à faire reculer routes et
    // libellés derrière les contours de territoires.
    veil: scheme.surface.withValues(alpha: 0.55),
    surrounding: scheme.surfaceContainerHighest.withValues(alpha: 0.30),
    surroundingBorder: scheme.outlineVariant.withValues(alpha: 0.45),
    regions: _regions(scheme),
  );

  /// Quatre pastels, autant que le théorème des quatre couleurs en demande
  /// pour qu'aucun voisin ne partage la sienne.
  ///
  /// Les trois premières sont les conteneurs du thème — déjà désaturés, déjà
  /// accordés entre eux, et ils suivent le mode sombre. Material n'en offre
  /// pas de quatrième : celle-ci est la primaire tournée d'un demi-tour de
  /// roue, ce qui garde sa clarté et sa saturation et donne une teinte à part
  /// entière plutôt qu'un gris qui passerait pour un territoire sans couleur.
  static List<Color> _regions(ColorScheme scheme) {
    final primary = HSLColor.fromColor(scheme.primaryContainer);
    final opposite = primary.withHue((primary.hue + 180) % 360).toColor();
    return [
      scheme.primaryContainer.withValues(alpha: 0.80),
      scheme.secondaryContainer.withValues(alpha: 0.80),
      scheme.tertiaryContainer.withValues(alpha: 0.80),
      opposite.withValues(alpha: 0.80),
    ];
  }

  final Color land;
  final Color border;
  final Color chosen;
  final Color pending;
  final Color halo;
  final Color veil;
  final Color surrounding;
  final Color surroundingBorder;

  /// Les teintes des enfants, dans l'ordre des indices du serveur.
  final List<Color> regions;

  /// La teinte de l'indice donné, ou l'aplat du cadre si l'enfant n'en a pas.
  ///
  /// Le modulo n'est là que pour ne jamais sortir de la liste. Quatre teintes
  /// suffisent à toute carte, mais le théorème ne donne pas de quoi les
  /// trouver : un coloriage glouton pourrait en principe en réclamer une
  /// cinquième, et deux voisins partageraient alors la leur. Le cas ne s'est
  /// pas présenté sur un découpage administratif.
  Color region(int? index) =>
      index == null ? land : regions[index % regions.length];

  @override
  bool operator ==(Object other) =>
      other is PlateColors &&
      other.land == land &&
      other.border == border &&
      other.chosen == chosen &&
      other.pending == pending &&
      other.halo == halo &&
      other.veil == veil &&
      other.surrounding == surrounding &&
      other.surroundingBorder == surroundingBorder &&
      listEquals(other.regions, regions);

  @override
  int get hashCode => Object.hash(
    land,
    border,
    chosen,
    pending,
    halo,
    veil,
    surrounding,
    surroundingBorder,
    Object.hashAll(regions),
  );
}
