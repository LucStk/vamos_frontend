import 'package:domain_core/domain_core.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
// Les entrées et les enums du schéma sont générés une fois pour tout le
// projet ; seuls les types du document (le fragment) viennent de la feature.
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/domain_features/content/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';

extension ContentContainerMapper on ContentContainer {
  GContentContainerInput toGql() => GContentContainerInput(
    type: kind.toGql(),
    tripId: tripId.value,
    waypointId: Value.present(waypointId?.value),
    stayId: Value.present(stayId?.value),
    dayOffset: dayOffset,
    spanId: Value.present(spanId?.value),
  );
}

extension ContentContainerKindMapper on ContentContainerKind {
  GContentContainerTypeEnum toGql() => switch (this) {
    ContentContainerKind.trip => GContentContainerTypeEnum.TRIP,
    ContentContainerKind.waypoint => GContentContainerTypeEnum.WAYPOINT,
    ContentContainerKind.day => GContentContainerTypeEnum.DAY,
    ContentContainerKind.run => GContentContainerTypeEnum.RUN,
  };
}

extension GContentBlockDetailsListMapper on Iterable<GContentBlockDetails> {
  /// Les blocs lisibles, dans l'ordre reçu. Ceux que cette version ne sait pas
  /// lire sont écartés plutôt que de faire échouer toute la liste.
  List<ContentBlock> toDomain() => [
    for (final block in this)
      if (block.toDomain() case final b?) b,
  ];
}

extension GContentBlockDetailsMapper on GContentBlockDetails {
  /// Le bloc, ou null si le serveur en décrit un que cette version ne sait pas
  /// lire : un `kind` inconnu vaut mieux ignoré qu'en exception.
  ContentBlock? toDomain() {
    final blockId = ContentBlockId(id);
    switch (kind) {
      case GContentBlockKind.IMAGE:
        final f = file;
        // Une image sans fichier ne devrait pas exister (la contrainte du
        // serveur l'interdit) : on la laisse de côté plutôt que de rendre un
        // bloc vide.
        if (f == null) return null;
        return ImageBlock(
          id: blockId,
          order: order,
          url: f.url,
          filename: f.filename,
          caption: caption,
        );
      case GContentBlockKind.NOTE:
        return NoteBlock(id: blockId, order: order, title: title, text: text);
      default:
        return null;
    }
  }
}
