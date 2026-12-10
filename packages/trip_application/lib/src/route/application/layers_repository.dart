import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/sketch/stored_composition.dart';
import 'package:trip_application/src/trip/domain/trip.dart';

/// Le rangement des calques d'un voyage : leur ordre, du dessus au dessous,
/// et ceux qui sont masqués. Des ids bruts : esquisses et compositions s'y
/// rangent ensemble.
typedef LayerArrangement = ({List<String> order, Set<String> hidden});

/// Ce que les calques d'un voyage ont en commun, gardé à côté d'eux : leur
/// rangement et leurs compositions.
///
/// Les lectures sont synchrones : elles rendent ce qui a été lu avec les
/// calques, ou dernièrement écrit. Les écritures changent la mémoire tout de
/// suite et partent ensuite, dans l'ordre.
abstract interface class LayersRepository {
  LayerArrangement arrangementOf(TripId tripId);

  Future<void> arrange(TripId tripId, LayerArrangement arrangement);

  List<StoredComposition> compositionsOf(TripId tripId);

  /// Ajoute la composition, ou remplace celle de même id.
  Future<void> saveComposition(TripId tripId, StoredComposition composition);

  /// Fait de [compositionId] l'itinéraire suivi, à la place de l'ancien ;
  /// null : plus d'itinéraire.
  Future<void> follow(TripId tripId, Id<StoredComposition>? compositionId);

  /// Oublie la composition, pas ses calques.
  Future<void> removeComposition(
    TripId tripId,
    Id<StoredComposition> compositionId,
  );
}
