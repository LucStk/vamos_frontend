import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/mobility_appearance.dart';

import 'dart:math' as math;
import 'package:path_editor/path_editor.dart';

/// Un calque : un trait plein à la couleur de la mobilité de chaque portion.
///
/// La route n'a pas de couleur à elle : c'est une sélection grise posée sous
/// les calques qu'elle parcourt (`SegmentAppearance.route`). Ce sont donc les
/// calques qui disent la mobilité. Pendant que le serveur calcule, le papier
/// hachuré animé reprend la main : cet état-là est passager et doit se voir
/// comme tel.
abstract final class SketchSegmentStyle {
  static const _fill = Color(0xFFF2F2F2); // papier
  static const _fillBusy = Color(0xFFDDE8F5); // bleu pâle : en cours
  static const _edge = Color(0xFF4A4A4A); // contour
  static const _hatch = Color(0xFF8C8C8C); // barres grises

  static const _pulsePeriod = 1.4; // secondes
  static const _hatchSpeed = 28.0; // px / s

  /// Liseré blanc, pour que le trait se détache du fond de carte et de la
  /// sélection grise de la route.
  static const _casing = Color(0x73FFFFFF); // blanc ~45 %

  /// Le gris d'un tracé sans mobilité connue.
  static final _trace = _hatch.withValues(alpha: 0.55);

  /// L'épaisseur vient de l'item : `radius`.
  ///
  /// [time] : horloge continue (0 = arrêtée). Si [pending] et que l'horloge
  /// est arrêtée (animations réduites), le fond « occupé » reste fixe.
  /// [tint] : la couleur de la mobilité de la portion ; sans elle, gris.
  static DrawCommand build(
    Path path, {
    required ScreenLength radius,
    bool pending = false,
    double time = 0,
    Color? tint,
  }) {
    if (pending) return _busy(path, radius: radius, time: time, tint: tint);

    final width = radius.value;
    Stroke stroke(Color c, double w) =>
        Stroke(c, width: w.px, cap: StrokeCap.round, join: StrokeJoin.round);

    return DrawGroup([
      DrawPath(path: path, style: stroke(_casing, width + 3)),
      DrawPath(path: path, style: stroke(tint ?? _trace, width)),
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
  });

  @override
  final MapSketchSegment object;

  @override
  final List<WorldSegment> worldSegments;

  /// `true` pendant la génération de la route par le serveur.
  final bool pending;

  /// La mobilité en cours de dessin : le tracé en prend la couleur, comme les
  /// tracés gardés. Null : le papier nu.
  final MobilityType? mobility;

  /// Largeur du trait : fin, comme les tracés gardés. Plus large pendant un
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
  );
}
