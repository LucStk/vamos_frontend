import 'package:map_engine/src/mode_engine/slots.dart';
import 'package:map_engine/src/modes/trip_edit/route/slots/route_selection_slot.dart';

/// La portion d'arête de plan en cours de sélection.
///
/// Même forme que la sélection de route — deux positions, deux poignées —
/// parce que c'est le même geste : seule la polyligne sous le doigt change. Un
/// slot à part, pour que les deux sélections ne se mélangent pas.
const planSelectionSlot = Slot<RouteSelection>('planSelection');
