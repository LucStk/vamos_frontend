import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/recent_searches_provider.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/route_display.dart';

/// Ce que la recherche propose avant qu'on ait tapé : les dernières
/// recherches, puis ce que la carte peut montrer autour d'elle — les voyages
/// des utilisateurs et les catégories de points d'intérêt.
///
/// [onTripsSelected] et [onCategorySelected] sont nuls quand la carte ne
/// montre ni les uns ni les autres (hors exploration).
class SearchSuggestions extends ConsumerWidget {
  const SearchSuggestions({
    super.key,
    required this.onPlaceSelected,
    this.onTripsSelected,
    this.onCategorySelected,
  });

  final ValueChanged<PlaceResult> onPlaceSelected;
  final VoidCallback? onTripsSelected;
  final ValueChanged<PoiCategory>? onCategorySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recents = ref.watch(recentSearchesProvider);
    final onTrips = onTripsSelected;
    final onCategory = onCategorySelected;
    if (recents.isEmpty && onTrips == null && onCategory == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        elevation: 3,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            if (recents.isNotEmpty) ...[
              _Title(
                l10n.searchRecent,
                trailing: TextButton(
                  onPressed: ref.read(recentSearchesProvider.notifier).clear,
                  child: Text(l10n.commonClear),
                ),
              ),
              for (final place in recents)
                _Line(
                  icon: place.isRoute ? place.routeDisplay.icon : Icons.history,
                  text: place.name,
                  detail: place.subtitle,
                  onTap: () => onPlaceSelected(place),
                ),
            ],
            if (onTrips != null || onCategory != null) _Title(l10n.searchHere),
            if (onTrips != null)
              _Line(
                icon: Icons.route_outlined,
                text: l10n.searchTripsHere,
                onTap: onTrips,
              ),
            if (onCategory != null)
              // Une ligne qui défile : tout reste visible au-dessus du clavier.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Row(
                  spacing: 8,
                  children: [
                    for (final category in PoiCategory.values)
                      ActionChip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        avatar: Icon(
                          category.display.icon,
                          color: category.display.color,
                        ),
                        label: Text(category.label(l10n)),
                        onPressed: () => onCategory(category),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
    child: SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.labelLarge),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

/// Une proposition, sur une seule ligne : le panneau doit tenir au-dessus du
/// clavier.
class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.text,
    required this.onTap,
    this.detail = '',
  });

  final IconData icon;
  final String text;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      minTileHeight: 40,
      leading: Icon(icon),
      title: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (detail.isNotEmpty)
              TextSpan(
                text: '  $detail',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
    );
  }
}
