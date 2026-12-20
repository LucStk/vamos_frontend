import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/src/layers/layer_arrangement.dart';
import 'package:path_editor/src/layers/store/layers_store_editor.dart';
import 'package:path_editor/src/model/mobility_type.dart';
import 'package:path_editor/src/model/routing_failure.dart';
import 'package:path_editor/src/model/stored_composition.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// Les calques d'un propriétaire tels que le serveur les garde : les tracés,
/// leur rangement et leurs compositions, lus ensemble.
typedef LayersRead = ({
  List<StoredSketch> sketches,
  LayerArrangement arrangement,
  List<StoredComposition> compositions,
});

/// Un calque calculé par le serveur, et la raison si son routeur a échoué
/// (le calque garde alors les points tels quels).
typedef ComputedLayer = ({StoredSketch sketch, RoutingFailure? failure});

/// Les calques d'un propriétaire [K] (un voyage, pour l'app) au serveur :
/// comme `RouteRepository` pour la route, sans état. La mémoire, l'ordre des
/// écritures et le retour à ce que le serveur garde sont dans
/// [LayersStoreEditor].
abstract interface class LayersRepository<K> {
  /// Les calques, leur rangement et leurs compositions.
  Future<Either<Failure, LayersRead>> fetch(K owner);

  /// Ajoute le tracé, ou remplace celui qui a le même id.
  Future<Either<Failure, Unit>> saveSketch(K owner, StoredSketch sketch);

  Future<Either<Failure, Unit>> removeSketch(
    K owner,
    Id<StoredSketch> sketchId,
  );

  /// Le serveur calcule l'itinéraire qui passe par [points], dans l'ordre, et
  /// en fait le calque [sketchId].
  Future<Either<Failure, ComputedLayer>> compute(
    K owner, {
    required Id<StoredSketch> sketchId,
    required List<LatLng> points,
    required MobilityType mobility,
  });

  Future<Either<Failure, Unit>> arrange(K owner, LayerArrangement arrangement);

  /// Ajoute la composition, ou remplace celle de même id.
  Future<Either<Failure, Unit>> saveComposition(
    K owner,
    StoredComposition composition,
  );

  /// Fait de [compositionId] l'itinéraire suivi, à la place de l'ancien ;
  /// null : plus d'itinéraire.
  Future<Either<Failure, Unit>> follow(
    K owner,
    Id<StoredComposition>? compositionId,
  );

  /// Oublie la composition, pas ses calques.
  Future<Either<Failure, Unit>> removeComposition(
    K owner,
    Id<StoredComposition> compositionId,
  );
}
