// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_data_loader.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Seule la réussite est gardée en mémoire, par `keepAlive()` : avec
/// `@Riverpod(keepAlive: true)`, un échec l'était aussi, et « Réessayer »
/// rendait le même échec jusqu'au redémarrage.

@ProviderFor(ensureTripLoaded)
final ensureTripLoadedProvider = EnsureTripLoadedFamily._();

/// Seule la réussite est gardée en mémoire, par `keepAlive()` : avec
/// `@Riverpod(keepAlive: true)`, un échec l'était aussi, et « Réessayer »
/// rendait le même échec jusqu'au redémarrage.

final class EnsureTripLoadedProvider
    extends
        $FunctionalProvider<AsyncValue<Failure?>, Failure?, FutureOr<Failure?>>
    with $FutureModifier<Failure?>, $FutureProvider<Failure?> {
  /// Seule la réussite est gardée en mémoire, par `keepAlive()` : avec
  /// `@Riverpod(keepAlive: true)`, un échec l'était aussi, et « Réessayer »
  /// rendait le même échec jusqu'au redémarrage.
  EnsureTripLoadedProvider._({
    required EnsureTripLoadedFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'ensureTripLoadedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ensureTripLoadedHash();

  @override
  String toString() {
    return r'ensureTripLoadedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Failure?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Failure?> create(Ref ref) {
    final argument = this.argument as TripId;
    return ensureTripLoaded(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EnsureTripLoadedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ensureTripLoadedHash() => r'ba6f1a7eca9689c91f50db29683fac7b6d8e5fac';

/// Seule la réussite est gardée en mémoire, par `keepAlive()` : avec
/// `@Riverpod(keepAlive: true)`, un échec l'était aussi, et « Réessayer »
/// rendait le même échec jusqu'au redémarrage.

final class EnsureTripLoadedFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Failure?>, TripId> {
  EnsureTripLoadedFamily._()
    : super(
        retry: null,
        name: r'ensureTripLoadedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Seule la réussite est gardée en mémoire, par `keepAlive()` : avec
  /// `@Riverpod(keepAlive: true)`, un échec l'était aussi, et « Réessayer »
  /// rendait le même échec jusqu'au redémarrage.

  EnsureTripLoadedProvider call(TripId tripId) =>
      EnsureTripLoadedProvider._(argument: tripId, from: this);

  @override
  String toString() => r'ensureTripLoadedProvider';
}

/// Relit le voyage [tripId] au serveur et remplace ce qu'on en gardait :
/// après une opération qui change à la fois sa route, ses étapes et ses pins.
/// Le relire : `ref.refresh(reloadedTripProvider(tripId).future)`.

@ProviderFor(reloadedTrip)
final reloadedTripProvider = ReloadedTripFamily._();

/// Relit le voyage [tripId] au serveur et remplace ce qu'on en gardait :
/// après une opération qui change à la fois sa route, ses étapes et ses pins.
/// Le relire : `ref.refresh(reloadedTripProvider(tripId).future)`.

final class ReloadedTripProvider
    extends
        $FunctionalProvider<AsyncValue<Failure?>, Failure?, FutureOr<Failure?>>
    with $FutureModifier<Failure?>, $FutureProvider<Failure?> {
  /// Relit le voyage [tripId] au serveur et remplace ce qu'on en gardait :
  /// après une opération qui change à la fois sa route, ses étapes et ses pins.
  /// Le relire : `ref.refresh(reloadedTripProvider(tripId).future)`.
  ReloadedTripProvider._({
    required ReloadedTripFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'reloadedTripProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reloadedTripHash();

  @override
  String toString() {
    return r'reloadedTripProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Failure?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Failure?> create(Ref ref) {
    final argument = this.argument as TripId;
    return reloadedTrip(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReloadedTripProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reloadedTripHash() => r'89e1abed9c7a6b78984f7736d3f4ef2e663e6a43';

/// Relit le voyage [tripId] au serveur et remplace ce qu'on en gardait :
/// après une opération qui change à la fois sa route, ses étapes et ses pins.
/// Le relire : `ref.refresh(reloadedTripProvider(tripId).future)`.

final class ReloadedTripFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Failure?>, TripId> {
  ReloadedTripFamily._()
    : super(
        retry: null,
        name: r'reloadedTripProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Relit le voyage [tripId] au serveur et remplace ce qu'on en gardait :
  /// après une opération qui change à la fois sa route, ses étapes et ses pins.
  /// Le relire : `ref.refresh(reloadedTripProvider(tripId).future)`.

  ReloadedTripProvider call(TripId tripId) =>
      ReloadedTripProvider._(argument: tripId, from: this);

  @override
  String toString() => r'reloadedTripProvider';
}

@ProviderFor(loadUserTrips)
final loadUserTripsProvider = LoadUserTripsFamily._();

final class LoadUserTripsProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  LoadUserTripsProvider._({
    required LoadUserTripsFamily super.from,
    required UserId super.argument,
  }) : super(
         retry: null,
         name: r'loadUserTripsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$loadUserTripsHash();

  @override
  String toString() {
    return r'loadUserTripsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as UserId;
    return loadUserTrips(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LoadUserTripsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$loadUserTripsHash() => r'b50137ef92f2ec7be282196999bcccabeb228c43';

final class LoadUserTripsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, UserId> {
  LoadUserTripsFamily._()
    : super(
        retry: null,
        name: r'loadUserTripsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LoadUserTripsProvider call(UserId userId) =>
      LoadUserTripsProvider._(argument: userId, from: this);

  @override
  String toString() => r'loadUserTripsProvider';
}
