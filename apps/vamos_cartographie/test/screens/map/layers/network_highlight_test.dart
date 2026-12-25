import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';

void main() {
  test('archive injoignable : redemandée au prochain réseau allumé', () async {
    var requests = 0;
    final container = ProviderContainer(
      overrides: [
        networkTilesProvider.overrideWith((ref) async {
          requests++;
          return null;
        }),
      ],
    );
    addTearDown(container.dispose);
    final highlight = container.read(highlightedNetworkProvider.notifier);
    container.listen(networkTilesProvider, (_, _) {});

    await container.read(networkTilesProvider.future);
    expect(requests, 1);

    highlight.toggle(NetworkHighlight.bike);
    await container.read(networkTilesProvider.future);
    expect(requests, 2);

    // Éteindre ne redemande rien.
    highlight.toggle(NetworkHighlight.bike);
    await container.read(networkTilesProvider.future);
    expect(requests, 2);
  });
}
