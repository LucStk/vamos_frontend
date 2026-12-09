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

/// L'ordre des calques d'un voyage que l'utilisateur a choisi, du dessus au
/// dessous, sur cet appareil seulement.

@ProviderFor(LayerOrder)
final layerOrderProvider = LayerOrderFamily._();

/// L'ordre des calques d'un voyage que l'utilisateur a choisi, du dessus au
/// dessous, sur cet appareil seulement.
final class LayerOrderProvider
    extends $NotifierProvider<LayerOrder, List<Id<StoredSketch>>> {
  /// L'ordre des calques d'un voyage que l'utilisateur a choisi, du dessus au
  /// dessous, sur cet appareil seulement.
  LayerOrderProvider._({
    required LayerOrderFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'layerOrderProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$layerOrderHash();

  @override
  String toString() {
    return r'layerOrderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LayerOrder create() => LayerOrder();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Id<StoredSketch>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Id<StoredSketch>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LayerOrderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$layerOrderHash() => r'c8f84d6502b346abbc70e9101cff65ee9057553c';

/// L'ordre des calques d'un voyage que l'utilisateur a choisi, du dessus au
/// dessous, sur cet appareil seulement.

final class LayerOrderFamily extends $Family
    with
        $ClassFamilyOverride<
          LayerOrder,
          List<Id<StoredSketch>>,
          List<Id<StoredSketch>>,
          List<Id<StoredSketch>>,
          TripId
        > {
  LayerOrderFamily._()
    : super(
        retry: null,
        name: r'layerOrderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// L'ordre des calques d'un voyage que l'utilisateur a choisi, du dessus au
  /// dessous, sur cet appareil seulement.

  LayerOrderProvider call(TripId tripId) =>
      LayerOrderProvider._(argument: tripId, from: this);

  @override
  String toString() => r'layerOrderProvider';
}

/// L'ordre des calques d'un voyage que l'utilisateur a choisi, du dessus au
/// dessous, sur cet appareil seulement.

abstract class _$LayerOrder extends $Notifier<List<Id<StoredSketch>>> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  List<Id<StoredSketch>> build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<List<Id<StoredSketch>>, List<Id<StoredSketch>>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Id<StoredSketch>>, List<Id<StoredSketch>>>,
              List<Id<StoredSketch>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
