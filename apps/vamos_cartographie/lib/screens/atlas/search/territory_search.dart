import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/atlas/providers/atlas_providers.dart';
import 'package:vamos_cartographie/screens/atlas/providers/territory_search_provider.dart';
import 'package:vamos_cartographie/screens/atlas/territory_level_display.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:discovery_application/discovery_application.dart';

/// La barre de recherche de l'Atlas : viser une planche par son nom.
///
/// Elle est en deux morceaux, [TerritorySearchField] et
/// [TerritorySearchResults], parce qu'ils ne vivent pas au même endroit de
/// l'écran : le champ est au-dessus de la planche, les résultats flottent
/// par-dessus. Ils se parlent par `territorySearchProvider`, donc aucun des
/// deux n'a besoin de connaître l'autre.
class TerritorySearchField extends ConsumerStatefulWidget {
  const TerritorySearchField({super.key});

  @override
  ConsumerState<TerritorySearchField> createState() =>
      _TerritorySearchFieldState();
}

class _TerritorySearchFieldState extends ConsumerState<TerritorySearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(territorySearchProvider.notifier).clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final searching = ref.watch(
      territorySearchProvider.select((s) => s.query.isNotEmpty),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: ref.read(territorySearchProvider.notifier).onQueryChanged,
        decoration: InputDecoration(
          isDense: true,
          hintText: context.l10n.territorySearchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searching
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _clear,
                  tooltip: context.l10n.commonClear,
                )
              : null,
        ),
      ),
    );
  }
}

/// Les résultats, posés par-dessus la planche tant qu'on cherche.
///
/// Choisir un territoire en fait le cadre : la planche s'y rend, la
/// bibliothèque suit, et la recherche se referme.
class TerritorySearchResults extends ConsumerWidget {
  const TerritorySearchResults({super.key});

  /// Au-delà, la liste déborderait de la planche.
  static const _maxHeight = 260.0;

  void _aim(WidgetRef ref, BuildContext context, TerritoryHit hit) {
    ref.read(atlasFrameProvider.notifier).enter(hit.id);
    ref.read(territorySearchProvider.notifier).clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = ref.watch(territorySearchProvider);
    if (search.query.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _maxHeight),
        child: _content(context, ref, search),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    TerritorySearchState search,
  ) {
    if (search.status == TerritorySearchStatus.error) {
      return _Line(message: context.l10n.searchUnavailable);
    }
    // La liste précédente reste affichée pendant le chargement : il n'y a un
    // message que quand il n'y a vraiment rien à montrer.
    if (search.hits.isEmpty) {
      return _Line(
        message: search.status == TerritorySearchStatus.loading
            ? context.l10n.searchInProgress
            : context.l10n.territorySearchEmpty,
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: search.hits.length,
      itemBuilder: (context, index) {
        final hit = search.hits[index];
        return ListTile(
          dense: true,
          title: Text(hit.name),
          subtitle: Text(
            hit.parentName == null
                ? hit.level.label(context.l10n)
                : '${hit.level.label(context.l10n)} · ${hit.parentName}',
          ),
          onTap: () => _aim(ref, context, hit),
        );
      },
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        message,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
