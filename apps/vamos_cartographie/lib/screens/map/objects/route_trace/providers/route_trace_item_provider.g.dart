// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_trace_item_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le tracé de l'itinéraire choisi dans la recherche, une fois reçu.

@ProviderFor(routeTraceItem)
final routeTraceItemProvider = RouteTraceItemFamily._();

/// Le tracé de l'itinéraire choisi dans la recherche, une fois reçu.

final class RouteTraceItemProvider
    extends
        $FunctionalProvider<RouteTraceItem?, RouteTraceItem?, RouteTraceItem?>
    with $Provider<RouteTraceItem?> {
  /// Le tracé de l'itinéraire choisi dans la recherche, une fois reçu.
  RouteTraceItemProvider._({
    required RouteTraceItemFamily super.from,
    required MapCameraReader super.argument,
  }) : super(
         retry: null,
         name: r'routeTraceItemProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeTraceItemHash();

  @override
  String toString() {
    return r'routeTraceItemProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<RouteTraceItem?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RouteTraceItem? create(Ref ref) {
    final argument = this.argument as MapCameraReader;
    return routeTraceItem(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteTraceItem? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteTraceItem?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RouteTraceItemProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeTraceItemHash() => r'0181d8ade77609343838693a5763e32fc75ea461';

/// Le tracé de l'itinéraire choisi dans la recherche, une fois reçu.

final class RouteTraceItemFamily extends $Family
    with $FunctionalFamilyOverride<RouteTraceItem?, MapCameraReader> {
  RouteTraceItemFamily._()
    : super(
        retry: null,
        name: r'routeTraceItemProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Le tracé de l'itinéraire choisi dans la recherche, une fois reçu.

  RouteTraceItemProvider call(MapCameraReader camera) =>
      RouteTraceItemProvider._(argument: camera, from: this);

  @override
  String toString() => r'routeTraceItemProvider';
}
