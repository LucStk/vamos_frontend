// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_sketches_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(storedSketchesStore)
final storedSketchesStoreProvider = StoredSketchesStoreProvider._();

final class StoredSketchesStoreProvider
    extends
        $FunctionalProvider<
          StoredSketchesStore,
          StoredSketchesStore,
          StoredSketchesStore
        >
    with $Provider<StoredSketchesStore> {
  StoredSketchesStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storedSketchesStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storedSketchesStoreHash();

  @$internal
  @override
  $ProviderElement<StoredSketchesStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StoredSketchesStore create(Ref ref) {
    return storedSketchesStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StoredSketchesStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StoredSketchesStore>(value),
    );
  }
}

String _$storedSketchesStoreHash() =>
    r'47e3fafe599f0e241d9221fe0b637dcd0c8a2454';

/// Les tracés gardés pour ce voyage, relus depuis l'appareil.
///
/// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
/// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.

@ProviderFor(storedSketches)
final storedSketchesProvider = StoredSketchesFamily._();

/// Les tracés gardés pour ce voyage, relus depuis l'appareil.
///
/// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
/// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.

final class StoredSketchesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StoredSketch>>,
          List<StoredSketch>,
          FutureOr<List<StoredSketch>>
        >
    with
        $FutureModifier<List<StoredSketch>>,
        $FutureProvider<List<StoredSketch>> {
  /// Les tracés gardés pour ce voyage, relus depuis l'appareil.
  ///
  /// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
  /// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.
  StoredSketchesProvider._({
    required StoredSketchesFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'storedSketchesProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$storedSketchesHash();

  @override
  String toString() {
    return r'storedSketchesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<StoredSketch>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StoredSketch>> create(Ref ref) {
    final argument = this.argument as TripId;
    return storedSketches(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StoredSketchesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$storedSketchesHash() => r'161435b7bdab82dffb292843e8084e790f28dd53';

/// Les tracés gardés pour ce voyage, relus depuis l'appareil.
///
/// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
/// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.

final class StoredSketchesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<StoredSketch>>, TripId> {
  StoredSketchesFamily._()
    : super(
        retry: null,
        name: r'storedSketchesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les tracés gardés pour ce voyage, relus depuis l'appareil.
  ///
  /// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
  /// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.

  StoredSketchesProvider call(TripId tripId) =>
      StoredSketchesProvider._(argument: tripId, from: this);

  @override
  String toString() => r'storedSketchesProvider';
}
