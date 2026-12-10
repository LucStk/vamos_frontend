// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hidden_layers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre.

@ProviderFor(HiddenLayers)
final hiddenLayersProvider = HiddenLayersFamily._();

/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre.
final class HiddenLayersProvider
    extends $NotifierProvider<HiddenLayers, Set<Id<StoredSketch>>> {
  /// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
  /// peut pas les toucher. Gardés au serveur, avec leur ordre.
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

String _$hiddenLayersHash() => r'05d6353470e194a81e691f42815595ea1eefcf35';

/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre.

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

  /// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
  /// peut pas les toucher. Gardés au serveur, avec leur ordre.

  HiddenLayersProvider call(TripId tripId) =>
      HiddenLayersProvider._(argument: tripId, from: this);

  @override
  String toString() => r'hiddenLayersProvider';
}

/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre.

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

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin.

@ProviderFor(LayerOrder)
final layerOrderProvider = LayerOrderFamily._();

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin.
final class LayerOrderProvider
    extends $NotifierProvider<LayerOrder, List<Id<StoredSketch>>> {
  /// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
  /// il règle aussi l'ordre de dessin.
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

String _$layerOrderHash() => r'a40bcd7d778833e65b5bd8f0b7700c9f7df97a14';

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin.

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

  /// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
  /// il règle aussi l'ordre de dessin.

  LayerOrderProvider call(TripId tripId) =>
      LayerOrderProvider._(argument: tripId, from: this);

  @override
  String toString() => r'layerOrderProvider';
}

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin.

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

/// Le recalage du tracé en cours est masqué : la carte ne le montre plus,
/// la baguette peut toujours l'appliquer.

@ProviderFor(MatchPreviewHidden)
final matchPreviewHiddenProvider = MatchPreviewHiddenProvider._();

/// Le recalage du tracé en cours est masqué : la carte ne le montre plus,
/// la baguette peut toujours l'appliquer.
final class MatchPreviewHiddenProvider
    extends $NotifierProvider<MatchPreviewHidden, bool> {
  /// Le recalage du tracé en cours est masqué : la carte ne le montre plus,
  /// la baguette peut toujours l'appliquer.
  MatchPreviewHiddenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'matchPreviewHiddenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$matchPreviewHiddenHash();

  @$internal
  @override
  MatchPreviewHidden create() => MatchPreviewHidden();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$matchPreviewHiddenHash() =>
    r'ee0ccb7b4ef8882430601ed7fc71ecde3bd43abd';

/// Le recalage du tracé en cours est masqué : la carte ne le montre plus,
/// la baguette peut toujours l'appliquer.

abstract class _$MatchPreviewHidden extends $Notifier<bool> {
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
