import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Les catégories de points d'intérêt affichées sur la carte, choisies dans
/// la recherche (`SearchPanel`) : une pastille chacune, à fermer pour la
/// retirer, sur une ligne qui défile si elle dépasse. À droite de l'écran, un
/// « i » ouvre le crédit des données. Rien tant qu'aucune catégorie n'est
/// choisie.
///
/// À poser à droite du bouton du fond de carte : la ligne est moins haute que
/// lui, et [_PoiStatus] flotte au-dessus d'elle, hors de la mise en page. Rien
/// de tout cela ne déplace donc le bouton.
class ActivePoiCategories extends ConsumerWidget {
  const ActivePoiCategories({super.key});

  static const _height = 40.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(poiCategoriesProvider);
    if (categories.isEmpty) return const SizedBox.shrink();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _bar(context, ref, categories),
        const Positioned(
          left: 12,
          right: 12,
          bottom: _height + 8,
          child: Align(alignment: Alignment.bottomLeft, child: _PoiStatus()),
        ),
      ],
    );
  }

  Widget _bar(
    BuildContext context,
    WidgetRef ref,
    Set<PoiCategory> categories,
  ) {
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
              padding: const EdgeInsets.only(left: 12, right: 4),
              child: Row(
                spacing: 8,
                children: [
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

/// Ce qui empêche de voir les points d'intérêt choisis : zoom, chargement,
/// erreur. Rien quand tout est montré.
class _PoiStatus extends ConsumerWidget {
  const _PoiStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(poiCategoriesProvider).isEmpty) {
      return const SizedBox.shrink();
    }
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
}
