import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

/// Le bout libre d'une arête gardée : rien n'est dessiné, mais il se saisit
/// de loin. Plus large que l'arête, il passe devant elle : glisser près du
/// bout prolonge le tracé plutôt que d'y greffer une branche.
final class SketchTipItem extends PointItem {
  SketchTipItem({required this.object, required this.worldPosition});

  @override
  final MapSketchTip object;

  @override
  final WorldOffset worldPosition;

  @override
  ScreenLength get visualRadius => 0.px;

  @override
  ScreenLength get hitRadius => 28.px;

  @override
  int get zIndex => ZIndex.handle;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => const DrawGroup([]);
}
