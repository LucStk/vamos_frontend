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

/// Sous quel plan le tracé en cours d'édition est gardé.
///
/// Posé au premier enregistrement, ou à la reprise d'un plan existant ; oublié
/// quand le tracé est abandonné ou validé. Un nouveau tracé prend donc un
/// nouveau plan au lieu d'écraser celui d'avant — c'est ce qui permet d'en
/// garder plusieurs sans que l'outil ne sache rien du disque.
///
/// Gardé en vie : il traverse l'édition entière du tracé, et le perdre
/// reviendrait à repartir sur un nouveau plan au prochain geste.

@ProviderFor(DraftPlanIdNotifier)
final draftPlanIdProvider = DraftPlanIdNotifierFamily._();

/// Sous quel plan le tracé en cours d'édition est gardé.
///
/// Posé au premier enregistrement, ou à la reprise d'un plan existant ; oublié
/// quand le tracé est abandonné ou validé. Un nouveau tracé prend donc un
/// nouveau plan au lieu d'écraser celui d'avant — c'est ce qui permet d'en
/// garder plusieurs sans que l'outil ne sache rien du disque.
///
/// Gardé en vie : il traverse l'édition entière du tracé, et le perdre
/// reviendrait à repartir sur un nouveau plan au prochain geste.
final class DraftPlanIdNotifierProvider
    extends $NotifierProvider<DraftPlanIdNotifier, Id<StoredSketch>?> {
  /// Sous quel plan le tracé en cours d'édition est gardé.
  ///
  /// Posé au premier enregistrement, ou à la reprise d'un plan existant ; oublié
  /// quand le tracé est abandonné ou validé. Un nouveau tracé prend donc un
  /// nouveau plan au lieu d'écraser celui d'avant — c'est ce qui permet d'en
  /// garder plusieurs sans que l'outil ne sache rien du disque.
  ///
  /// Gardé en vie : il traverse l'édition entière du tracé, et le perdre
  /// reviendrait à repartir sur un nouveau plan au prochain geste.
  DraftPlanIdNotifierProvider._({
    required DraftPlanIdNotifierFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'draftPlanIdProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$draftPlanIdNotifierHash();

  @override
  String toString() {
    return r'draftPlanIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DraftPlanIdNotifier create() => DraftPlanIdNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Id<StoredSketch>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Id<StoredSketch>?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DraftPlanIdNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$draftPlanIdNotifierHash() =>
    r'6ae5f3859d2363acfb7032811b2c7202767234fb';

/// Sous quel plan le tracé en cours d'édition est gardé.
///
/// Posé au premier enregistrement, ou à la reprise d'un plan existant ; oublié
/// quand le tracé est abandonné ou validé. Un nouveau tracé prend donc un
/// nouveau plan au lieu d'écraser celui d'avant — c'est ce qui permet d'en
/// garder plusieurs sans que l'outil ne sache rien du disque.
///
/// Gardé en vie : il traverse l'édition entière du tracé, et le perdre
/// reviendrait à repartir sur un nouveau plan au prochain geste.

final class DraftPlanIdNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          DraftPlanIdNotifier,
          Id<StoredSketch>?,
          Id<StoredSketch>?,
          Id<StoredSketch>?,
          TripId
        > {
  DraftPlanIdNotifierFamily._()
    : super(
        retry: null,
        name: r'draftPlanIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Sous quel plan le tracé en cours d'édition est gardé.
  ///
  /// Posé au premier enregistrement, ou à la reprise d'un plan existant ; oublié
  /// quand le tracé est abandonné ou validé. Un nouveau tracé prend donc un
  /// nouveau plan au lieu d'écraser celui d'avant — c'est ce qui permet d'en
  /// garder plusieurs sans que l'outil ne sache rien du disque.
  ///
  /// Gardé en vie : il traverse l'édition entière du tracé, et le perdre
  /// reviendrait à repartir sur un nouveau plan au prochain geste.

  DraftPlanIdNotifierProvider call(TripId tripId) =>
      DraftPlanIdNotifierProvider._(argument: tripId, from: this);

  @override
  String toString() => r'draftPlanIdProvider';
}

/// Sous quel plan le tracé en cours d'édition est gardé.
///
/// Posé au premier enregistrement, ou à la reprise d'un plan existant ; oublié
/// quand le tracé est abandonné ou validé. Un nouveau tracé prend donc un
/// nouveau plan au lieu d'écraser celui d'avant — c'est ce qui permet d'en
/// garder plusieurs sans que l'outil ne sache rien du disque.
///
/// Gardé en vie : il traverse l'édition entière du tracé, et le perdre
/// reviendrait à repartir sur un nouveau plan au prochain geste.

abstract class _$DraftPlanIdNotifier extends $Notifier<Id<StoredSketch>?> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  Id<StoredSketch>? build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Id<StoredSketch>?, Id<StoredSketch>?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Id<StoredSketch>?, Id<StoredSketch>?>,
              Id<StoredSketch>?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Les tracés gardés pour ce voyage, relus depuis l'appareil.
///
/// Invalidé par les écritures du tracé (voir `_TripScope`), pour que la carte
/// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.

@ProviderFor(storedSketches)
final storedSketchesProvider = StoredSketchesFamily._();

/// Les tracés gardés pour ce voyage, relus depuis l'appareil.
///
/// Invalidé par les écritures du tracé (voir `_TripScope`), pour que la carte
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
  /// Invalidé par les écritures du tracé (voir `_TripScope`), pour que la carte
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
/// Invalidé par les écritures du tracé (voir `_TripScope`), pour que la carte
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
  /// Invalidé par les écritures du tracé (voir `_TripScope`), pour que la carte
  /// montre ce que le disque contient sans qu'on ait à le lui dire deux fois.

  StoredSketchesProvider call(TripId tripId) =>
      StoredSketchesProvider._(argument: tripId, from: this);

  @override
  String toString() => r'storedSketchesProvider';
}
