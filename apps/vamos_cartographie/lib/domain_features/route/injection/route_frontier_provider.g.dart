// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_frontier_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La frontière du voyage, si un tracé gardé part bien de l'arrivée.
///
/// Null sinon : sans tracé à absorber, le marqueur d'arrivée reste ce qu'il
/// était — la poignée d'une sélection de portion.
///
/// Une seule arête est candidate : la première ancrée à l'arrivée. Tant qu'une
/// fourche n'est pas dessinable, il n'y en a jamais deux.

@ProviderFor(routeFrontier)
final routeFrontierProvider = RouteFrontierFamily._();

/// La frontière du voyage, si un tracé gardé part bien de l'arrivée.
///
/// Null sinon : sans tracé à absorber, le marqueur d'arrivée reste ce qu'il
/// était — la poignée d'une sélection de portion.
///
/// Une seule arête est candidate : la première ancrée à l'arrivée. Tant qu'une
/// fourche n'est pas dessinable, il n'y en a jamais deux.

final class RouteFrontierProvider
    extends $FunctionalProvider<RouteFrontier?, RouteFrontier?, RouteFrontier?>
    with $Provider<RouteFrontier?> {
  /// La frontière du voyage, si un tracé gardé part bien de l'arrivée.
  ///
  /// Null sinon : sans tracé à absorber, le marqueur d'arrivée reste ce qu'il
  /// était — la poignée d'une sélection de portion.
  ///
  /// Une seule arête est candidate : la première ancrée à l'arrivée. Tant qu'une
  /// fourche n'est pas dessinable, il n'y en a jamais deux.
  RouteFrontierProvider._({
    required RouteFrontierFamily super.from,
    required (TripId, MapCameraReader) super.argument,
  }) : super(
         retry: null,
         name: r'routeFrontierProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeFrontierHash();

  @override
  String toString() {
    return r'routeFrontierProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<RouteFrontier?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RouteFrontier? create(Ref ref) {
    final argument = this.argument as (TripId, MapCameraReader);
    return routeFrontier(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteFrontier? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteFrontier?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RouteFrontierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeFrontierHash() => r'd3c68c05c30bad1795ca2ffe980ce6780f1a0623';

/// La frontière du voyage, si un tracé gardé part bien de l'arrivée.
///
/// Null sinon : sans tracé à absorber, le marqueur d'arrivée reste ce qu'il
/// était — la poignée d'une sélection de portion.
///
/// Une seule arête est candidate : la première ancrée à l'arrivée. Tant qu'une
/// fourche n'est pas dessinable, il n'y en a jamais deux.

final class RouteFrontierFamily extends $Family
    with $FunctionalFamilyOverride<RouteFrontier?, (TripId, MapCameraReader)> {
  RouteFrontierFamily._()
    : super(
        retry: null,
        name: r'routeFrontierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// La frontière du voyage, si un tracé gardé part bien de l'arrivée.
  ///
  /// Null sinon : sans tracé à absorber, le marqueur d'arrivée reste ce qu'il
  /// était — la poignée d'une sélection de portion.
  ///
  /// Une seule arête est candidate : la première ancrée à l'arrivée. Tant qu'une
  /// fourche n'est pas dessinable, il n'y en a jamais deux.

  RouteFrontierProvider call(TripId tripId, MapCameraReader camera) =>
      RouteFrontierProvider._(argument: (tripId, camera), from: this);

  @override
  String toString() => r'routeFrontierProvider';
}
