// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'territory_search_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recherche d'un territoire par début de nom, pour viser une planche.
///
/// Même mécanique que `UserSearch` : le debounce évite une requête par frappe,
/// et `_requestId` invalide les réponses périmées quand une requête plus
/// récente est partie entre-temps.

@ProviderFor(TerritorySearch)
final territorySearchProvider = TerritorySearchProvider._();

/// Recherche d'un territoire par début de nom, pour viser une planche.
///
/// Même mécanique que `UserSearch` : le debounce évite une requête par frappe,
/// et `_requestId` invalide les réponses périmées quand une requête plus
/// récente est partie entre-temps.
final class TerritorySearchProvider
    extends $NotifierProvider<TerritorySearch, TerritorySearchState> {
  /// Recherche d'un territoire par début de nom, pour viser une planche.
  ///
  /// Même mécanique que `UserSearch` : le debounce évite une requête par frappe,
  /// et `_requestId` invalide les réponses périmées quand une requête plus
  /// récente est partie entre-temps.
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

String _$territorySearchHash() => r'8064293838db01443518cd8ed5f4103b0b49cd87';

/// Recherche d'un territoire par début de nom, pour viser une planche.
///
/// Même mécanique que `UserSearch` : le debounce évite une requête par frappe,
/// et `_requestId` invalide les réponses périmées quand une requête plus
/// récente est partie entre-temps.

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
