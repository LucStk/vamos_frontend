// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gps_layer_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(gpsLayerRepository)
final gpsLayerRepositoryProvider = GpsLayerRepositoryProvider._();

final class GpsLayerRepositoryProvider
    extends
        $FunctionalProvider<
          GpsLayerRepository,
          GpsLayerRepository,
          GpsLayerRepository
        >
    with $Provider<GpsLayerRepository> {
  GpsLayerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gpsLayerRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gpsLayerRepositoryHash();

  @$internal
  @override
  $ProviderElement<GpsLayerRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GpsLayerRepository create(Ref ref) {
    return gpsLayerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GpsLayerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GpsLayerRepository>(value),
    );
  }
}

String _$gpsLayerRepositoryHash() =>
    r'842ad3baf4fc7de1897027d807428acd1237f38d';
