import 'package:map_engine/src/mode_engine/slots.dart';

/// Déplacement en cours de la frontière entre la route et le tracé non validé.
///
/// Les deux sont bout à bout : une seule polyligne continue, où la route
/// occupe `0..`[from] et le tracé la prolonge. Glisser le marqueur d'arrivée
/// le long du tracé légitime ce que la frontière dépasse ; la ramener en
/// arrière rendra au tracé ce qu'elle abandonne (pas encore fait).
///
/// Vit le temps du geste : le slot n'est retenu par aucun mode, donc il
/// disparaît de lui-même dès qu'on entre ailleurs.
final class RouteFrontierDrag {
  const RouteFrontierDrag({required this.from, required this.at});

  /// Où l'arrivée était quand le doigt s'est posé.
  final double from;

  /// Où le doigt est, sur la même polyligne.
  final double at;

  RouteFrontierDrag movedTo(double position) =>
      RouteFrontierDrag(from: from, at: position);

  /// Rien à écrire si le doigt est revenu d'où il part.
  bool get moved => (at - from).abs() > 0.001;

  @override
  bool operator ==(Object other) =>
      other is RouteFrontierDrag && other.from == from && other.at == at;

  @override
  int get hashCode => Object.hash(from, at);
}

const routeFrontierSlot = Slot<RouteFrontierDrag>('routeFrontier');
