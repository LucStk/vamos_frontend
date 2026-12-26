import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:path_editor/path_editor.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';

part 'network_highlight.g.dart';

/// Les réseaux que les styles de `assets/map/styles/` savent mettre en avant :
/// leurs couches ne s'affichent que si le `global-state` « mobility » vaut
/// [mobility]. En ajouter un, c'est ajouter ces couches aux styles, puis une
/// valeur ici.
enum NetworkHighlight {
  walk(MobilityType.walk, RouteKind.hiking),
  bike(MobilityType.bike, RouteKind.bicycle),
  train(MobilityType.train, RouteKind.train),
  ferry(MobilityType.boat, RouteKind.ferry),
  bus(MobilityType.bus, RouteKind.bus);

  const NetworkHighlight(this.mobility, this.routes);

  final MobilityType mobility;

  /// Ses itinéraires ou ses lignes, côté serveur.
  final RouteKind routes;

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

/// Les familles d'itinéraires qu'on peut montrer seules dans leur réseau.
/// [id] est le nom de la famille dans l'archive des réseaux (`[families]` de
/// `tiles/layers.toml`, dans le backend). En ajouter une, c'est l'ajouter
/// là-bas puis ici.
enum ItineraryFamily {
  gr(NetworkHighlight.walk, 'gr'),
  grPays(NetworkHighlight.walk, 'pays'),
  compostelle(NetworkHighlight.walk, 'compostelle'),
  viaFrancigena(NetworkHighlight.walk, 'francigena'),
  europeanPaths(NetworkHighlight.walk, 'europe'),
  euroVelo(NetworkHighlight.bike, 'eurovelo'),
  velodyssee(NetworkHighlight.bike, 'velodyssee'),
  velomaritime(NetworkHighlight.bike, 'velomaritime'),
  loireAVelo(NetworkHighlight.bike, 'loire'),
  viaRhona(NetworkHighlight.bike, 'viarhona'),
  scandiberique(NetworkHighlight.bike, 'scandiberique'),
  veloscenie(NetworkHighlight.bike, 'veloscenie'),
  veloFrancette(NetworkHighlight.bike, 'francette'),
  canalDesDeuxMers(NetworkHighlight.bike, 'deuxmers');

  const ItineraryFamily(this.network, this.id);

  final NetworkHighlight network;
  final String id;

  static List<ItineraryFamily> of(NetworkHighlight? network) => [
    for (final family in values)
      if (family.network == network) family,
  ];

  /// Un nom propre reste tel quel dans toutes les langues.
  String label(AppLocalizations l10n) => switch (this) {
    gr => 'GR',
    grPays => l10n.familyGrPays,
    compostelle => l10n.familyCompostelle,
    viaFrancigena => 'Via Francigena',
    europeanPaths => l10n.familyEuropeanPaths,
    euroVelo => 'EuroVelo',
    velodyssee => 'La Vélodyssée',
    velomaritime => 'La Vélomaritime',
    loireAVelo => 'La Loire à Vélo',
    viaRhona => 'ViaRhôna',
    scandiberique => 'La Scandibérique',
    veloscenie => 'La Véloscénie',
    veloFrancette => 'La Vélo Francette',
    canalDesDeuxMers => 'Canal des 2 Mers',
  };
}

/// La famille montrée seule dans le réseau mis en avant. `null` : toutes.
/// Changer de réseau, ou l'éteindre, y revient.
@Riverpod(keepAlive: true)
class HighlightedFamily extends _$HighlightedFamily {
  @override
  ItineraryFamily? build() {
    ref.watch(highlightedNetworkProvider);
    return null;
  }

  void select(ItineraryFamily? family) => state = family;
}
