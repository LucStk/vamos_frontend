import 'package:map_engine/map_engine.dart';

/// Un chemin du réseau mis en avant en exploration : véloroute, sentier, voie
/// ferrée, ligne de ferry ou de bus. Il est dessiné par les tuiles de la carte,
/// pas par la scène ; ce qu'on en sait se demande au serveur, pour le point
/// touché.
final class MapNetworkPath extends MapObject {
  const MapNetworkPath({required this.isItinerary});

  /// Faux pour une piste cyclable ou un chemin quelconque : aucun itinéraire
  /// ne le nomme.
  final bool isItinerary;

  @override
  bool operator ==(Object other) =>
      other is MapNetworkPath && other.isItinerary == isItinerary;

  @override
  int get hashCode => isItinerary.hashCode;
}
