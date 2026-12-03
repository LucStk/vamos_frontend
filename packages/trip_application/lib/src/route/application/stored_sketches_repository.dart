import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';
import 'package:trip_application/trip_application.dart';

/// Les plans d'un voyage, tels qu'ils sont gardés sur l'appareil.
///
/// Local et non distant, contrairement à `RouteRepository` : le serveur ne
/// porte qu'une proposition par voyage, donc des variantes qu'on garde pour
/// les comparer ne peuvent vivre qu'ici. C'est aussi pourquoi `PlanEditor` ne
/// passe pas par la file de mutations : il n'y a pas d'aller-retour à
/// sérialiser, ni d'état optimiste à tenir.
abstract interface class StoredSketchesRepository {
  /// Les plans gardés, du plus récemment modifié au plus ancien.
  Future<List<StoredSketch>> load(TripId tripId);

  /// Ajoute le plan, ou remplace celui qui a le même id.
  Future<void> save(TripId tripId, StoredSketch plan);

  Future<void> remove(TripId tripId, Id<StoredSketch> planId);
}
