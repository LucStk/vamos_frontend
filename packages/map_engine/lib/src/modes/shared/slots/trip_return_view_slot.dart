import 'package:map_engine/src/domain/objects/objects.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';

/// Ce que la lecture du voyage montrait quand on est entré dans l'édition :
/// on le retrouve en la quittant ([TripMode.exit]).
final class TripReturnView {
  const TripReturnView(this.selection);

  /// La fiche ouverte (le voyage, un jour, une étape…), null si aucune.
  final MapObject? selection;

  @override
  bool operator ==(Object other) =>
      other is TripReturnView && other.selection == selection;

  @override
  int get hashCode => selection.hashCode;
}

/// Posé en entrant dans l'édition, gardé par tous les modes de la famille
/// (les outils comme le crayon perdent la sélection), lu et vidé en sortant.
const tripReturnViewSlot = Slot<TripReturnView>('tripReturnView');
