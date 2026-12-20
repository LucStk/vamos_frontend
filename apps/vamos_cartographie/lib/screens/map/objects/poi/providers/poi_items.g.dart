// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'poi_items.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les points d'intérêt chargés pour la vue (exploration).

@ProviderFor(poiItems)
final poiItemsProvider = PoiItemsFamily._();

/// Les points d'intérêt chargés pour la vue (exploration).

final class PoiItemsProvider
    extends $FunctionalProvider<List<PoiItem>, List<PoiItem>, List<PoiItem>>
    with $Provider<List<PoiItem>> {
  /// Les points d'intérêt chargés pour la vue (exploration).
  PoiItemsProvider._({
    required PoiItemsFamily super.from,
    required MapCameraReader super.argument,
  }) : super(
         retry: null,
         name: r'poiItemsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$poiItemsHash();

  @override
  String toString() {
    return r'poiItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<PoiItem>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<PoiItem> create(Ref ref) {
    final argument = this.argument as MapCameraReader;
    return poiItems(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PoiItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PoiItem>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PoiItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$poiItemsHash() => r'b7ca77fcf85a3535e87be3e87315ebac26fb86e4';

/// Les points d'intérêt chargés pour la vue (exploration).

final class PoiItemsFamily extends $Family
    with $FunctionalFamilyOverride<List<PoiItem>, MapCameraReader> {
  PoiItemsFamily._()
    : super(
        retry: null,
        name: r'poiItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les points d'intérêt chargés pour la vue (exploration).

  PoiItemsProvider call(MapCameraReader camera) =>
      PoiItemsProvider._(argument: camera, from: this);

  @override
  String toString() => r'poiItemsProvider';
}
