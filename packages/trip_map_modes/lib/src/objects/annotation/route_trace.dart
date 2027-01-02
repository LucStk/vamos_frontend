import 'package:map_engine/map_engine.dart';

/// Le tracé d'un GR, d'une véloroute ou d'une ligne de transport choisi dans la
/// recherche ou sur la carte. Il sert de guide : le doigt passe au travers,
/// sauf en exploration, où le toucher ouvre son menu.
final class MapRouteTrace extends MapObject {
  const MapRouteTrace(this.id);

  final String id;

  @override
  bool get isHitTestable => false;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) => other is MapRouteTrace && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
