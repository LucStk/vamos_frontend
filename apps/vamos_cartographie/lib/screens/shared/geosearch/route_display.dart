import 'package:material_ui/material_ui.dart';
import 'package:path_editor/path_editor.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/screens/shared/trip/mobility_type_display.dart';

/// L'icône et la couleur d'un itinéraire ou d'une ligne de transport
/// ([PlaceResult.isRoute]) : la couleur de son réseau dans les styles de
/// `assets/map/styles/`.
extension RouteDisplay on PlaceResult {
  ({IconData icon, Color color}) get routeDisplay => switch (category) {
    'route:bicycle' => (
      icon: Icons.directions_bike,
      color: const Color(0xFF00897B),
    ),
    'route:train' => _mobility(MobilityType.train),
    'route:ferry' => _mobility(MobilityType.boat),
    'route:bus' => _mobility(MobilityType.bus),
    _ => (icon: Icons.hiking, color: const Color(0xFFD9534F)),
  };
}

({IconData icon, Color color}) _mobility(MobilityType type) =>
    (icon: type.display.icon, color: type.display.color);
