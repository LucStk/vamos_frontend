import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';

import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/shared/pin/push_pin_style.dart';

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

  @override
  bool isHitAt(WorldOffset p, double zoomScale) => PushPinStyle.isHitAt(
    p,
    tip: worldPosition,
    zoomScale: zoomScale,
    padPx: hitRadius.value / 2,
  );

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => PushPinStyle.build(
    anchor: worldPosition,
    color: onRoute ? _route : _free,
  );
}
