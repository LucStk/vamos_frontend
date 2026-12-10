import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';
import 'package:trip_application/src/trip/domain/trip.dart';

/// Les plans d'un voyage, tels qu'ils sont gardés (au serveur, `RouteSketch`).
///
/// Hors de la file de mutations de `RouteRepository` : un plan n'est pas la
/// route, il n'y a pas d'état optimiste de la route à tenir. L'implémentation
/// garde elle-même l'ordre de ses écritures.
abstract interface class StoredSketchesRepository {
  /// Les plans gardés, du plus récemment modifié au plus ancien.
  Future<List<StoredSketch>> load(TripId tripId);

  /// Ajoute le plan, ou remplace celui qui a le même id.
  Future<void> save(TripId tripId, StoredSketch plan);

  Future<void> remove(TripId tripId, Id<StoredSketch> planId);

  /// Les plans de ce voyage ont changé ailleurs (avec la route, au serveur) :
  /// ce qui en est tenu en mémoire est périmé, la lecture suivante les relit.
  void forget(TripId tripId);
}
