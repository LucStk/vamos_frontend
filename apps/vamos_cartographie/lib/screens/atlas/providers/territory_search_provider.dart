import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/atlas/providers/atlas_providers.dart';
import 'package:discovery_application/discovery_application.dart';

part 'territory_search_provider.g.dart';

enum TerritorySearchStatus { idle, loading, data, error }

final class TerritorySearchState {
  const TerritorySearchState({
    this.status = TerritorySearchStatus.idle,
    this.query = '',
    this.hits = const [],
  });

  final TerritorySearchStatus status;

  /// Préfixe (sans espaces autour) auquel correspondent [hits].
  final String query;
  final List<TerritoryHit> hits;
}

/// Recherche d'un territoire par début de nom, pour viser une planche.
///
/// **Sur l'arbre en mémoire** et non plus au serveur : chaque frappe répond
/// tout de suite, sans debounce ni réponse périmée à écarter. Tant que l'arbre
/// n'est pas arrivé, la recherche attend et se refait à son arrivée.
@riverpod
class TerritorySearch extends _$TerritorySearch {
  static const _pageSize = 20;

  @override
  TerritorySearchState build() {
    ref.listen(territoryAtlasProvider, (_, _) => _run(state.query));
    return const TerritorySearchState();
  }

  /// À brancher sur `TextField.onChanged`.
  void onQueryChanged(String text) => _run(text.trim());

  void clear() => state = const TerritorySearchState();

  void _run(String query) {
    if (query.isEmpty) return clear();
    state = switch (ref.read(territoryAtlasProvider)) {
      AsyncData(value: final atlas) => TerritorySearchState(
        status: TerritorySearchStatus.data,
        query: query,
        hits: [
          for (final t in atlas.search(query, limit: _pageSize))
            TerritoryHit(
              id: t.id,
              name: t.name,
              level: t.level,
              parentName: t.parentId == null
                  ? null
                  : atlas.find(t.parentId!)?.name,
            ),
        ],
      ),
      AsyncError() => TerritorySearchState(
        status: TerritorySearchStatus.error,
        query: query,
      ),
      _ => TerritorySearchState(
        status: TerritorySearchStatus.loading,
        query: query,
      ),
    };
  }
}
