import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/mobility_appearance.dart';

import 'dart:math' as math;

/// Ce qui n'est pas encore de la route : un pointillé gris, à peine posé sur
/// la carte.
///
/// Gris et non à la couleur de la mobilité : la couleur est à la route, qui
/// existe. Presque effacé, parce que la carte dessous est ce qu'on regarde en
/// traçant. Ce sont ses tirets, bien détachés, qui le font reconnaître — la
/// route, elle, est pleine, quelle que soit la façon dont elle a été tracée.
/// Pendant que le serveur calcule, le papier hachuré animé reprend la main :
/// cet état-là est passager et doit se voir comme tel.
abstract final class SketchSegmentStyle {
  static const _fill = Color(0xFFF2F2F2); // papier
  static const _fillBusy = Color(0xFFDDE8F5); // bleu pâle : en cours
  static const _edge = Color(0xFF4A4A4A); // contour
  static const _hatch = Color(0xFF8C8C8C); // barres grises

  static const _pulsePeriod = 1.4; // secondes
  static const _hatchSpeed = 28.0; // px / s

  /// Le motif de tirets dit d'où vient la géométrie, sur la même échelle de
  /// confiance que la route (`GeometrySourceAppearance`) : tirets longs quand
  /// le trait suit une voie connue, courts quand il est à main levée.
  ///
  /// Les vides sont plus larges que sur la route : ici le tracé doit se lire
  /// comme un pointillé et non comme un trait, à plus forte raison maintenant
  /// qu'il est gris. Rien n'est plein — le plein veut dire « c'est de la
  /// route », et un tracé ne l'est pas encore, si bien tracé soit-il.
  static List<double> _dashFor(GeometrySource source) => switch (source) {
    GeometrySource.drawn => const [5.0, 11.0],
    GeometrySource.matched ||
    GeometrySource.computed ||
    GeometrySource.gpsRecorded => const [15.0, 11.0],
  };

  /// Liseré blanc, pour que les tirets se détachent du fond de carte — assez
  /// pâle pour ne pas redonner au tracé le poids d'une route.
  static const _casing = Color(0x73FFFFFF); // blanc ~45 %

  /// Le gris du tracé, posé léger : ses tirets se voient, le tracé ne pèse
  /// pas.
  static final _trace = _hatch.withValues(alpha: 0.55);

  /// L'épaisseur vient de l'item : `radius`.
  ///
  /// [time] : horloge continue (0 = arrêtée). Si [pending] et que l'horloge
  /// est arrêtée (animations réduites), le fond « occupé » reste fixe.
  /// [tint] : la couleur de la mobilité de la portion, seulement pendant le
  /// calcul — le tracé posé, lui, est gris.
  static DrawCommand build(
    Path path, {
    required ScreenLength radius,
    bool pending = false,
    double time = 0,
    Color? tint,
    GeometrySource source = GeometrySource.drawn,
  }) {
    if (pending) return _busy(path, radius: radius, time: time, tint: tint);

    final width = radius.value;
    final dash = _dashFor(source);
    Stroke stroke(Color c, double w) => Stroke(
      c,
      width: w.px,
      dash: [for (final d in dash) d.px],
      // Cap rond sur un pointillé : il « bave », comme sur la route.
      cap: StrokeCap.butt,
      join: StrokeJoin.round,
    );

    return DrawGroup([
      // Le liseré est pointillé aussi, sinon il comblerait les vides.
      DrawPath(path: path, style: stroke(_casing, width + 3)),
      DrawPath(path: path, style: stroke(_trace, width)),
    ]);
  }

  /// Le papier hachuré qui s'anime : la route est en train d'être calculée.
  static DrawCommand _busy(
    Path path, {
    required ScreenLength radius,
    required double time,
    Color? tint,
  }) {
    final pulse = time == 0
        ? 1.0
        : 0.5 - 0.5 * math.cos(2 * math.pi * time / _pulsePeriod);

    // Assez pour reconnaître la mobilité, pas assez pour que le papier cesse
    // de dire « ce n'est pas encore de la route ».
    final paper = tint == null ? _fill : Color.lerp(_fill, tint, 0.3)!;

    return DrawHatchedStroke(
      path: path,
      widthPx: radius.value,
      fillColor: Color.lerp(paper, _fillBusy, pulse)!,
      edgeColor: _edge,
      hatchColor: _hatch,
      hatchPhasePx: time * _hatchSpeed,
    );
  }
}

final class SketchSegmentItem extends LineItem {
  SketchSegmentItem({
    required this.object,
    required this.worldSegments,
    this.pending = false,
    this.mobility,
    this.source = GeometrySource.drawn,
  });

  @override
  final MapSketchSegment object;

  @override
  final List<WorldSegment> worldSegments;

  /// `true` pendant la génération de la route par le serveur.
  final bool pending;

  /// La mobilité en cours de dessin : le tracé en prend la couleur, comme les
  /// plans gardés. Null : le papier nu.
  final MobilityType? mobility;

  /// D'où vient la géométrie de cette portion : le motif de tirets le dit.
  final GeometrySource source;

  /// Largeur du trait : fin, comme les plans gardés. Plus large pendant un
  /// calcul, pour que les hachures se lisent.
  @override
  ScreenLength get visualRadius => pending ? 5.px : 3.px;

  @override
  ScreenLength get hitRadius => 14.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => SketchSegmentStyle.build(
    path,
    radius: visualRadius,
    pending: pending,
    time: context.time,
    tint: mobility == null ? null : MobilityAppearances.of(mobility).color,
    source: source,
  );
}
