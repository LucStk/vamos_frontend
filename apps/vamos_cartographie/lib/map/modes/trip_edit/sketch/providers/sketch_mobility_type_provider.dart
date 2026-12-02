import 'package:map_engine/map_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

part 'sketch_mobility_type_provider.g.dart';

/// Type de mobilité choisi pendant le dessin du tracé.
///
/// Dérivé de `sketchMobilitySlot`, et non l'inverse : la vérité est dans l'état
/// du moteur, parce que les gestes y sont traités et qu'un trait doit savoir,
/// au moment où le doigt se lève, dans quelle mobilité il a été dessiné. Ce
/// provider n'est qu'une lecture confortable — pour choisir, appliquer
/// `chooseMobility`.
///
/// Le choix survit à la sortie de l'outil (`TripMode.retainedSlots`) et meurt
/// avec le voyage.
@Riverpod(keepAlive: true)
MobilityType sketchMobilityType(Ref ref) =>
    ref.watch(modeSlotProvider(sketchMobilitySlot)) ?? kDefaultMobility;
