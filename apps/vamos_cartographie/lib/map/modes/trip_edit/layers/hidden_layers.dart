import 'package:domain_core/domain_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';

part 'hidden_layers.g.dart';

/// Les calques masqués d'un voyage, sur cet appareil seulement : la carte ne
/// les dessine pas, et on ne peut pas les toucher.
@Riverpod(keepAlive: true)
class HiddenLayers extends _$HiddenLayers {
  @override
  Set<Id<StoredSketch>> build(TripId tripId) => const {};

  /// Masque le calque [id], ou le montre s'il l'était.
  void toggle(Id<StoredSketch> id) => state = state.contains(id)
      ? {
          for (final h in state)
            if (h != id) h,
        }
      : {...state, id};
}

/// La barre des calques est ouverte, à gauche de la carte.
@Riverpod(keepAlive: true)
class LayersRailOpen extends _$LayersRailOpen {
  @override
  bool build() => false;

  void toggle() => state = !state;
}
