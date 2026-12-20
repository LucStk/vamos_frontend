// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_sketches_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les calques, au serveur. Sans état, comme le dépôt de la route : ce qui
/// est tenu en mémoire est dans [LayersStoreNotifier].

@ProviderFor(routeSketchesRepository)
final routeSketchesRepositoryProvider = RouteSketchesRepositoryProvider._();

/// Les calques, au serveur. Sans état, comme le dépôt de la route : ce qui
/// est tenu en mémoire est dans [LayersStoreNotifier].

final class RouteSketchesRepositoryProvider
    extends
        $FunctionalProvider<
          RouteSketchesRepositoryImpl,
          RouteSketchesRepositoryImpl,
          RouteSketchesRepositoryImpl
        >
    with $Provider<RouteSketchesRepositoryImpl> {
  /// Les calques, au serveur. Sans état, comme le dépôt de la route : ce qui
  /// est tenu en mémoire est dans [LayersStoreNotifier].
  RouteSketchesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routeSketchesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routeSketchesRepositoryHash();

  @$internal
  @override
  $ProviderElement<RouteSketchesRepositoryImpl> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RouteSketchesRepositoryImpl create(Ref ref) {
    return routeSketchesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteSketchesRepositoryImpl value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteSketchesRepositoryImpl>(value),
    );
  }
}

String _$routeSketchesRepositoryHash() =>
    r'c36c7732b9c53c97da302c9803e32903f99b96c0';

/// Les calques d'un voyage, dans un seul état : les tracés, leur rangement et
/// leurs compositions (voir `LayersStore`). Comme `RouteStoreNotifier` pour
/// la route : les écritures, optimistes, sont dans `LayersStoreEditor`, et
/// partent par la file de mutations.
///
/// `SketchEditor` et `LayerEditor` écrivent ici ; la carte et la barre lisent
/// ce qui en découle ([storedSketchesProvider], [hiddenLayersProvider]…),
/// sans qu'on ait à leur dire de relire.

@ProviderFor(LayersStoreNotifier)
final layersStoreProvider = LayersStoreNotifierFamily._();

