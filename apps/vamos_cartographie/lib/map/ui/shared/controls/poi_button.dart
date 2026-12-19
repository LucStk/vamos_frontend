import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/domain_features/geosearch/injection/poi_layer_provider.dart';
import 'package:vamos_cartographie/domain_features/geosearch/presentation/poi_category_display.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Le bouton des points d'intérêt (eau, camping, refuges...) : un appui
/// ouvre le choix des catégories à montrer sur la carte. À côté, une
/// pastille dit ce qui empêche de les voir (zoom, chargement, erreur).
class PoiButton extends ConsumerWidget {
  const PoiButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final active = ref.watch(poiCategoriesProvider).isNotEmpty;
    final layer = ref.watch(poiLayerProvider);

    final status = !active
        ? null
        : layer.zoomTooLow
        ? 'Zoomez pour voir les points d\'intérêt'
        : layer.failed
        ? 'Points d\'intérêt indisponibles'
        : layer.loading
        ? 'Chargement…'
        : layer.truncated
        ? 'Zoomez pour les voir tous'
        : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Tooltip(
          message: 'Points d\'intérêt',
          child: Material(
            elevation: 3,
            shape: const CircleBorder(),
            color: active ? scheme.primary : scheme.surface,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => const _PoiCategorySheet(),
              ),
              child: SizedBox.square(
                dimension: 48,
                child: Icon(
                  Icons.place_outlined,
                  color: active ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
        if (status != null)
          Material(
            elevation: 2,
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                status,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
      ],
    );
  }
}

/// Les catégories, à cocher : chaque appui s'applique aussitôt à la carte.
class _PoiCategorySheet extends ConsumerWidget {
  const _PoiCategorySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(poiCategoriesProvider);
    final notifier = ref.read(poiCategoriesProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Points d\'intérêt',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in PoiCategory.values)
                  FilterChip(
                    avatar: Icon(
                      category.display.icon,
                      color: category.display.color,
                    ),
                    label: Text(category.label(context.l10n)),
                    selected: selected.contains(category),
                    showCheckmark: false,
                    onSelected: (_) => notifier.toggle(category),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Données © les contributeurs d\'OpenStreetMap',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
