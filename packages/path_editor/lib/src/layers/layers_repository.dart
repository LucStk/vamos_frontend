import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/domain/same_items.dart';
import 'package:path_editor/src/domain/stored_composition.dart';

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

/// Ce que les calques d'un propriétaire [K] (un voyage, pour l'app) ont en
/// commun, gardé à côté d'eux : leur rangement et leurs compositions.
///
/// Les lectures sont synchrones : elles rendent ce qui a été lu avec les
/// calques, ou dernièrement écrit. Les écritures changent la mémoire tout de
/// suite et partent ensuite, dans l'ordre.
abstract interface class LayersRepository<K> {
  LayerArrangement arrangementOf(K owner);

  Future<void> arrange(K owner, LayerArrangement arrangement);

  List<StoredComposition> compositionsOf(K owner);

  /// Ajoute la composition, ou remplace celle de même id.
  Future<void> saveComposition(K owner, StoredComposition composition);

  /// Fait de [compositionId] l'itinéraire suivi, à la place de l'ancien ;
  /// null : plus d'itinéraire.
  Future<void> follow(K owner, Id<StoredComposition>? compositionId);

  /// Oublie la composition, pas ses calques.
  Future<void> removeComposition(K owner, Id<StoredComposition> compositionId);
}
