// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_paths.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Ce que dessinent les tuiles de la carte.

@ProviderFor(mapTilesController)
final mapTilesControllerProvider = MapTilesControllerProvider._();

/// Ce que dessinent les tuiles de la carte.

final class MapTilesControllerProvider
    extends
        $FunctionalProvider<
          vt.VectorTileLayerController,
          vt.VectorTileLayerController,
          vt.VectorTileLayerController
        >
    with $Provider<vt.VectorTileLayerController> {
  /// Ce que dessinent les tuiles de la carte.
  MapTilesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mapTilesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mapTilesControllerHash();

  @$internal
  @override
  $ProviderElement<vt.VectorTileLayerController> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  vt.VectorTileLayerController create(Ref ref) {
    return mapTilesController(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(vt.VectorTileLayerController value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<vt.VectorTileLayerController>(value),
    );
  }
}

String _$mapTilesControllerHash() =>
    r'1cb925d173df228005ced87c691469e0064c0212';

/// Les itinéraires ou lignes du réseau [kind] qui passent par [position].

@ProviderFor(routesAt)
final routesAtProvider = RoutesAtFamily._();

/// Les itinéraires ou lignes du réseau [kind] qui passent par [position].

final class RoutesAtProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlaceResult>>,
          List<PlaceResult>,
          FutureOr<List<PlaceResult>>
        >
    with
        $FutureModifier<List<PlaceResult>>,
        $FutureProvider<List<PlaceResult>> {
  /// Les itinéraires ou lignes du réseau [kind] qui passent par [position].
  RoutesAtProvider._({
    required RoutesAtFamily super.from,
    required (LatLng, RouteKind, double) super.argument,
  }) : super(
         retry: null,
         name: r'routesAtProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routesAtHash();

  @override
  String toString() {
    return r'routesAtProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<PlaceResult>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PlaceResult>> create(Ref ref) {
    final argument = this.argument as (LatLng, RouteKind, double);
    return routesAt(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is RoutesAtProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routesAtHash() => r'f6eba1f94c68f464a718c29038489fa73a5bee66';

/// Les itinéraires ou lignes du réseau [kind] qui passent par [position].

final class RoutesAtFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<PlaceResult>>,
          (LatLng, RouteKind, double)
        > {
  RoutesAtFamily._()
    : super(
        retry: null,
        name: r'routesAtProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Les itinéraires ou lignes du réseau [kind] qui passent par [position].

  RoutesAtProvider call(LatLng position, RouteKind kind, double radiusM) =>
      RoutesAtProvider._(argument: (position, kind, radiusM), from: this);

  @override
  String toString() => r'routesAtProvider';
}
