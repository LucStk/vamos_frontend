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
    return {
      for (final id
          in ref
              .read(routeSketchesRepositoryProvider)
              .arrangementOf(tripId)
              .hidden)
        Id<StoredSketch>(id),
    };
  }

  /// Masque le calque [id], ou le montre s'il l'était.
  void toggle(Id<StoredSketch> id) {
    state = state.contains(id)
        ? {
            for (final h in state)
              if (h != id) h,
          }
        : {...state, id};
    // Les autres masqués (calques composés) restent ce qu'ils étaient.
    final others = ref
        .read(routeSketchesRepositoryProvider)
        .arrangementOf(tripId)
        .hidden
        .where((h) => h != id.value);
    _arrange(
      ref,
      tripId,
      hidden: {...others, if (state.contains(id)) id.value},
    );
  }
}

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin.
@Riverpod(keepAlive: true)
class LayerOrder extends _$LayerOrder {
  @override
  List<String> build(TripId tripId) {
    ref.watch(storedSketchesProvider(tripId));
    return ref
        .read(routeSketchesRepositoryProvider)
        .arrangementOf(tripId)
        .order;
  }

  /// Range les calques dans l'ordre [ids], du dessus au dessous.
  void set(List<String> ids) {
    state = ids;
    _arrange(ref, tripId, order: ids);
  }
}

/// Envoie le rangement du voyage, en ne changeant que ce qui est donné.
void _arrange(
  Ref ref,
  TripId tripId, {
  List<String>? order,
  Set<String>? hidden,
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

/// [items] du dessus au dessous : ceux que l'utilisateur n'a pas encore
/// rangés, du plus récent au plus ancien, puis les autres, dans son [order].
/// [idOf] : l'id brut d'un calque, esquisse ou composition.
List<T> orderedLayers<T>(
  List<T> items,
  List<String> order,
  String Function(T item) idOf,
) {
  final rank = {for (final (i, id) in order.indexed) id: i};
  final unranked = [
    for (final p in items)
      if (!rank.containsKey(idOf(p))) p,
  ]..sort((a, b) => idOf(b).compareTo(idOf(a)));
  final ranked = [
    for (final p in items)
      if (rank.containsKey(idOf(p))) p,
  ]..sort((a, b) => rank[idOf(a)]!.compareTo(rank[idOf(b)]!));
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
