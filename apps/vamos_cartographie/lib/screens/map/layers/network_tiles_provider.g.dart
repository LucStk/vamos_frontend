// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_tiles_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'archive des réseaux (source `reseaux` des styles) : les véloroutes, rails,
/// ferries et bus d'Europe. `null` si elle n'est pas publiée ou injoignable : la
/// carte se contente alors des véloroutes et des rails d'OpenFreeMap.

@ProviderFor(networkTiles)
final networkTilesProvider = NetworkTilesProvider._();

/// L'archive des réseaux (source `reseaux` des styles) : les véloroutes, rails,
/// ferries et bus d'Europe. `null` si elle n'est pas publiée ou injoignable : la
/// carte se contente alors des véloroutes et des rails d'OpenFreeMap.

final class NetworkTilesProvider
    extends
        $FunctionalProvider<
          AsyncValue<vt.VectorTileProvider?>,
          vt.VectorTileProvider?,
          FutureOr<vt.VectorTileProvider?>
        >
    with
        $FutureModifier<vt.VectorTileProvider?>,
        $FutureProvider<vt.VectorTileProvider?> {
  /// L'archive des réseaux (source `reseaux` des styles) : les véloroutes, rails,
  /// ferries et bus d'Europe. `null` si elle n'est pas publiée ou injoignable : la
  /// carte se contente alors des véloroutes et des rails d'OpenFreeMap.
  NetworkTilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkTilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkTilesHash();

  @$internal
  @override
  $FutureProviderElement<vt.VectorTileProvider?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<vt.VectorTileProvider?> create(Ref ref) {
    return networkTiles(ref);
  }
}

String _$networkTilesHash() => r'c055eba752ee45ad6364f8976ac0cac1535ffef5';

/// Les sources de tuiles du fond choisi, avec l'archive des réseaux. La même
/// instance tant que rien ne change : la carte recharge tout sinon.

@ProviderFor(tileProvidersWithNetworks)
final tileProvidersWithNetworksProvider = TileProvidersWithNetworksProvider._();

/// Les sources de tuiles du fond choisi, avec l'archive des réseaux. La même
/// instance tant que rien ne change : la carte recharge tout sinon.

final class TileProvidersWithNetworksProvider
    extends
        $FunctionalProvider<
          vt.TileProviders?,
          vt.TileProviders?,
          vt.TileProviders?
        >
    with $Provider<vt.TileProviders?> {
  /// Les sources de tuiles du fond choisi, avec l'archive des réseaux. La même
  /// instance tant que rien ne change : la carte recharge tout sinon.
  TileProvidersWithNetworksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tileProvidersWithNetworksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tileProvidersWithNetworksHash();

  @$internal
  @override
  $ProviderElement<vt.TileProviders?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  vt.TileProviders? create(Ref ref) {
    return tileProvidersWithNetworks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(vt.TileProviders? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<vt.TileProviders?>(value),
    );
  }
}

String _$tileProvidersWithNetworksHash() =>
    r'94be8f512349debd0ac12f413a819a4f634886b3';
