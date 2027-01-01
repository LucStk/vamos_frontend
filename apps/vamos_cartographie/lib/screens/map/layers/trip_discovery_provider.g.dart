// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_discovery_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Filtres de découverte choisis par l'utilisateur.

@ProviderFor(TripDiscoveryFiltersNotifier)
final tripDiscoveryFiltersProvider = TripDiscoveryFiltersNotifierProvider._();

/// Filtres de découverte choisis par l'utilisateur.
final class TripDiscoveryFiltersNotifierProvider
    extends
        $NotifierProvider<TripDiscoveryFiltersNotifier, TripDiscoveryFilters> {
  /// Filtres de découverte choisis par l'utilisateur.
  TripDiscoveryFiltersNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tripDiscoveryFiltersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tripDiscoveryFiltersNotifierHash();

  @$internal
  @override
  TripDiscoveryFiltersNotifier create() => TripDiscoveryFiltersNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TripDiscoveryFilters value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TripDiscoveryFilters>(value),
    );
  }
}

String _$tripDiscoveryFiltersNotifierHash() =>
    r'9cff3b37fdf12d077d5245661f09d61db519218f';

/// Filtres de découverte choisis par l'utilisateur.

abstract class _$TripDiscoveryFiltersNotifier
    extends $Notifier<TripDiscoveryFilters> {
  TripDiscoveryFilters build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TripDiscoveryFilters, TripDiscoveryFilters>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TripDiscoveryFilters, TripDiscoveryFilters>,
              TripDiscoveryFilters,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Les voyages des utilisateurs sont-ils montrés en exploration ? Non au
/// départ : c'est la recherche qui les demande.

@ProviderFor(TripsShown)
final tripsShownProvider = TripsShownProvider._();

/// Les voyages des utilisateurs sont-ils montrés en exploration ? Non au
/// départ : c'est la recherche qui les demande.
final class TripsShownProvider extends $NotifierProvider<TripsShown, bool> {
  /// Les voyages des utilisateurs sont-ils montrés en exploration ? Non au
  /// départ : c'est la recherche qui les demande.
  TripsShownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tripsShownProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tripsShownHash();

  @$internal
  @override
  TripsShown create() => TripsShown();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$tripsShownHash() => r'419e89182add133c7c772f2c7e27f66aa2837d68';

/// Les voyages des utilisateurs sont-ils montrés en exploration ? Non au
/// départ : c'est la recherche qui les demande.

abstract class _$TripsShown extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// La découverte des voyages sur la carte, montée.
///
/// Tout ce qu'elle fait est dans `MapDiscovery` (`discovery_application`) :
/// ici, elle suit la caméra et lui dit, à chaque arrêt du geste, ce que la
/// carte montre.
///
/// Seulement si on les a demandés ([TripsShown]), et en exploration, la seule
/// vue qui dessine ces voyages : ailleurs (un voyage ouvert, en lecture ou en
/// édition), suivre la caméra ferait une requête au serveur à chaque pan ou
/// zoom, pour rien.

@ProviderFor(TripDiscovery)
final tripDiscoveryProvider = TripDiscoveryProvider._();

/// La découverte des voyages sur la carte, montée.
///
/// Tout ce qu'elle fait est dans `MapDiscovery` (`discovery_application`) :
/// ici, elle suit la caméra et lui dit, à chaque arrêt du geste, ce que la
/// carte montre.
///
/// Seulement si on les a demandés ([TripsShown]), et en exploration, la seule
/// vue qui dessine ces voyages : ailleurs (un voyage ouvert, en lecture ou en
/// édition), suivre la caméra ferait une requête au serveur à chaque pan ou
/// zoom, pour rien.
final class TripDiscoveryProvider
    extends $NotifierProvider<TripDiscovery, TripDiscoveryState> {
  /// La découverte des voyages sur la carte, montée.
  ///
  /// Tout ce qu'elle fait est dans `MapDiscovery` (`discovery_application`) :
  /// ici, elle suit la caméra et lui dit, à chaque arrêt du geste, ce que la
  /// carte montre.
  ///
  /// Seulement si on les a demandés ([TripsShown]), et en exploration, la seule
  /// vue qui dessine ces voyages : ailleurs (un voyage ouvert, en lecture ou en
  /// édition), suivre la caméra ferait une requête au serveur à chaque pan ou
  /// zoom, pour rien.
  TripDiscoveryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tripDiscoveryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tripDiscoveryHash();

  @$internal
  @override
  TripDiscovery create() => TripDiscovery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TripDiscoveryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TripDiscoveryState>(value),
    );
  }
}

String _$tripDiscoveryHash() => r'f9e936ff5b00f99493b45c23192df22451816179';

/// La découverte des voyages sur la carte, montée.
///
/// Tout ce qu'elle fait est dans `MapDiscovery` (`discovery_application`) :
/// ici, elle suit la caméra et lui dit, à chaque arrêt du geste, ce que la
/// carte montre.
///
/// Seulement si on les a demandés ([TripsShown]), et en exploration, la seule
/// vue qui dessine ces voyages : ailleurs (un voyage ouvert, en lecture ou en
/// édition), suivre la caméra ferait une requête au serveur à chaque pan ou
/// zoom, pour rien.

abstract class _$TripDiscovery extends $Notifier<TripDiscoveryState> {
  TripDiscoveryState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TripDiscoveryState, TripDiscoveryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TripDiscoveryState, TripDiscoveryState>,
              TripDiscoveryState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
