import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Les catégories de points d'intérêt affichées sur la carte, choisies dans
/// la recherche (`SearchPanel`) : une pastille chacune, à fermer pour la
/// retirer, sur une ligne qui défile si elle dépasse. À droite de l'écran, un
/// « i » ouvre le crédit des données. Au-dessus, ce qui empêche de voir les points (zoom,
/// chargement, erreur). Rien tant qu'aucune catégorie n'est choisie.
class ActivePoiCategories extends ConsumerWidget {
  const ActivePoiCategories({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(poiCategoriesProvider);
    if (categories.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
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
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Material(
                elevation: 2,
                color: scheme.surface,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    status,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
              ),
            ),
          Row(
            // Et non `Expanded` : le vide entre la ligne et le « i » doit
            // laisser passer les gestes vers la carte.
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 12, right: 4),
                  child: Row(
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
                          onDeleted: () => ref
                              .read(poiCategoriesProvider.notifier)
                              .remove(category),
                        ),
                    ],
                  ),
                ),
              ),
              // Hors du défilement : la source reste toujours accessible.
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 12),
                child: Material(
                  elevation: 3,
                  shape: const CircleBorder(),
                  color: scheme.surface,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _showCredit(context),
                    child: const SizedBox.square(
                      dimension: 40,
                      child: Icon(Icons.info_outline, size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCredit(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(context.l10n.osmAttribution),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.commonClose),
        ),
      ],
    ),
  );
}
