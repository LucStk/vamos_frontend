// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hidden_layers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre ; ils se
/// changent par [LayerEditor].

@ProviderFor(hiddenLayers)
final hiddenLayersProvider = HiddenLayersFamily._();

/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre ; ils se
/// changent par [LayerEditor].

final class HiddenLayersProvider
    extends
        $FunctionalProvider<
          Set<Id<StoredSketch>>,
          Set<Id<StoredSketch>>,
          Set<Id<StoredSketch>>
        >
    with $Provider<Set<Id<StoredSketch>>> {
  /// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
  /// peut pas les toucher. Gardés au serveur, avec leur ordre ; ils se
  /// changent par [LayerEditor].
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
  $ProviderElement<Set<Id<StoredSketch>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Set<Id<StoredSketch>> create(Ref ref) {
    final argument = this.argument as TripId;
    return hiddenLayers(ref, argument);
  }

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

String _$hiddenLayersHash() => r'c159fddb5f781045d3e565047882627310e5508d';

/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre ; ils se
/// changent par [LayerEditor].

final class HiddenLayersFamily extends $Family
    with $FunctionalFamilyOverride<Set<Id<StoredSketch>>, TripId> {
  HiddenLayersFamily._()
    : super(
        retry: null,
        name: r'hiddenLayersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
  /// peut pas les toucher. Gardés au serveur, avec leur ordre ; ils se
  /// changent par [LayerEditor].

  HiddenLayersProvider call(TripId tripId) =>
      HiddenLayersProvider._(argument: tripId, from: this);

  @override
  String toString() => r'hiddenLayersProvider';
}

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin. Il se change par [LayerEditor].

@ProviderFor(layerOrder)
final layerOrderProvider = LayerOrderFamily._();

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin. Il se change par [LayerEditor].

final class LayerOrderProvider
    extends $FunctionalProvider<List<String>, List<String>, List<String>>
    with $Provider<List<String>> {
  /// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
  /// il règle aussi l'ordre de dessin. Il se change par [LayerEditor].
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
  $ProviderElement<List<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<String> create(Ref ref) {
    final argument = this.argument as TripId;
    return layerOrder(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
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

String _$layerOrderHash() => r'3765d0f946d6b871e27a10509ea8419bdfc1ced5';

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin. Il se change par [LayerEditor].

final class LayerOrderFamily extends $Family
    with $FunctionalFamilyOverride<List<String>, TripId> {
  LayerOrderFamily._()
    : super(
        retry: null,
        name: r'layerOrderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
  /// il règle aussi l'ordre de dessin. Il se change par [LayerEditor].

  LayerOrderProvider call(TripId tripId) =>
      LayerOrderProvider._(argument: tripId, from: this);

  @override
  String toString() => r'layerOrderProvider';
}

/// Les dossiers de calques d'un voyage. Gardés au serveur, avec l'ordre ;
/// ils se changent par [LayerEditor].

@ProviderFor(layerFolders)
final layerFoldersProvider = LayerFoldersFamily._();

/// Les dossiers de calques d'un voyage. Gardés au serveur, avec l'ordre ;
/// ils se changent par [LayerEditor].

final class LayerFoldersProvider
    extends
        $FunctionalProvider<
          List<LayerFolder>,
          List<LayerFolder>,
          List<LayerFolder>
        >
    with $Provider<List<LayerFolder>> {
  /// Les dossiers de calques d'un voyage. Gardés au serveur, avec l'ordre ;
  /// ils se changent par [LayerEditor].
  LayerFoldersProvider._({
    required LayerFoldersFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'layerFoldersProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$layerFoldersHash();

  @override
  String toString() {
    return r'layerFoldersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<LayerFolder>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<LayerFolder> create(Ref ref) {
    final argument = this.argument as TripId;
    return layerFolders(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LayerFolder> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LayerFolder>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LayerFoldersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$layerFoldersHash() => r'6d682a11c899593284d2ab02182d696d13230612';

/// Les dossiers de calques d'un voyage. Gardés au serveur, avec l'ordre ;
/// ils se changent par [LayerEditor].

final class LayerFoldersFamily extends $Family
    with $FunctionalFamilyOverride<List<LayerFolder>, TripId> {
  LayerFoldersFamily._()
    : super(
        retry: null,
        name: r'layerFoldersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les dossiers de calques d'un voyage. Gardés au serveur, avec l'ordre ;
  /// ils se changent par [LayerEditor].

  LayerFoldersProvider call(TripId tripId) =>
      LayerFoldersProvider._(argument: tripId, from: this);

  @override
  String toString() => r'layerFoldersProvider';
}

/// La gestion des calques du voyage [tripId] : les ranger, les masquer, les
/// composer.

@ProviderFor(layerEditor)
final layerEditorProvider = LayerEditorFamily._();

/// La gestion des calques du voyage [tripId] : les ranger, les masquer, les
/// composer.

final class LayerEditorProvider
    extends
        $FunctionalProvider<
          LayerEditor<TripId>,
          LayerEditor<TripId>,
          LayerEditor<TripId>
        >
    with $Provider<LayerEditor<TripId>> {
  /// La gestion des calques du voyage [tripId] : les ranger, les masquer, les
  /// composer.
  LayerEditorProvider._({
    required LayerEditorFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'layerEditorProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$layerEditorHash();

  @override
  String toString() {
    return r'layerEditorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<LayerEditor<TripId>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LayerEditor<TripId> create(Ref ref) {
    final argument = this.argument as TripId;
    return layerEditor(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LayerEditor<TripId> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LayerEditor<TripId>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LayerEditorProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$layerEditorHash() => r'7080a55a940f74acba86431584a5c820d1d49fba';

/// La gestion des calques du voyage [tripId] : les ranger, les masquer, les
/// composer.

final class LayerEditorFamily extends $Family
    with $FunctionalFamilyOverride<LayerEditor<TripId>, TripId> {
  LayerEditorFamily._()
    : super(
        retry: null,
        name: r'layerEditorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// La gestion des calques du voyage [tripId] : les ranger, les masquer, les
  /// composer.

  LayerEditorProvider call(TripId tripId) =>
      LayerEditorProvider._(argument: tripId, from: this);

  @override
  String toString() => r'layerEditorProvider';
}

/// Les calques que la barre désigne sur la carte : ceux de la ligne dont la
/// fiche est ouverte, et ceux de la sélection. La carte les épaissit.

@ProviderFor(LayersInFocus)
final layersInFocusProvider = LayersInFocusFamily._();

/// Les calques que la barre désigne sur la carte : ceux de la ligne dont la
/// fiche est ouverte, et ceux de la sélection. La carte les épaissit.
final class LayersInFocusProvider
    extends $NotifierProvider<LayersInFocus, Set<Id<StoredSketch>>> {
  /// Les calques que la barre désigne sur la carte : ceux de la ligne dont la
  /// fiche est ouverte, et ceux de la sélection. La carte les épaissit.
  LayersInFocusProvider._({
    required LayersInFocusFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'layersInFocusProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$layersInFocusHash();

  @override
  String toString() {
    return r'layersInFocusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LayersInFocus create() => LayersInFocus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<Id<StoredSketch>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<Id<StoredSketch>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LayersInFocusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$layersInFocusHash() => r'73f1ec25de713855c36cfc96ea06950a788cc678';

/// Les calques que la barre désigne sur la carte : ceux de la ligne dont la
/// fiche est ouverte, et ceux de la sélection. La carte les épaissit.

final class LayersInFocusFamily extends $Family
    with
        $ClassFamilyOverride<
          LayersInFocus,
          Set<Id<StoredSketch>>,
          Set<Id<StoredSketch>>,
          Set<Id<StoredSketch>>,
          TripId
        > {
  LayersInFocusFamily._()
    : super(
        retry: null,
        name: r'layersInFocusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les calques que la barre désigne sur la carte : ceux de la ligne dont la
  /// fiche est ouverte, et ceux de la sélection. La carte les épaissit.

  LayersInFocusProvider call(TripId tripId) =>
      LayersInFocusProvider._(argument: tripId, from: this);

  @override
  String toString() => r'layersInFocusProvider';
}

/// Les calques que la barre désigne sur la carte : ceux de la ligne dont la
/// fiche est ouverte, et ceux de la sélection. La carte les épaissit.

abstract class _$LayersInFocus extends $Notifier<Set<Id<StoredSketch>>> {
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
