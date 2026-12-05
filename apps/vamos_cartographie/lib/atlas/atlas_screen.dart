import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/atlas/library/trip_library.dart';
import 'package:vamos_cartographie/atlas/territory_map/plate_view.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';

/// L'Atlas : parcourir les voyages par territoire, au lieu de promener une vue.
///
/// L'écran est coupé en deux dans la hauteur : la **planche** en haut (un
/// tiers), la **bibliothèque** en bas (deux tiers). Les deux parties se
/// répondent — la planche ne trace que les voyages visibles dans la
/// bibliothèque, et c'est la planche qui choisit l'échelle de la bibliothèque.
///
/// Rien à voir avec la carte de l'Explorer : pas de caméra, pas de tuiles, pas
/// de machine à modes. D'où un écran à part et non un `AppMode` : la machine à
/// modes existe pour arbitrer les gestes sur la carte principale, et l'Atlas
/// n'en a aucun à lui disputer.
class AtlasScreen extends StatelessWidget {
  const AtlasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const SafeArea(
        child: Column(
          children: [
            // Un tiers pour la planche, deux pour la bibliothèque.
            Expanded(child: PlateView()),
            Expanded(flex: 2, child: TripLibrary()),
          ],
        ),
      ),
      bottomNavigationBar: const MapSwitchBar(current: MapView.atlas),
    );
  }
}
