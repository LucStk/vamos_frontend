import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:path_editor/path_editor.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';

part 'network_highlight.g.dart';

/// Les réseaux que les styles de `assets/map/styles/` savent mettre en avant :
/// leurs couches ne s'affichent que si le `global-state` « mobility » vaut
/// [mobility]. En ajouter un, c'est ajouter ces couches aux styles, puis une
/// valeur ici.
enum NetworkHighlight {
  walk(MobilityType.walk),
  bike(MobilityType.bike),
  train(MobilityType.train),
  ferry(MobilityType.boat),
  bus(MobilityType.bus);

  const NetworkHighlight(this.mobility);

  final MobilityType mobility;

  String label(AppLocalizations l10n) => switch (this) {
    walk => l10n.networkWalk,
    bike => l10n.networkBike,
    train => l10n.networkTrain,
    ferry => l10n.networkFerry,
    bus => l10n.networkBus,
  };
}

/// Le réseau mis en avant en exploration. `null` : aucun.
///
/// Pas gardé sur l'appareil : c'est une loupe qu'on pose le temps de
/// chercher, pas un réglage.
@Riverpod(keepAlive: true)
class HighlightedNetwork extends _$HighlightedNetwork {
  @override
  NetworkHighlight? build() => null;

  /// Le réseau déjà mis en avant s'éteint ; un autre prend sa place.
  void toggle(NetworkHighlight network) {
    state = state == network ? null : network;
    if (state == null) return;
    // L'archive n'a pas pu être lue (hors ligne...) : on la redemande, sinon
    // elle manquerait jusqu'au redémarrage de l'app.
    if (ref.read(networkTilesProvider) case AsyncData(value: null)) {
      ref.invalidate(networkTilesProvider);
    }
  }
}