/// Les calques d'un voyage, dans un seul état : les tracés, leur rangement et
/// leurs compositions (voir `LayersStore`). Comme `RouteStoreNotifier` pour
/// la route : les écritures, optimistes, sont dans `LayersStoreEditor`, et
/// partent par la file de mutations.
///
/// `SketchEditor` et `LayerEditor` écrivent ici ; la carte et la barre lisent
/// ce qui en découle ([storedSketchesProvider], [hiddenLayersProvider]…),
/// sans qu'on ait à leur dire de relire.
final class LayersStoreNotifierProvider
    extends $NotifierProvider<LayersStoreNotifier, LayersStore> {
  /// Les calques d'un voyage, dans un seul état : les tracés, leur rangement et
  /// leurs compositions (voir `LayersStore`). Comme `RouteStoreNotifier` pour
  /// la route : les écritures, optimistes, sont dans `LayersStoreEditor`, et
  /// partent par la file de mutations.
  ///
  /// `SketchEditor` et `LayerEditor` écrivent ici ; la carte et la barre lisent
  /// ce qui en découle ([storedSketchesProvider], [hiddenLayersProvider]…),
  /// sans qu'on ait à leur dire de relire.
  LayersStoreNotifierProvider._({
    required LayersStoreNotifierFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'layersStoreProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$layersStoreNotifierHash();

  @override
  String toString() {
    return r'layersStoreProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LayersStoreNotifier create() => LayersStoreNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LayersStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LayersStore>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LayersStoreNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$layersStoreNotifierHash() =>
    r'd2d2cedb70c66ca3f3b2827498b77f6bb74a9f97';

/// Les calques d'un voyage, dans un seul état : les tracés, leur rangement et
/// leurs compositions (voir `LayersStore`). Comme `RouteStoreNotifier` pour
/// la route : les écritures, optimistes, sont dans `LayersStoreEditor`, et
/// partent par la file de mutations.
///
/// `SketchEditor` et `LayerEditor` écrivent ici ; la carte et la barre lisent
/// ce qui en découle ([storedSketchesProvider], [hiddenLayersProvider]…),
/// sans qu'on ait à leur dire de relire.

final class LayersStoreNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          LayersStoreNotifier,
          LayersStore,
          LayersStore,
          LayersStore,
          TripId
        > {
  LayersStoreNotifierFamily._()
    : super(
        retry: null,
        name: r'layersStoreProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les calques d'un voyage, dans un seul état : les tracés, leur rangement et
  /// leurs compositions (voir `LayersStore`). Comme `RouteStoreNotifier` pour
  /// la route : les écritures, optimistes, sont dans `LayersStoreEditor`, et
  /// partent par la file de mutations.
  ///
  /// `SketchEditor` et `LayerEditor` écrivent ici ; la carte et la barre lisent
  /// ce qui en découle ([storedSketchesProvider], [hiddenLayersProvider]…),
  /// sans qu'on ait à leur dire de relire.

  LayersStoreNotifierProvider call(TripId tripId) =>
      LayersStoreNotifierProvider._(argument: tripId, from: this);

  @override
  String toString() => r'layersStoreProvider';
}

/// Les calques d'un voyage, dans un seul état : les tracés, leur rangement et
/// leurs compositions (voir `LayersStore`). Comme `RouteStoreNotifier` pour
/// la route : les écritures, optimistes, sont dans `LayersStoreEditor`, et
/// partent par la file de mutations.
///
/// `SketchEditor` et `LayerEditor` écrivent ici ; la carte et la barre lisent
/// ce qui en découle ([storedSketchesProvider], [hiddenLayersProvider]…),
/// sans qu'on ait à leur dire de relire.

abstract class _$LayersStoreNotifier extends $Notifier<LayersStore> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  LayersStore build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LayersStore, LayersStore>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LayersStore, LayersStore>,
              LayersStore,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Les tracés gardés pour ce voyage, une fois lus. Suit l'état des calques :
/// une écriture s'y voit tout de suite.

@ProviderFor(storedSketches)
final storedSketchesProvider = StoredSketchesFamily._();

/// Les tracés gardés pour ce voyage, une fois lus. Suit l'état des calques :
/// une écriture s'y voit tout de suite.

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
  /// Les tracés gardés pour ce voyage, une fois lus. Suit l'état des calques :
  /// une écriture s'y voit tout de suite.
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

String _$storedSketchesHash() => r'e2ab6566e1ee4190f7edaa790da3499f3c1c2f92';

/// Les tracés gardés pour ce voyage, une fois lus. Suit l'état des calques :
/// une écriture s'y voit tout de suite.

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

  /// Les tracés gardés pour ce voyage, une fois lus. Suit l'état des calques :
  /// une écriture s'y voit tout de suite.

  StoredSketchesProvider call(TripId tripId) =>
      StoredSketchesProvider._(argument: tripId, from: this);

  @override
  String toString() => r'storedSketchesProvider';
}

/// Les calques composés de ce voyage, une fois lus.

@ProviderFor(storedCompositions)
final storedCompositionsProvider = StoredCompositionsFamily._();

/// Les calques composés de ce voyage, une fois lus.

final class StoredCompositionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StoredComposition>>,
          List<StoredComposition>,
          FutureOr<List<StoredComposition>>
        >
    with
        $FutureModifier<List<StoredComposition>>,
        $FutureProvider<List<StoredComposition>> {
  /// Les calques composés de ce voyage, une fois lus.
  StoredCompositionsProvider._({
    required StoredCompositionsFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'storedCompositionsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$storedCompositionsHash();

  @override
  String toString() {
    return r'storedCompositionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<StoredComposition>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StoredComposition>> create(Ref ref) {
    final argument = this.argument as TripId;
    return storedCompositions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StoredCompositionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$storedCompositionsHash() =>
    r'46ca6b657043e4b1c14048a43d1cf2ea6c866523';

/// Les calques composés de ce voyage, une fois lus.

final class StoredCompositionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<StoredComposition>>, TripId> {
  StoredCompositionsFamily._()
    : super(
        retry: null,
        name: r'storedCompositionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Les calques composés de ce voyage, une fois lus.

  StoredCompositionsProvider call(TripId tripId) =>
      StoredCompositionsProvider._(argument: tripId, from: this);

  @override
  String toString() => r'storedCompositionsProvider';
}
