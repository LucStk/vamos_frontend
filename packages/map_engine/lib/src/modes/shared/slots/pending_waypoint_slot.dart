import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:trip_application/trip_application.dart';

/// L'étape dont la position — la sienne ou celle de son ancre — a été changée
/// du doigt et attend d'être confirmée.
///
/// Le déplacement n'existe alors qu'en local : sa fiche propose de l'envoyer
/// au serveur ou d'y renoncer, et ce slot est vidé dans les deux cas. Rien ne
/// part sans confirmation, une fausse manipulation se défait donc.
const pendingWaypointSlot = Slot<WaypointId>('pendingWaypoint');
