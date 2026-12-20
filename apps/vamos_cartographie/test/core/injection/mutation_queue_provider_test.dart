import 'package:domain_core/domain_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_editor/path_editor.dart';
import 'package:riverpod/riverpod.dart';
import 'package:vamos_cartographie/core/injection/mutation_queue_provider.dart';

void main() {
  test(
    'la file de mutations prend la clé des calques, pas seulement un Id',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final queue = container.read(mutationQueueProvider);

      // La clé que `LayersStoreEditor` donne à ses lectures et écritures.
      final key = (LayersStore, Id<Object>('trip-1'));

      expect(await queue.enqueue(key, () async => 1), 1);
      expect(await queue.enqueue(Id<Object>('trip-1'), () async => 2), 2);
    },
  );
}
