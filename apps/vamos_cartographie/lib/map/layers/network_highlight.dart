import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';

part 'network_highlight.g.dart';

/// Les réseaux que les styles de `assets/map/styles/` savent mettre en avant :
/// leurs couches ne s'affichent que si le `global-state` « mobility » vaut
/// [mobility]. En ajouter un, c'est ajouter ces couches aux styles, puis une
/// valeur ici.
enum NetworkHighlight {
  walk(MobilityType.walk, 'GR et sentiers'),
  bike(MobilityType.bike, 'Pistes cyclables'),
  train(MobilityType.train, 'Voies ferrées');

  const NetworkHighlight(this.mobility, this.label);

  final MobilityType mobility;
  final String label;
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
  void toggle(NetworkHighlight network) =>
      state = state == network ? null : network;
}
