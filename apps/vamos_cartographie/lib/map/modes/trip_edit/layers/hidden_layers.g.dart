// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hidden_layers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les calques masqués d'un voyage, sur cet appareil seulement : la carte ne
/// les dessine pas, et on ne peut pas les toucher.

@ProviderFor(HiddenLayers)
final hiddenLayersProvider = HiddenLayersFamily._();

/// Les calques masqués d'un voyage, sur cet appareil seulement : la carte ne
/// les dessine pas, et on ne peut pas les toucher.
final class HiddenLayersProvider
    extends $NotifierProvider<HiddenLayers, Set<Id<StoredSketch>>> {
  /// Les calques masqués d'un voyage, sur cet appareil seulement : la carte ne
  /// les dessine pas, et on ne peut pas les toucher.
  HiddenLayersProvider._({
    required HiddenLayersFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'hiddenLayersProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$hiddenLayersHash();

  @override
  String toString() {
    return r'hiddenLayersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  HiddenLayers create() => HiddenLayers();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<Id<StoredSketch>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<Id<StoredSketch>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HiddenLayersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$hiddenLayersHash() => r'8ae250432ce9875ec3708fcf4d4364de4a3f7d4f';

/// Les calques masqués d'un voyage, sur cet appareil seulement : la carte ne
/// les dessine pas, et on ne peut pas les toucher.

final class HiddenLayersFamily extends $Family
    with
        $ClassFamilyOverride<
          HiddenLayers,
          Set<Id<StoredSketch>>,
          Set<Id<StoredSketch>>,
          Set<Id<StoredSketch>>,
          TripId
        > {
  HiddenLayersFamily._()
    : super(
        retry: null,
        name: r'hiddenLayersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les calques masqués d'un voyage, sur cet appareil seulement : la carte ne
  /// les dessine pas, et on ne peut pas les toucher.

  HiddenLayersProvider call(TripId tripId) =>
      HiddenLayersProvider._(argument: tripId, from: this);

  @override
  String toString() => r'hiddenLayersProvider';
}

/// Les calques masqués d'un voyage, sur cet appareil seulement : la carte ne
/// les dessine pas, et on ne peut pas les toucher.

abstract class _$HiddenLayers extends $Notifier<Set<Id<StoredSketch>>> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  Set<Id<StoredSketch>> build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<Id<StoredSketch>>, Set<Id<StoredSketch>>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<Id<StoredSketch>>, Set<Id<StoredSketch>>>,
              Set<Id<StoredSketch>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// La barre des calques est ouverte, à gauche de la carte.

@ProviderFor(LayersRailOpen)
final layersRailOpenProvider = LayersRailOpenProvider._();

/// La barre des calques est ouverte, à gauche de la carte.
final class LayersRailOpenProvider
    extends $NotifierProvider<LayersRailOpen, bool> {
  /// La barre des calques est ouverte, à gauche de la carte.
  LayersRailOpenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'layersRailOpenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$layersRailOpenHash();

  @$internal
  @override
  LayersRailOpen create() => LayersRailOpen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$layersRailOpenHash() => r'6ebb884cb8029ef12d25357f085cfba60c6ac74e';

/// La barre des calques est ouverte, à gauche de la carte.

abstract class _$LayersRailOpen extends $Notifier<bool> {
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
