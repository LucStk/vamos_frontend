// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_item_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pinItem)
final pinItemProvider = PinItemFamily._();

final class PinItemProvider
    extends $FunctionalProvider<PinItem, PinItem, PinItem>
    with $Provider<PinItem> {
  PinItemProvider._({
    required PinItemFamily super.from,
    required (TripId, PinId, MapCameraReader) super.argument,
  }) : super(
         retry: null,
         name: r'pinItemProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pinItemHash();

  @override
  String toString() {
    return r'pinItemProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<PinItem> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PinItem create(Ref ref) {
    final argument = this.argument as (TripId, PinId, MapCameraReader);
    return pinItem(ref, argument.$1, argument.$2, argument.$3);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PinItem value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PinItem>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PinItemProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pinItemHash() => r'e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3';

final class PinItemFamily extends $Family
    with
        $FunctionalFamilyOverride<PinItem, (TripId, PinId, MapCameraReader)> {
  PinItemFamily._()
    : super(
        retry: null,
        name: r'pinItemProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  PinItemProvider call(
    TripId tripId,
    PinId id,
    MapCameraReader cameraReader,
  ) => PinItemProvider._(argument: (tripId, id, cameraReader), from: this);

  @override
  String toString() => r'pinItemProvider';
}

@ProviderFor(allPinItem)
final allPinItemProvider = AllPinItemFamily._();

final class AllPinItemProvider
    extends
        $FunctionalProvider<List<PointItem>, List<PointItem>, List<PointItem>>
    with $Provider<List<PointItem>> {
  AllPinItemProvider._({
    required AllPinItemFamily super.from,
    required (TripId, MapCameraReader) super.argument,
  }) : super(
         retry: null,
         name: r'allPinItemProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$allPinItemHash();

  @override
  String toString() {
    return r'allPinItemProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<PointItem>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<PointItem> create(Ref ref) {
    final argument = this.argument as (TripId, MapCameraReader);
    return allPinItem(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PointItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PointItem>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AllPinItemProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$allPinItemHash() => r'f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4';

final class AllPinItemFamily extends $Family
    with $FunctionalFamilyOverride<List<PointItem>, (TripId, MapCameraReader)> {
  AllPinItemFamily._()
    : super(
        retry: null,
        name: r'allPinItemProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  AllPinItemProvider call(TripId tripId, MapCameraReader camera) =>
      AllPinItemProvider._(argument: (tripId, camera), from: this);

  @override
  String toString() => r'allPinItemProvider';
}
