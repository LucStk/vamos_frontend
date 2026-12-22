import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Les catégories de points d'intérêt affichées sur la carte, choisies dans
/// la recherche (`SearchPanel`) : une pastille chacune, à fermer pour la
/// retirer. Dessous, ce qui empêche de les voir (zoom, chargement, erreur).
/// Rien tant qu'aucune n'est choisie.
class ActivePoiCategories extends ConsumerWidget {
  const ActivePoiCategories({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(poiCategoriesProvider);
    if (categories.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final layer = ref.watch(poiLayerProvider);

    final status = layer.zoomTooLow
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final category in categories)
                InputChip(
                  elevation: 3,
                  backgroundColor: scheme.surface,
                  avatar: Icon(
                    category.display.icon,
                    color: category.display.color,
                  ),
                  label: Text(category.label(context.l10n)),
                  onDeleted: () =>
                      ref.read(poiCategoriesProvider.notifier).remove(category),
                ),
            ],
          ),
          Material(
            elevation: 2,
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                status ?? context.l10n.osmAttribution,
                style: status == null
                    ? textTheme.labelSmall
                    : textTheme.labelMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
