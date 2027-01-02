import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/data/trip/content/data/content_remote_datasource.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_block.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_container.dart';

// Providers écrits à la main (pas de génération) : le code qui les utilise
// compile sans relancer build_runner pour eux.

final contentRemoteDatasourceProvider = Provider<ContentRemoteDatasource>(
  (ref) => ContentRemoteDatasource(ref.watch(clientProvider)),
);

/// Les blocs d'un contenant. La clé est un enregistrement, donc comparée par
/// valeur : deux demandes du même contenant partagent la même requête.
final contentBlocksProvider = FutureProvider.autoDispose
    .family<List<ContentBlock>, ContentContainer>((ref, container) {
      return ref.watch(contentRemoteDatasourceProvider).blocks(container);
    });

/// La couverture d'un contenant : la première image de ses blocs. Null tant
/// que la liste n'est pas chargée, ou s'il n'y a aucune image.
final contentCoverProvider = Provider.autoDispose
    .family<ImageBlock?, ContentContainer>((ref, container) {
      final blocks = ref.watch(contentBlocksProvider(container)).value;
      return blocks == null ? null : coverOf(blocks);
    });

/// La description d'un contenant : la première de ses notes.
final contentDescriptionProvider = Provider.autoDispose
    .family<NoteBlock?, ContentContainer>((ref, container) {
      final blocks = ref.watch(contentBlocksProvider(container)).value;
      return blocks == null ? null : descriptionOf(blocks);
    });

/// Le contenant a-t-il quelque chose à montrer ? Null tant qu'on ne le sait
/// pas ; non si la lecture a échoué. Une note vide ne compte que pour
/// l'éditeur ([editable]) : le lecteur ne la voit pas.
bool? watchHasContent(
  WidgetRef ref,
  ContentContainer container, {
  required bool editable,
}) {
  final blocks = ref.watch(contentBlocksProvider(container));
  if (!blocks.hasValue) return blocks.hasError ? false : null;
  return blocks.requireValue.any(
    (b) => editable || b is! NoteBlock || !b.isEmpty,
  );
}

// Écritures. Chacune recharge les blocs du contenant en cas de succès : le
// serveur est seul à décider de l'ordre définitif.

/// [at] : la place du nouveau bloc dans la liste. Null : à la fin.
Future<Either<Failure, void>> addContentNote(
  WidgetRef ref,
  ContentContainer container, {
  String title = '',
  String text = '',
  int? at,
}) => _write(ref, container, () async {
  final source = ref.read(contentRemoteDatasourceProvider);
  final added = await source.addNote(container, title: title, text: text);
  return _placeAt(source, container, added, at);
});

/// [at] : la place du nouveau bloc dans la liste. Null : à la fin.
Future<Either<Failure, void>> addContentImage(
  WidgetRef ref,
  ContentContainer container, {
  required StoredFileId fileId,
  String caption = '',
  int? at,
}) => _write(ref, container, () async {
  final source = ref.read(contentRemoteDatasourceProvider);
  final added = await source.addImage(
    container,
    fileId: fileId,
    caption: caption,
  );
  return _placeAt(source, container, added, at);
});

/// Le serveur ajoute toujours à la fin : un bloc voulu ailleurs y est
/// ensuite déplacé.
Future<Object?> _placeAt(
  ContentRemoteDatasource source,
  ContentContainer container,
  ContentBlock? added,
  int? at,
) async {
  if (added == null || at == null) return added;
  final ids = [
    for (final b in await source.blocks(container))
      if (b.id != added.id) b.id,
  ];
  if (at >= ids.length) return added;
  ids.insert(at, added.id);
  return source.reorder(container, blockIds: ids);
}

Future<Either<Failure, void>> setContentNote(
  WidgetRef ref,
  ContentContainer container,
  ContentBlockId blockId, {
  required String title,
  required String text,
}) => _write(
  ref,
  container,
  () => ref
      .read(contentRemoteDatasourceProvider)
      .setNote(blockId, title: title, text: text),
);

Future<Either<Failure, void>> setContentCaption(
  WidgetRef ref,
  ContentContainer container,
  ContentBlockId blockId, {
  required String caption,
}) => _write(
  ref,
  container,
  () => ref
      .read(contentRemoteDatasourceProvider)
      .setCaption(blockId, caption: caption),
);

/// L'ordre voulu, en entier : c'est lui qui désigne la couverture (première
/// image) et la description (première note).
Future<Either<Failure, void>> reorderContent(
  WidgetRef ref,
  ContentContainer container, {
  required List<ContentBlockId> blockIds,
}) => _write(
  ref,
  container,
  () => ref
      .read(contentRemoteDatasourceProvider)
      .reorder(container, blockIds: blockIds),
);

Future<Either<Failure, void>> removeContentBlock(
  WidgetRef ref,
  ContentContainer container,
  ContentBlockId blockId,
) => _write(
  ref,
  container,
  () => ref.read(contentRemoteDatasourceProvider).remove(blockId),
);

/// Remplace la photo de [block] par [fileId] (une retouche), à la même place
/// et avec la même légende.
///
/// Le serveur ne sait pas changer le fichier d'un bloc : on ajoute la photo
/// retouchée, on la met à la place de l'ancienne, puis on retire l'ancienne.
Future<Either<Failure, void>> replaceContentImage(
  WidgetRef ref,
  ContentContainer container,
  ImageBlock block, {
  required StoredFileId fileId,
}) => _write(ref, container, () async {
  final source = ref.read(contentRemoteDatasourceProvider);
  final blocks = await source.blocks(container);
  final added = await source.addImage(
    container,
    fileId: fileId,
    caption: block.caption,
  );
  if (added == null) return null;
  await source.reorder(
    container,
    blockIds: [
      for (final b in blocks) b.id == block.id ? added.id : b.id,
      block.id,
    ],
  );
  return source.remove(block.id);
});

Future<Either<Failure, void>> _write(
  WidgetRef ref,
  ContentContainer container,
  Future<Object?> Function() call,
) async {
  final result = await guard(call);
  if (result.isRight()) ref.invalidate(contentBlocksProvider(container));
  return result.map((_) {});
}
