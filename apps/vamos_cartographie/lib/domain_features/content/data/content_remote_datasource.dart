import 'package:ferry/ferry.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/content/data/content_mappers.dart';
import 'package:vamos_cartographie/domain_features/content/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';

/// Le contenu ordonné des objets du voyage, côté serveur.
///
/// Chaque écriture rend le bloc (ou la liste) tel que le serveur le connaît
/// après coup : c'est cette version qui fait foi.
class ContentRemoteDatasource {
  ContentRemoteDatasource(this.ferryClient);

  final Client ferryClient;

  /// Les blocs de [container], dans l'ordre choisi par l'éditeur.
  ///
  /// Une journée ou un morceau sur lequel rien n'a été écrit n'existe pas côté
  /// serveur : la liste est alors vide, et c'est la bonne réponse.
  Future<List<ContentBlock>> blocks(ContentContainer container) async {
    final data = await ferryClient.execute(
      GContentBlocksReq(vars: GContentBlocksVars(container: container.toGql())),
    );
    return data.contentBlocks.toDomain();
  }

  /// Ajoute une note en fin de liste. Son titre est facultatif.
  Future<ContentBlock?> addNote(
    ContentContainer container, {
    String title = '',
    String text = '',
  }) async {
    final data = await ferryClient.execute(
      GAddContentNoteReq(
        vars: GAddContentNoteVars(
          input: GAddContentNoteInput(
            container: container.toGql(),
            title: title,
            text: text,
          ),
        ),
      ),
    );
    return data.addContentNote.toDomain();
  }

  /// Attache une image déjà envoyée, en fin de liste.
  Future<ContentBlock?> addImage(
    ContentContainer container, {
    required StoredFileId fileId,
    String caption = '',
  }) async {
    final data = await ferryClient.execute(
      GAddContentImageReq(
        vars: GAddContentImageVars(
          input: GAddContentImageInput(
            container: container.toGql(),
            fileId: fileId.value,
            caption: caption,
          ),
        ),
      ),
    );
    return data.addContentImage.toDomain();
  }

  Future<ContentBlock?> setNote(
    ContentBlockId blockId, {
    required String title,
    required String text,
  }) async {
    final data = await ferryClient.execute(
      GSetContentNoteReq(
        vars: GSetContentNoteVars(
          blockId: blockId.value,
          title: title,
          text: text,
        ),
      ),
    );
    return data.setContentNote.toDomain();
  }

  Future<ContentBlock?> setCaption(
    ContentBlockId blockId, {
    required String caption,
  }) async {
    final data = await ferryClient.execute(
      GSetContentCaptionReq(
        vars: GSetContentCaptionVars(
          blockId: blockId.value,
          caption: caption,
        ),
      ),
    );
    return data.setContentCaption.toDomain();
  }

  /// Donne au contenant l'ordre [blockIds] : c'est lui qui désigne la
  /// couverture (première image) et la description (première note).
  Future<List<ContentBlock>> reorder(
    ContentContainer container, {
    required List<ContentBlockId> blockIds,
  }) async {
    final data = await ferryClient.execute(
      GReorderContentReq(
        vars: GReorderContentVars(
          input: GReorderContentInput(
            container: container.toGql(),
            blockIds: [for (final id in blockIds) id.value],
          ),
        ),
      ),
    );
    return data.reorderContent.toDomain();
  }

  /// Retire le bloc. Pour une image, le fichier part avec.
  Future<bool> remove(ContentBlockId blockId) async {
    final data = await ferryClient.execute(
      GRemoveContentBlockReq(
        vars: GRemoveContentBlockVars(blockId: blockId.value),
      ),
    );
    return data.removeContentBlock;
  }
}
