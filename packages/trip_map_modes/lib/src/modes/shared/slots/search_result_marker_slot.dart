import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_map_modes/src/objects/objects.dart';

/// Le curseur : un point posé sur la carte (résultat de recherche, tap, position
/// de l'utilisateur).
///
/// [anchor] est l'élément de route sur lequel il repose, s'il y en a un : un
/// tronçon, ou l'une des deux extrémités. Il change son style et ce que le
/// panneau propose (tracer à partir de là).
final class SearchResultMarker {
  const SearchResultMarker({required this.point, this.anchor, this.name});

  final WorldOffset point;
  final HitObject<RouteElements>? anchor;

  /// Le nom du lieu cherché ; null pour un point posé au doigt.
  final String? name;

  /// Le curseur recouvre le départ ou l'arrivée de la route.
  bool get onExtremity => switch (anchor?.object) {
    MapTripStart() || MapTripEnd() => true,
    _ => false,
  };

  @override
  bool operator ==(Object other) =>
      other is SearchResultMarker &&
      other.point.value == point.value &&
      other.name == name &&
      other.anchor?.object == anchor?.object &&
      other.anchor?.point.value == anchor?.point.value;

  @override
  int get hashCode =>
      Object.hash(point.value, name, anchor?.object, anchor?.point.value);
}

const searchResultMarkerSlot = Slot<SearchResultMarker>('searchResultMarker');
