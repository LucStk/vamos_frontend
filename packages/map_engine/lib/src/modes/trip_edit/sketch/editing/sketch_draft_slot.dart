import 'package:map_engine/src/mode_engine/slots.dart';
import 'package:trip_application/trip_application.dart';

/// Le tracé en cours d'édition.
///
/// Le tracé lui-même vit dans `trip_application` : c'est une valeur de domaine,
/// sans rien de la scène, et elle s'y laisse éprouver. Seul son rangement
/// — un slot — appartient au moteur.
const sketchDraftSlot = Slot<SketchDraft>('sketchDraft');
