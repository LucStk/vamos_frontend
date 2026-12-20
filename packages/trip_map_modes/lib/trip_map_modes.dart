/// Les modes de la carte d'un voyage : ce que chaque geste y veut dire, les
/// objets qu'on y touche, et ce que les modes demandent à l'application.
///
/// Le moteur, lui, reste générique dans `map_engine`, que ce paquet
/// réexporte.
library;

export 'package:map_engine/map_engine.dart';

export 'src/app_scope.dart';
export 'src/objects/objects.dart';
export 'src/modes/modes.dart';
export 'src/sketch_editing/sketch_editing.dart';
export 'src/modes/trip_edit/gps/gps_trace_slot.dart';
export 'src/modes/trip_edit/gps/gps_recording_mode.dart';
