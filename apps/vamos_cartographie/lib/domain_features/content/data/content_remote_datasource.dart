import 'package:ferry/ferry.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/content/data/content_mappers.dart';
import 'package:vamos_cartographie/domain_features/content/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';

/// Le contenu ordonné des objets du voyage, côté serveur.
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
    return [
      for (final block in data.contentBlocks)
        if (block.toDomain() case final b?) b,
    ];
  }
}
