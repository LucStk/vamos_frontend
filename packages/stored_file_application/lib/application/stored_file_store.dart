import 'package:domain_core/domain_core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:stored_file_application/application/owner_index.dart';
import 'package:stored_file_application/domain/domain.dart';

part 'stored_file_store.freezed.dart';

@freezed
abstract class StoredFileStore with _$StoredFileStore {
  const StoredFileStore._();

  const factory StoredFileStore({
    required GraphCollectionStore<StoredFileFields> storedFileStore,
    required OwnerIndex<Id<dynamic>, StoredFileId> ownerIndex,
  }) = _StoredFileStore;

  // Pas de `const` : OwnerIndex n'a pas de constructeur const.
  factory StoredFileStore.initial() => StoredFileStore(
    storedFileStore: const GraphCollectionStore<StoredFileFields>(),
    ownerIndex: OwnerIndex<Id<dynamic>, StoredFileId>(),
  );
}

extension StoredFileStoreActions on StoredFileStore {
  StoredFileStore clear() => StoredFileStore.initial();

  /// Remplace l'état d'un fichier déjà connu (l'index n'en est pas touché,
  /// donc pas de copie).
  StoredFileStore setNode(StoredFileFields value) =>
      copyWith(storedFileStore: storedFileStore.setNode(value));
}

extension StoredFileStoreGetters on StoredFileStore {
  List<StoredFileId> getFromOwner(Id<dynamic> ownerId) =>
      ownerIndex.owneds(ownerId).toList();

  GraphNode<StoredFileFields>? get(StoredFileId id) => storedFileStore.get(id);
}
