import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/src/domain/mobility_type.dart';
import 'package:path_editor/src/domain/routing_failure.dart';
import 'package:path_editor/src/domain/same_items.dart';
import 'package:path_editor/src/domain/stored_composition.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';
import 'package:path_editor/src/layers/layers_store_editor.dart';

/// Le rangement des calques d'un propriétaire : leur ordre, du dessus au dessous,
/// ceux qui sont masqués, et les dossiers qui les regroupent. Des ids
/// bruts : esquisses et compositions s'y rangent ensemble.
typedef LayerArrangement = ({
  List<String> order,
  Set<String> hidden,
  List<LayerFolder> folders,
});

/// Un dossier de calques : il les regroupe dans la barre, pour les ranger et
/// les masquer ensemble. Il n'a pas de ligne à lui. Un calque est dans un
/// dossier au plus.
final class LayerFolder {
  const LayerFolder({required this.id, this.title, required this.layers});

  final String id;

  /// Null : la barre le nomme d'après son rang.
  final String? title;

  /// Les ids bruts de ses calques.
  final List<String> layers;

  LayerFolder copyWith({String? title, List<String>? layers}) => LayerFolder(
    id: id,
    title: title ?? this.title,
    layers: layers ?? this.layers,
  );

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'layers': layers};

  /// Lève [FormatException] si [json] n'est pas un dossier.
  factory LayerFolder.fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'layers': final List<Object?> layers,
    } when layers.every((l) => l is String)) {
      final title = json['title'];
      return LayerFolder(
        id: id,
        title: title is String ? title : null,
        layers: layers.cast<String>(),
      );
    }
    throw FormatException('Dossier de calques illisible', json);
  }

  @override
  bool operator ==(Object other) =>
      other is LayerFolder &&
      other.id == id &&
      other.title == title &&
      sameItems(other.layers, layers);

  @override
  int get hashCode => Object.hash(id, title, Object.hashAll(layers));
}

/// Les calques d'un propriétaire tels que le serveur les garde : les plans,
/// leur rangement et leurs compositions, lus ensemble.
typedef LayersRead = ({
  List<StoredSketch> plans,
  LayerArrangement arrangement,
  List<StoredComposition> compositions,
});

/// Un calque calculé par le serveur, et la raison si son routeur a échoué
/// (le calque garde alors les points tels quels).
typedef ComputedLayer = ({StoredSketch plan, RoutingFailure? failure});

/// Les calques d'un propriétaire [K] (un voyage, pour l'app) au serveur :
/// comme `RouteRepository` pour la route, sans état. La mémoire, l'ordre des
/// écritures et le retour à ce que le serveur garde sont dans
/// [LayersStoreEditor].
abstract interface class LayersRepository<K> {
  /// Les calques, leur rangement et leurs compositions.
  Future<Either<Failure, LayersRead>> fetch(K owner);

  /// Ajoute le plan, ou remplace celui qui a le même id.
  Future<Either<Failure, Unit>> saveSketch(K owner, StoredSketch plan);

  Future<Either<Failure, Unit>> removeSketch(K owner, Id<StoredSketch> planId);

  /// Le serveur calcule l'itinéraire qui passe par [points], dans l'ordre, et
  /// en fait le calque [planId].
  Future<Either<Failure, ComputedLayer>> compute(
    K owner, {
    required Id<StoredSketch> planId,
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
