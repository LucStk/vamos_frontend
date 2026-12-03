import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:trip_application/trip_application.dart';

/// Donne [mobilityType] aux sommets [from] à [to] d'une arête de plan.
///
/// Tout est local : un plan ne vit que sur l'appareil tant qu'il n'est pas
/// validé, donc rien à demander au serveur et rien qui puisse être refusé.
final class SetPlanMobility extends Command<Done> {
  const SetPlanMobility({
    required this.tripId,
    required this.planId,
    required this.edgeId,
    required this.from,
    required this.to,
    required this.mobilityType,
  });

  final TripId tripId;
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  /// Positions continues sur la polyligne de l'arête : l'application les
  /// ramène aux sommets, qui sont le repère des calques.
  final double from;
  final double to;

  final MobilityType mobilityType;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    await h.forTrip(tripId).setPlanMobility(
      planId: planId,
      edgeId: edgeId,
      from: from,
      to: to,
      mobilityType: mobilityType,
    );
    return const Done();
  }
}
