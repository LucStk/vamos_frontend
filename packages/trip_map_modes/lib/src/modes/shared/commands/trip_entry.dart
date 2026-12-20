import 'package:domain_core/domain_core.dart';

import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/app_scope.dart';
import 'package:path_editor/path_editor.dart';

sealed class TripEntry {
  const TripEntry();
}

final class TripUnavailable extends TripEntry {
  const TripUnavailable();
}

/// Le voyage a été supprimé par son auteur : on ne sait que son titre.
final class TripDeleted extends TripEntry {
  const TripDeleted(this.title);
  final String title;
}

final class TripReady extends TripEntry {
  const TripReady({this.readOnly = true, this.lastMobility});
  final bool readOnly;

  /// Modalité du dernier tracé de la route, quand elle en a un : le voyage
  /// l'ouvre comme modalité du crayon, tant que rien n'a été choisi.
  final MobilityType? lastMobility;
}

final class ResolveTripEntry extends Command<TripEntry> {
  const ResolveTripEntry(this.tripId);
  final TripId tripId;

  @override
  Future<TripEntry> handle(AppCommandScope n) async {
    switch (await n.forTrip(tripId).ensureTripLoaded()) {
      case TripDeletedFailure(:final title):
        return TripDeleted(title);
      case Failure():
        return const TripUnavailable();
      case null:
        break;
    }
    final trip = n.forTrip(tripId).trip;
    final userId = n.currentUserId;

    final lastMobility = n.forTrip(tripId).lastMobility;

    // Pas connecté ou pas propriétaire : lecture seule.
    if (userId == null || trip.ownerId != userId) {
      return TripReady(readOnly: true, lastMobility: lastMobility);
    }

    // Un voyage qui n'a encore que son départ s'ouvre comme les autres : on y
    // trace depuis l'origine et on la déplace, l'interface s'en charge.
    if (n.forTrip(tripId).route == null) {
      throw NotFoundFailure(
        resourceId: "startPoint",
        resourceType: "route startPoint",
      );
    }

    return TripReady(readOnly: false, lastMobility: lastMobility);
  }
}
