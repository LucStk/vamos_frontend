import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/trip_discovery_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/poi/providers/poi_items.dart';
import 'package:vamos_cartographie/screens/map/objects/trip/providers/trips_layer.dart';

/// Vrai là où la recherche peut montrer des points d'intérêt et les voyages
/// des utilisateurs sur la carte : en exploration, et dans l'édition d'un
/// voyage, outils compris. Ailleurs, rien ne les dessine : les charger ferait
/// des requêtes pour rien. De même pour le réseau choisi dans le panneau du
/// fond de carte (`MapCanvas`).
///
/// Écrit à la main (pas de génération) : sans `build_runner`.
final searchLayersActiveProvider = Provider<bool>(
  (ref) => switch (ref.watch(mapModeProvider)) {
    ExploreMode() => true,
    TripReadyMode() || TripLoadingMode() => false,
    TripMode() => true,
    _ => false,
  },
);

/// Les voyages des autres, en fond de l'édition d'un voyage : ils se voient
/// sans se toucher (y entrer ferait quitter l'édition). Sans celui qu'on
/// édite, déjà sur la carte.
final editedTripBackdropProvider =
    Provider.family<List<SceneItem>, (TripId, MapCameraReader)>((ref, key) {
      final (tripId, camera) = key;
      if (!ref.watch(tripsShownProvider)) return const [];
      return [
        for (final trip in ref.watch(discoveredTripItemsProvider(camera)))
          if (trip.object.id != tripId) trip.untouchable,
      ];
    });

/// Les points d'intérêt sous un outil : le doigt dessine ou efface à travers.
final untouchablePoiItemsProvider =
    Provider.family<List<SceneItem>, MapCameraReader>(
      (ref, camera) => [
        for (final poi in ref.watch(poiItemsProvider(camera))) poi.untouchable,
      ],
    );
