import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/src/domain/routing_failure.dart';
import 'package:path_editor/src/domain/mobility_type.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';

/// Les plans d'un propriétaire [K] (un voyage, pour l'app), tels qu'ils sont gardés (au serveur, `RouteSketch`).
///
/// Hors de la file de mutations de `RouteRepository` : un plan n'est pas la
/// route, il n'y a pas d'état optimiste de la route à tenir. L'implémentation
/// garde elle-même l'ordre de ses écritures.
abstract interface class StoredSketchesRepository<K> {
  /// Les plans gardés, du plus récemment modifié au plus ancien.
  Future<List<StoredSketch>> load(K owner);

  /// Ajoute le plan, ou remplace celui qui a le même id. Rend la main dès
  /// que [load] le voit : l'écriture au serveur suit, sans qu'on l'attende.
  Future<void> save(K owner, StoredSketch plan);

  /// Retire le plan, avec la même promptitude que [save].
  Future<void> remove(K owner, Id<StoredSketch> planId);

  /// Le serveur calcule l'itinéraire qui passe par [points], dans l'ordre, et
  /// en fait le calque [planId]. Rend la raison si le routeur a échoué : le
  /// calque garde alors [points] tels quels.
  Future<RoutingFailure?> compute(
    K owner, {
    required Id<StoredSketch> planId,
    required List<LatLng> points,
    required MobilityType mobility,
  });

  /// Ces plans ont changé ailleurs (avec la route, au serveur) :
  /// ce qui en est tenu en mémoire est périmé, la lecture suivante les relit.
  void forget(K owner);
}
