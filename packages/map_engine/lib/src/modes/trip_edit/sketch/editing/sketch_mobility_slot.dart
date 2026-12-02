import 'package:map_engine/src/mode_engine/slots.dart';
import 'package:map_engine/src/mode_engine/transition.dart';
import 'package:trip_application/trip_application.dart';

/// La mobilité du prochain geste de tracé.
///
/// Dans un slot et non dans un provider de l'application : les gestes sont
/// traités par l'engine, qui doit savoir dans quelle mobilité un trait vient
/// d'être dessiné au moment où le doigt se lève. Retenue au niveau de
/// [TripMode] : le choix survit à la sortie de l'outil, le temps du voyage.
const sketchMobilitySlot = Slot<MobilityType>('sketchMobility');

/// Choisit la mobilité des gestes à venir. Ce qui est déjà tracé ne change
/// pas : chaque portion garde la mobilité dans laquelle elle a été dessinée.
Transition chooseMobility(MobilityType type) =>
    Transition.set(sketchMobilitySlot, type);
