import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';

/// Un bloc du contenu d'un objet du voyage : une image ou une note.
///
/// L'ordre de la liste est celui que l'éditeur a choisi, et il porte à lui
/// seul deux notions : la première image est la couverture du contenant
/// ([coverOf]), la première note sa description ([descriptionOf]).
///
/// Classe scellée plutôt qu'un champ `kind` : le rendu se fait alors par
/// `switch` exhaustif, et un bloc ne peut pas porter à la fois un fichier et
/// un texte.
@immutable
sealed class ContentBlock {
  const ContentBlock({required this.id, required this.order});

  final ContentBlockId id;

  /// Le rang dans la liste, tel que le serveur le donne. Les blocs arrivent
  /// déjà triés : ce champ ne sert qu'à le renvoyer lors d'un réordonnancement.
  final int order;
}

typedef ContentBlockId = Id<ContentBlock>;

/// Une image du contenu. [caption] est une ligne posée sur la photo, vide s'il
/// n'y en a pas ; c'est autre chose qu'une note, qui est un bloc à part.
@immutable
final class ImageBlock extends ContentBlock {
  const ImageBlock({
    required super.id,
    required super.order,
    required this.url,
    required this.filename,
    this.caption = '',
  });

  final String url;
  final String filename;
  final String caption;

  @override
  bool operator ==(Object other) =>
      other is ImageBlock &&
      other.id == id &&
      other.order == order &&
      other.url == url &&
      other.filename == filename &&
      other.caption == caption;

  @override
  int get hashCode => Object.hash(id, order, url, filename, caption);
}

/// Une note du contenu. [title] est facultatif : une note peut n'être qu'un
/// texte, et il est alors vide.
@immutable
final class NoteBlock extends ContentBlock {
  const NoteBlock({
    required super.id,
    required super.order,
    this.title = '',
    this.text = '',
  });

  final String title;
  final String text;

  bool get isEmpty => title.trim().isEmpty && text.trim().isEmpty;

  @override
  bool operator ==(Object other) =>
      other is NoteBlock &&
      other.id == id &&
      other.order == order &&
      other.title == title &&
      other.text == text;

  @override
  int get hashCode => Object.hash(id, order, title, text);
}

/// La couverture : la première image de la liste, ou null s'il n'y en a pas.
ImageBlock? coverOf(List<ContentBlock> blocks) {
  for (final block in blocks) {
    if (block is ImageBlock) return block;
  }
  return null;
}

/// La description : la première note de la liste, ou null s'il n'y en a pas.
NoteBlock? descriptionOf(List<ContentBlock> blocks) {
  for (final block in blocks) {
    if (block is NoteBlock) return block;
  }
  return null;
}
