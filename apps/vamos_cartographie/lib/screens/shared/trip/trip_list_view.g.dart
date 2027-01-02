// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_list_view.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les voyages en lignes basses sans image, au lieu de cartes : un seul choix
/// pour toutes les collections (Home, profils, Atlas, Découverte).

@ProviderFor(CompactTrips)
final compactTripsProvider = CompactTripsProvider._();

/// Les voyages en lignes basses sans image, au lieu de cartes : un seul choix
/// pour toutes les collections (Home, profils, Atlas, Découverte).
final class CompactTripsProvider extends $NotifierProvider<CompactTrips, bool> {
  /// Les voyages en lignes basses sans image, au lieu de cartes : un seul choix
  /// pour toutes les collections (Home, profils, Atlas, Découverte).
  CompactTripsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'compactTripsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$compactTripsHash();

  @$internal
  @override
  CompactTrips create() => CompactTrips();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$compactTripsHash() => r'8b9f732053905fc62b79c444c086bbd7674c98da';

/// Les voyages en lignes basses sans image, au lieu de cartes : un seul choix
/// pour toutes les collections (Home, profils, Atlas, Découverte).

abstract class _$CompactTrips extends $Notifier<bool> {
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
