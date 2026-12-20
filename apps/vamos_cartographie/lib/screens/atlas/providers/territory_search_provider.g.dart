// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'territory_search_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recherche d'un territoire par début de nom, pour viser une planche.
///
/// **Sur l'arbre en mémoire** et non plus au serveur : chaque frappe répond
/// tout de suite, sans debounce ni réponse périmée à écarter. Tant que l'arbre
/// n'est pas arrivé, la recherche attend et se refait à son arrivée.

@ProviderFor(TerritorySearch)
final territorySearchProvider = TerritorySearchProvider._();

/// Recherche d'un territoire par début de nom, pour viser une planche.
///
/// **Sur l'arbre en mémoire** et non plus au serveur : chaque frappe répond
/// tout de suite, sans debounce ni réponse périmée à écarter. Tant que l'arbre
/// n'est pas arrivé, la recherche attend et se refait à son arrivée.
final class TerritorySearchProvider
    extends $NotifierProvider<TerritorySearch, TerritorySearchState> {
  /// Recherche d'un territoire par début de nom, pour viser une planche.
  ///
  /// **Sur l'arbre en mémoire** et non plus au serveur : chaque frappe répond
  /// tout de suite, sans debounce ni réponse périmée à écarter. Tant que l'arbre
  /// n'est pas arrivé, la recherche attend et se refait à son arrivée.
  TerritorySearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'territorySearchProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$territorySearchHash();

  @$internal
  @override
  TerritorySearch create() => TerritorySearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TerritorySearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TerritorySearchState>(value),
    );
  }
}

String _$territorySearchHash() => r'1e6f26fc3c26346077b6bc4edd0372a4de0a78b5';

/// Recherche d'un territoire par début de nom, pour viser une planche.
///
/// **Sur l'arbre en mémoire** et non plus au serveur : chaque frappe répond
/// tout de suite, sans debounce ni réponse périmée à écarter. Tant que l'arbre
/// n'est pas arrivé, la recherche attend et se refait à son arrivée.

abstract class _$TerritorySearch extends $Notifier<TerritorySearchState> {
  TerritorySearchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TerritorySearchState, TerritorySearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TerritorySearchState, TerritorySearchState>,
              TerritorySearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
