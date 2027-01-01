import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/search_panel.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/active_poi_categories.dart';

/// Le haut d'Explorer : une seule barre, du compte (à gauche, qui déplie
/// `AccountPanel`) au bord droit. La toucher ouvre [SearchPanel], dont le
/// champ prend exactement sa place. Dessous, ce que la carte montre à la
/// demande de la recherche.
class ExploreSearchBar extends StatelessWidget {
  const ExploreSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: SearchPanel.margin,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: SearchPanel.maxWidth),
              child: Material(
                elevation: 4,
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: SearchPanel.fieldHeight,
                  child: Row(
                    children: [
                      const AccountPanelButton(elevation: 0),
                      Expanded(
                        child: SearchLauncher(
                          builder: (open) => InkWell(
                            onTap: open,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      context.l10n.placeSearchHint,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.search),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: SearchPanel.maxWidth),
              child: const Align(
                alignment: Alignment.topLeft,
                heightFactor: 1,
                child: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: ActivePoiCategories(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
