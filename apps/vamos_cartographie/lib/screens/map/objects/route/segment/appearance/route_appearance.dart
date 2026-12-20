import 'package:riverpod/riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/segment_appearance.dart';
import 'package:path_editor/path_editor.dart';

/// Comment se dessine une portion de route de mobilité [mobility].
///
/// En édition, l'auteur voit ses calques : la route est une sélection bleue
/// posée sous eux, et ce sont eux qui disent la mobilité. En lecture (auteur
/// comme visiteur), la route prend la couleur de ses mobilités ; les calques
/// de l'auteur n'y sont qu'un fond gris, sous elle.
SegmentAppearance routeAppearance(Ref ref, MobilityType mobility) {
  final reading = ref.watch(
    mapModeProvider.select((m) => m is TripReadyMode),
  );
  return reading ? MobilityAppearances.of(mobility) : SegmentAppearance.route;
}
