import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/atlas/providers/atlas_repository_provider.dart';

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
/// Même mécanique que `UserSearch` : le debounce évite une requête par frappe,
/// et `_requestId` invalide les réponses périmées quand une requête plus
/// récente est partie entre-temps.
@riverpod
class TerritorySearch extends _$TerritorySearch {
  static const _debounce = Duration(milliseconds: 250);
  static const _pageSize = 20;

  Timer? _timer;
  int _requestId = 0;

  @override
  TerritorySearchState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _requestId++; // invalide toute réponse encore en vol
    });
    return const TerritorySearchState();
  }

  /// À brancher sur `TextField.onChanged`.
  void onQueryChanged(String text) {
    _timer?.cancel();
    final query = text.trim();

    if (query.isEmpty) {
      clear();
      return;
    }
    // Même préfixe qu'avant (espace ajouté, frappe annulée) : rien à refaire.
    if (query == state.query && state.status != TerritorySearchStatus.error) {
      return;
    }
    _timer = Timer(_debounce, () => _run(query));
  }

  void clear() {
    _timer?.cancel();
    _requestId++;
    state = const TerritorySearchState();
  }

  Future<void> _run(String query) async {
    final id = ++_requestId;
    // Les anciens résultats restent affichés pendant le chargement : pas de
    // clignotement entre deux frappes.
    state = TerritorySearchState(
      status: TerritorySearchStatus.loading,
      query: query,
      hits: state.hits,
    );

    final result = await ref
        .read(atlasRepositoryProvider)
        .searchTerritories(query, limit: _pageSize);
    if (id != _requestId) return;

    state = result.fold(
      (_) => TerritorySearchState(
        status: TerritorySearchStatus.error,
        query: query,
      ),
      (hits) => TerritorySearchState(
        status: TerritorySearchStatus.data,
        query: query,
        hits: hits,
      ),
    );
  }
}
