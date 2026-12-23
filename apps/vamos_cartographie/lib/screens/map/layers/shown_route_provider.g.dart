// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shown_route_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'itinéraire (GR, véloroute, ligne de transport) choisi dans la recherche, dont la carte montre
/// le tracé. Un seul à la fois ; il reste d'un mode à l'autre, pour servir de
/// guide quand on trace son voyage, jusqu'à ce qu'on ferme sa pastille.

@ProviderFor(ShownRoute)
final shownRouteProvider = ShownRouteProvider._();

/// L'itinéraire (GR, véloroute, ligne de transport) choisi dans la recherche, dont la carte montre
/// le tracé. Un seul à la fois ; il reste d'un mode à l'autre, pour servir de
/// guide quand on trace son voyage, jusqu'à ce qu'on ferme sa pastille.
final class ShownRouteProvider
    extends $NotifierProvider<ShownRoute, PlaceResult?> {
  /// L'itinéraire (GR, véloroute, ligne de transport) choisi dans la recherche, dont la carte montre
  /// le tracé. Un seul à la fois ; il reste d'un mode à l'autre, pour servir de
  /// guide quand on trace son voyage, jusqu'à ce qu'on ferme sa pastille.
  ShownRouteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shownRouteProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shownRouteHash();

  @$internal
  @override
  ShownRoute create() => ShownRoute();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaceResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaceResult?>(value),
    );
  }
}

String _$shownRouteHash() => r'eac9d0a05be8c1b326c78d6a466bf1568e9e2344';

/// L'itinéraire (GR, véloroute, ligne de transport) choisi dans la recherche, dont la carte montre
/// le tracé. Un seul à la fois ; il reste d'un mode à l'autre, pour servir de
/// guide quand on trace son voyage, jusqu'à ce qu'on ferme sa pastille.

abstract class _$ShownRoute extends $Notifier<PlaceResult?> {
  PlaceResult? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlaceResult?, PlaceResult?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlaceResult?, PlaceResult?>,
              PlaceResult?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Le tracé de l'itinéraire [id], ligne par ligne.

@ProviderFor(routeTrace)
final routeTraceProvider = RouteTraceFamily._();

/// Le tracé de l'itinéraire [id], ligne par ligne.

final class RouteTraceProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<List<LatLng>>>,
          List<List<LatLng>>,
          FutureOr<List<List<LatLng>>>
        >
    with
        $FutureModifier<List<List<LatLng>>>,
        $FutureProvider<List<List<LatLng>>> {
  /// Le tracé de l'itinéraire [id], ligne par ligne.
  RouteTraceProvider._({
    required RouteTraceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routeTraceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeTraceHash();

  @override
  String toString() {
    return r'routeTraceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<List<LatLng>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<List<LatLng>>> create(Ref ref) {
    final argument = this.argument as String;
    return routeTrace(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RouteTraceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeTraceHash() => r'b9f1dd224049f627d7e1dda56618d0cc29112bbe';

/// Le tracé de l'itinéraire [id], ligne par ligne.

final class RouteTraceFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<List<LatLng>>>, String> {
  RouteTraceFamily._()
    : super(
        retry: null,
        name: r'routeTraceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Le tracé de l'itinéraire [id], ligne par ligne.

  RouteTraceProvider call(String id) =>
      RouteTraceProvider._(argument: id, from: this);

  @override
  String toString() => r'routeTraceProvider';
}

/// Les arrêts de la ligne [id] : arrêts de bus, gares ou ports.

@ProviderFor(routeStops)
final routeStopsProvider = RouteStopsFamily._();

/// Les arrêts de la ligne [id] : arrêts de bus, gares ou ports.

final class RouteStopsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RouteStop>>,
          List<RouteStop>,
          FutureOr<List<RouteStop>>
        >
    with $FutureModifier<List<RouteStop>>, $FutureProvider<List<RouteStop>> {
  /// Les arrêts de la ligne [id] : arrêts de bus, gares ou ports.
  RouteStopsProvider._({
    required RouteStopsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routeStopsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeStopsHash();

  @override
  String toString() {
    return r'routeStopsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<RouteStop>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RouteStop>> create(Ref ref) {
    final argument = this.argument as String;
    return routeStops(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RouteStopsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeStopsHash() => r'27a93c94e142e5664b6402ffd2cc244cb85f9519';

/// Les arrêts de la ligne [id] : arrêts de bus, gares ou ports.

final class RouteStopsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<RouteStop>>, String> {
  RouteStopsFamily._()
    : super(
        retry: null,
        name: r'routeStopsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Les arrêts de la ligne [id] : arrêts de bus, gares ou ports.

  RouteStopsProvider call(String id) =>
      RouteStopsProvider._(argument: id, from: this);

  @override
  String toString() => r'routeStopsProvider';
}
