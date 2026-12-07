import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/atlas/providers/atlas_providers.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_summary_card.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';

/// La bibliothèque : les deux tiers inférieurs de l'écran.
///
/// Les mêmes cartes résumé que l'Explorer, une par ligne, à faire défiler. Le
/// numéro de chaque carte est celui de son tracé sur la planche, et **seules
/// les lignes visibles ici sont tracées là-haut** : c'est le défilement qui
/// décide de ce que la carte montre.
///
/// La hauteur de ligne est **fixe** (`itemExtent`), et c'est ce qui rend cette
/// synchronisation tenable : la fenêtre visible se calcule par une division
/// (`visibleRows`) au lieu de demander à chaque ligne si elle est à l'écran.
/// Elle n'est réémise qu'au changement de ligne, pas à chaque pixel.
class TripLibrary extends ConsumerStatefulWidget {
  const TripLibrary({super.key});

  @override
  ConsumerState<TripLibrary> createState() => _TripLibraryState();
}

class _TripLibraryState extends ConsumerState<TripLibrary> {
  /// Une carte résumé (196, comme dans l'Explorer) et l'air entre deux.
  static const _rowHeight = 208.0;

  final _controller = ScrollController();
  double _viewport = 0;

  /// Dernier nombre de lignes signalé : l'arrivée d'une page change la
  /// fenêtre visible autant qu'un défilement.
  int _reported = -1;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_report);
  }

  @override
  void dispose() {
    _controller.removeListener(_report);
    _controller.dispose();
    super.dispose();
  }

  void _report() {
    if (!mounted || !_controller.hasClients || _viewport <= 0) return;
    final window = visibleRows(
      scrollOffset: _controller.offset,
      viewportHeight: _viewport,
      rowHeight: _rowHeight,
      count: ref.read(atlasLibraryProvider).trips.length,
    );
    ref.read(atlasVisibleRowsProvider.notifier).set(window);
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(atlasLibraryProvider);
    final frame = ref.watch(atlasPlateProvider).value?.frame;
    final selection = ref.watch(atlasSelectionProvider);

    if (_reported != library.trips.length) {
      _reported = library.trips.length;
      WidgetsBinding.instance.addPostFrameCallback((_) => _report());
    }

    return Column(
      children: [
        _Header(
          frame: frame,
          selectionCount: selection.length,
          totalCount: library.totalCount,
          loading: library.loading,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // La fenêtre visible dépend de la hauteur disponible : on la
              // retient ici, et on la réémet quand elle change (rotation,
              // clavier) ou quand la liste arrive.
              if (_viewport != constraints.maxHeight) {
                _viewport = constraints.maxHeight;
                WidgetsBinding.instance.addPostFrameCallback((_) => _report());
              }
              // La liste reste montée, même vide. La démonter pour un
              // sablier détache le contrôleur de défilement et la remonter
              // reconstruit tout : c'est ce qui faisait sauter la vue à
              // chaque clic sur la planche. Le sablier se pose par-dessus.
              return Stack(
                children: [
                  ListView.builder(
                    controller: _controller,
                    padding: const EdgeInsets.only(bottom: 12),
                    itemExtent: _rowHeight,
                    itemCount: library.trips.length,
                    itemBuilder: (context, index) => _Row(
                      trip: library.trips[index],
                      number: index + 1,
                    ),
                  ),
                  if (library.trips.isEmpty)
                    Positioned.fill(
                      child: library.loading
                          ? const Center(child: CircularProgressIndicator())
                          : const _Empty(),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.trip, required this.number});

  final VisibleTrip trip;
  final int number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: TripSummaryCard(
        trip: trip,
        badge: number,
        onTap: () => openTripOnMap(context, ref, trip.id),
      ),
    );
  }
}

/// Ce que la planche montre, et combien de voyages y vivent.
class _Header extends StatelessWidget {
  const _Header({
    required this.frame,
    required this.selectionCount,
    required this.totalCount,
    required this.loading,
  });

  final Territory? frame;
  final int selectionCount;
  final int totalCount;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final where = switch (selectionCount) {
      0 => frame?.name ?? '',
      1 => '1 territoire choisi',
      final n => '$n territoires choisis',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              where,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (loading)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Text(
              totalCount == 1 ? '1 voyage' : '$totalCount voyages',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Aucun voyage à cette échelle.\n'
          'Essayez une échelle plus large, ou plus fine.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
