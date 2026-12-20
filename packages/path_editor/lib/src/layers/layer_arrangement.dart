import 'package:path_editor/src/util/same_items.dart';

/// Le rangement des calques d'un propriétaire : leur ordre, du dessus au dessous,
/// ceux qui sont masqués, et les dossiers qui les regroupent. Des ids
/// bruts : tracés et compositions s'y rangent ensemble.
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
