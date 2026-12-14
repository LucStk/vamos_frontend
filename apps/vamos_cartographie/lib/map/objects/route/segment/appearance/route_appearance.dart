import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/segment_appearance.dart';

/// Comment se dessine une portion de route de mobilité [mobility].
///
/// L'auteur voit ses calques : la route est une sélection bleue posée sous
/// eux, et ce sont eux qui disent la mobilité. Un visiteur ne les voit pas :
/// la route prend alors la couleur de ses mobilités.
SegmentAppearance routeAppearance(Ref ref, MobilityType mobility) {
  final visitor = ref.watch(
    mapModeProvider.select((m) => m is TripReadyMode && m.readOnly),
  );
  return visitor ? MobilityAppearances.of(mobility) : SegmentAppearance.route;
}
