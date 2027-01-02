import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

part 'trip_list_view.g.dart';

/// Les voyages en lignes basses sans image, au lieu de cartes : un seul choix
/// pour toutes les collections (Home, profils, Atlas, Découverte).
@Riverpod(keepAlive: true)
class CompactTrips extends _$CompactTrips {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

/// Passe des cartes aux lignes, et retour.
class CompactTripsButton extends ConsumerWidget {
  const CompactTripsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = ref.watch(compactTripsProvider);
    return IconButton(
      tooltip: compact
          ? context.l10n.tripsShowCards
          : context.l10n.tripsShowCompactList,
      // L'icône montre la présentation où l'appui mène.
      icon: Icon(
        compact ? Icons.grid_view_outlined : Icons.view_agenda_outlined,
      ),
      onPressed: ref.read(compactTripsProvider.notifier).toggle,
    );
  }
}

/// Hauteur d'une ligne de grille, l'air sous elle compris.
double tripRowExtent(SliverGridDelegateWithFixedCrossAxisCount grid) =>
    grid.mainAxisExtent! + grid.mainAxisSpacing;

/// Amène la ligne du voyage [index] en haut de la liste, sous sa marge [top].
void jumpToTrip(
  ScrollController controller,
  int index, {
  required SliverGridDelegateWithFixedCrossAxisCount grid,
  required double top,
}) {
  final row = index ~/ grid.crossAxisCount;
  controller.jumpTo(
    row == 0
        ? 0
        : math.min(
            top + row * tripRowExtent(grid),
            controller.position.maxScrollExtent,
          ),
  );
}
