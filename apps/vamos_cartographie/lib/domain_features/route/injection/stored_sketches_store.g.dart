// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_sketches_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Les plans, gardés au serveur. Gardé en vie : il tient en mémoire les plans
/// déjà lus, pour qu'un geste n'attende pas une lecture réseau.

@ProviderFor(routeSketchesRepository)
final routeSketchesRepositoryProvider = RouteSketchesRepositoryProvider._();

/// Les plans, gardés au serveur. Gardé en vie : il tient en mémoire les plans
/// déjà lus, pour qu'un geste n'attende pas une lecture réseau.

final class RouteSketchesRepositoryProvider
    extends
        $FunctionalProvider<
          RouteSketchesRepositoryImpl,
          RouteSketchesRepositoryImpl,
          RouteSketchesRepositoryImpl
        >
    with $Provider<RouteSketchesRepositoryImpl> {
  /// Les plans, gardés au serveur. Gardé en vie : il tient en mémoire les plans
  /// déjà lus, pour qu'un geste n'attende pas une lecture réseau.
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

/// Les tracés gardés pour ce voyage.
///
/// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
/// montre ce qui est gardé sans qu'on ait à le lui dire deux fois. La relecture
/// vient de la mémoire du dépôt, pas du réseau.

@ProviderFor(storedSketches)
final storedSketchesProvider = StoredSketchesFamily._();

/// Les tracés gardés pour ce voyage.
///
/// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
/// montre ce qui est gardé sans qu'on ait à le lui dire deux fois. La relecture
/// vient de la mémoire du dépôt, pas du réseau.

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
  /// Les tracés gardés pour ce voyage.
  ///
  /// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
  /// montre ce qui est gardé sans qu'on ait à le lui dire deux fois. La relecture
  /// vient de la mémoire du dépôt, pas du réseau.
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

String _$storedSketchesHash() => r'cdb10818adec6c169700259e2e6d90193d0e67ae';

/// Les tracés gardés pour ce voyage.
///
/// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
/// montre ce qui est gardé sans qu'on ait à le lui dire deux fois. La relecture
/// vient de la mémoire du dépôt, pas du réseau.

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

  /// Les tracés gardés pour ce voyage.
  ///
  /// Invalidé par les écritures du tracé (voir `PlanEditor`), pour que la carte
  /// montre ce qui est gardé sans qu'on ait à le lui dire deux fois. La relecture
  /// vient de la mémoire du dépôt, pas du réseau.

  StoredSketchesProvider call(TripId tripId) =>
      StoredSketchesProvider._(argument: tripId, from: this);

  @override
  String toString() => r'storedSketchesProvider';
}
