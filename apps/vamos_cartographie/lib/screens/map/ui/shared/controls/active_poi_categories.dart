import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/trip_discovery_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/data_credit.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/shown_route_chip.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Ce que la carte montre à la demande de la recherche (`SearchPanel`) :
/// l'itinéraire choisi, les voyages des utilisateurs et les catégories de
/// points d'intérêt. Une pastille chacun, à fermer pour le retirer, sur une ligne qui défile si elle
/// dépasse. Au bout, un « i » ouvre le crédit des points d'intérêt. Rien tant
/// que rien n'est choisi.
///
/// À poser sous la barre de recherche ; [_PoiStatus] vient sous la ligne.
class ActivePoiCategories extends ConsumerWidget {
  const ActivePoiCategories({super.key});

  static const _height = 40.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(poiCategoriesProvider);
    final trips = ref.watch(tripsShownProvider);
    final route = ref.watch(shownRouteProvider) != null;
    if (categories.isEmpty && !trips && !route) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        _bar(context, ref, categories, trips: trips, route: route),
        const _PoiStatus(),
      ],
    );
  }

  Widget _bar(
    BuildContext context,
    WidgetRef ref,
    Set<PoiCategory> categories, {
    required bool trips,
    required bool route,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: _height,
      child: Row(
        // Et non `Expanded` : le vide entre la ligne et le « i » doit
        // laisser passer les gestes vers la carte.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 4),
              child: Row(
                spacing: 8,
                children: [
                  if (route)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: const ShownRouteChip(),
                    ),
                  if (trips)
                    InputChip(
                      elevation: 3,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: scheme.surface,
                      avatar: const Icon(Icons.route_outlined),
                      label: Text(context.l10n.tripsLayer),
                      onDeleted: () =>
                          ref.read(tripsShownProvider.notifier).set(false),
                    ),
                  for (final category in categories)
                    InputChip(
                      elevation: 3,
                      // Sans la marge autour : la pastille s'aligne en bas.
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: scheme.surface,
                      avatar: Icon(
                        category.display.icon,
                        color: category.display.color,
                      ),
                      label: Text(category.label(context.l10n)),
                      onDeleted: () => ref
                          .read(poiCategoriesProvider.notifier)
                          .remove(category),
                    ),
                ],
              ),
            ),
          ),
          // Hors du défilement : la source reste toujours accessible.
          if (categories.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Material(
                elevation: 3,
                shape: const CircleBorder(),
                color: scheme.surface,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => showDataCredit(context),
                  child: const SizedBox.square(
                    dimension: _height,
                    child: Icon(Icons.info_outline, size: 22),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ce qui empêche de voir les points d'intérêt ou les voyages choisis : zoom,
/// chargement, erreur. Rien quand tout est montré.
class _PoiStatus extends ConsumerWidget {
  const _PoiStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = _pois(context, ref) ?? _trips(context, ref);
    if (status == null) return const SizedBox.shrink();

    return Material(
      elevation: 2,
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          status,
          style: Theme.of(context).textTheme.labelMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  String? _pois(BuildContext context, WidgetRef ref) {
    if (ref.watch(poiCategoriesProvider).isEmpty) return null;
    final layer = ref.watch(poiLayerProvider);
    return layer.zoomTooLow
        ? context.l10n.poiZoomIn
        : layer.failed
        ? context.l10n.poiLayerUnavailable
        : layer.loading
        ? context.l10n.commonLoading
        : layer.someHidden
        ? context.l10n.poiZoomInForOthers
        : layer.truncated
        ? context.l10n.poiZoomToSeeAll
        : null;
  }

  String? _trips(BuildContext context, WidgetRef ref) {
    if (!ref.watch(tripsShownProvider)) return null;
    final layer = ref.watch(tripDiscoveryProvider);
    return layer.loading
        ? context.l10n.commonLoading
        : layer.failed
        ? context.l10n.tripsLayerUnavailable
        : layer.trips.isEmpty
        ? context.l10n.tripsLayerEmpty
        : null;
  }
}
