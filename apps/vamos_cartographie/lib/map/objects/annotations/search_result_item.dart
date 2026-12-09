import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';

import 'package:map_engine/map_engine.dart';

/// Le curseur : une punaise plantée dans la carte, la pointe de son aiguille
/// sur le point visé — on voit donc ce qu'on pointe pendant qu'on la déplace
/// au doigt.
///
/// - libre : une tête sombre ;
/// - sur la route ([onRoute]) : la même en bleu, comme le crayon accroché —
///   le tracé peut démarrer ici.
final class SearchResultItem extends PointItem {
  SearchResultItem({
    required this.object,
    required this.worldPosition,
    this.onRoute = false,
  });

  @override
  final MapSearchResult object;

  @override
  final WorldOffset worldPosition;

  /// Le curseur repose sur la route, ou sur son départ / son arrivée.
  final bool onRoute;

  @override
  ScreenLength get visualRadius => 9.px;

  /// Zone de saisie large pour un doigt, malgré une punaise fine.
  @override
  ScreenLength get hitRadius => 20.px;

  @override
  int get zIndex => ZIndex.handle;

  static const _free = Color(0xFF263238);
  static const _route = Color(0xFF1E88E5);
  static const _outline = Color(0xF2FFFFFF);
  static const _needle = Color(0xFF616161);

  /// Hauteur de la punaise, de la pointe au haut de la tête, en px.
  static const _height = 28.0;

  /// La punaise se touche sur toute sa hauteur, de la pointe à la tête, avec
  /// la marge du doigt.
  @override
  bool isHitAt(WorldOffset p, double zoomScale) {
    final d = (p.value - worldPosition.value) * zoomScale;
    final pad = hitRadius.value / 2;
    return d.dx.abs() <= 9 + pad && d.dy >= -_height - pad && d.dy <= pad;
  }

  /// Dessinée debout, pointe en (0, 0), tête vers le haut ; en px écran.
  static Path _rrect(double l, double t, double r, double b, double radius) =>
      Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)));

  static final _needlePath = Path()
    ..addPolygon(const [
      Offset(0, 0),
      Offset(-1.2, -12),
      Offset(1.2, -12),
    ], true);

  /// La tête : un plateau, un fût, un chapeau.
  static final _head = Path()
    ..addPath(_rrect(-8, -15, 8, -11, 2), Offset.zero)
    ..addPath(_rrect(-4.5, -24, 4.5, -14, 1), Offset.zero)
    ..addPath(_rrect(-7, -28, 7, -23, 2.5), Offset.zero);

  static final _headOutline = Path()
    ..addPath(_rrect(-9.5, -16.5, 9.5, -9.5, 3), Offset.zero)
    ..addPath(_rrect(-6, -25.5, 6, -12.5, 2), Offset.zero)
    ..addPath(_rrect(-8.5, -29.5, 8.5, -21.5, 3.5), Offset.zero);

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawGroup([
    DrawAnchoredPath(
      anchor: worldPosition,
      path: _needlePath,
      style: const Fill(_needle),
    ),
    DrawAnchoredPath(
      anchor: worldPosition,
      path: _headOutline,
      style: const Fill(_outline),
    ),
    DrawAnchoredPath(
      anchor: worldPosition,
      path: _head,
      style: Fill(onRoute ? _route : _free),
    ),
  ]);
}
