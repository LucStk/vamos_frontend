import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/domain_features/content/data/content_remote_datasource.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';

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
