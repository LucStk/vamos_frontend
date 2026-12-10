import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';

part 'hidden_layers.g.dart';

/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre.
@Riverpod(keepAlive: true)
class HiddenLayers extends _$HiddenLayers {
  @override
  Set<Id<StoredSketch>> build(TripId tripId) {
    // Relu quand les plans le sont : le rangement arrive avec eux.
    ref.watch(storedSketchesProvider(tripId));
    return ref
        .read(routeSketchesRepositoryProvider)
        .arrangementOf(tripId)
        .hidden;
  }

  /// Masque le calque [id], ou le montre s'il l'était.
  void toggle(Id<StoredSketch> id) {
    state = state.contains(id)
        ? {
            for (final h in state)
              if (h != id) h,
          }
        : {...state, id};
    _arrange(ref, tripId, hidden: state);
  }
}

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin.
@Riverpod(keepAlive: true)
class LayerOrder extends _$LayerOrder {
  @override
  List<Id<StoredSketch>> build(TripId tripId) {
    ref.watch(storedSketchesProvider(tripId));
    return ref
        .read(routeSketchesRepositoryProvider)
        .arrangementOf(tripId)
        .order;
  }

  /// Range les calques dans l'ordre [ids], du dessus au dessous.
  void set(List<Id<StoredSketch>> ids) {
    state = ids;
    _arrange(ref, tripId, order: ids);
  }
}

/// Envoie le rangement du voyage, en ne changeant que ce qui est donné.
void _arrange(
  Ref ref,
  TripId tripId, {
  List<Id<StoredSketch>>? order,
  Set<Id<StoredSketch>>? hidden,
}) {
  final repo = ref.read(routeSketchesRepositoryProvider);
  final current = repo.arrangementOf(tripId);
  repo
      .arrange(tripId, (
        order: order ?? current.order,
        hidden: hidden ?? current.hidden,
      ))
      .catchError(
        (Object e) => debugPrint('Rangement des calques : échec ($e)'),
      );
}

/// [plans] du dessus au dessous : ceux que l'utilisateur n'a pas encore
/// rangés, du plus récent au plus ancien, puis les autres, dans son [order].
List<StoredSketch> orderedLayers(
  List<StoredSketch> plans,
  List<Id<StoredSketch>> order,
) {
  final rank = {for (final (i, id) in order.indexed) id: i};
  final unranked = [
    for (final p in plans)
      if (!rank.containsKey(p.id)) p,
  ]..sort((a, b) => b.id.value.compareTo(a.id.value));
  final ranked = [
    for (final p in plans)
      if (rank.containsKey(p.id)) p,
  ]..sort((a, b) => rank[a.id]!.compareTo(rank[b.id]!));
  return [...unranked, ...ranked];
}

/// Le recalage du tracé en cours est masqué : la carte ne le montre plus,
/// la baguette peut toujours l'appliquer.
@Riverpod(keepAlive: true)
class MatchPreviewHidden extends _$MatchPreviewHidden {
  @override
  bool build() => false;

  void toggle() => state = !state;
}
