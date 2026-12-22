// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'poi_layer_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les catégories de points d'intérêt affichées sur la carte. Aucune au
/// départ : la couche ne demande rien tant qu'on n'en a pas choisi.

@ProviderFor(PoiCategories)
final poiCategoriesProvider = PoiCategoriesProvider._();

/// Les catégories de points d'intérêt affichées sur la carte. Aucune au
/// départ : la couche ne demande rien tant qu'on n'en a pas choisi.
final class PoiCategoriesProvider
    extends $NotifierProvider<PoiCategories, Set<PoiCategory>> {
  /// Les catégories de points d'intérêt affichées sur la carte. Aucune au
  /// départ : la couche ne demande rien tant qu'on n'en a pas choisi.
  PoiCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'poiCategoriesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$poiCategoriesHash();

  @$internal
  @override
  PoiCategories create() => PoiCategories();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<PoiCategory> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<PoiCategory>>(value),
    );
  }
}

String _$poiCategoriesHash() => r'03216a7859bd3c6649799075b1fcc803c55544a9';

/// Les catégories de points d'intérêt affichées sur la carte. Aucune au
/// départ : la couche ne demande rien tant qu'on n'en a pas choisi.

abstract class _$PoiCategories extends $Notifier<Set<PoiCategory>> {
  Set<PoiCategory> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<PoiCategory>, Set<PoiCategory>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<PoiCategory>, Set<PoiCategory>>,
              Set<PoiCategory>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Suit la caméra en exploration : à chaque arrêt du geste, si la vue sort
/// de la zone déjà chargée, demande au serveur les points d'intérêt d'une
/// zone deux fois plus grande que la vue ([PoiArea.around]).
///
/// Comme la découverte des voyages, seulement en exploration : ailleurs,
/// suivre la caméra ferait des requêtes pour rien.

@ProviderFor(PoiLayer)
final poiLayerProvider = PoiLayerProvider._();

/// Suit la caméra en exploration : à chaque arrêt du geste, si la vue sort
/// de la zone déjà chargée, demande au serveur les points d'intérêt d'une
/// zone deux fois plus grande que la vue ([PoiArea.around]).
///
/// Comme la découverte des voyages, seulement en exploration : ailleurs,
/// suivre la caméra ferait des requêtes pour rien.
final class PoiLayerProvider
    extends $NotifierProvider<PoiLayer, PoiLayerState> {
  /// Suit la caméra en exploration : à chaque arrêt du geste, si la vue sort
  /// de la zone déjà chargée, demande au serveur les points d'intérêt d'une
  /// zone deux fois plus grande que la vue ([PoiArea.around]).
  ///
  /// Comme la découverte des voyages, seulement en exploration : ailleurs,
  /// suivre la caméra ferait des requêtes pour rien.
  PoiLayerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'poiLayerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$poiLayerHash();

  @$internal
  @override
  PoiLayer create() => PoiLayer();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PoiLayerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PoiLayerState>(value),
    );
  }
}

String _$poiLayerHash() => r'baffa5b8e7132186f35e46be8b0985f42638a07b';

/// Suit la caméra en exploration : à chaque arrêt du geste, si la vue sort
/// de la zone déjà chargée, demande au serveur les points d'intérêt d'une
/// zone deux fois plus grande que la vue ([PoiArea.around]).
///
/// Comme la découverte des voyages, seulement en exploration : ailleurs,
/// suivre la caméra ferait des requêtes pour rien.

abstract class _$PoiLayer extends $Notifier<PoiLayerState> {
  PoiLayerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PoiLayerState, PoiLayerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PoiLayerState, PoiLayerState>,
              PoiLayerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
