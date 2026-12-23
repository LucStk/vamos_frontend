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

String _$routeTraceItemHash() => r'd02b4946fb93cb3f4bf4e6c0b7c38ed42be4b1a8';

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

/// Ses arrêts, si c'est une ligne de transport, une fois reçus.

@ProviderFor(routeStopItems)
final routeStopItemsProvider = RouteStopItemsFamily._();

/// Ses arrêts, si c'est une ligne de transport, une fois reçus.

final class RouteStopItemsProvider
    extends
        $FunctionalProvider<
          List<RouteStopItem>,
          List<RouteStopItem>,
          List<RouteStopItem>
        >
    with $Provider<List<RouteStopItem>> {
  /// Ses arrêts, si c'est une ligne de transport, une fois reçus.
  RouteStopItemsProvider._({
    required RouteStopItemsFamily super.from,
    required MapCameraReader super.argument,
  }) : super(
         retry: null,
         name: r'routeStopItemsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeStopItemsHash();

  @override
  String toString() {
    return r'routeStopItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<RouteStopItem>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<RouteStopItem> create(Ref ref) {
    final argument = this.argument as MapCameraReader;
    return routeStopItems(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<RouteStopItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<RouteStopItem>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RouteStopItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeStopItemsHash() => r'5fd58429f676a48605d25fb66f521a829cefee84';

/// Ses arrêts, si c'est une ligne de transport, une fois reçus.

final class RouteStopItemsFamily extends $Family
    with $FunctionalFamilyOverride<List<RouteStopItem>, MapCameraReader> {
  RouteStopItemsFamily._()
    : super(
        retry: null,
        name: r'routeStopItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Ses arrêts, si c'est une ligne de transport, une fois reçus.

  RouteStopItemsProvider call(MapCameraReader camera) =>
      RouteStopItemsProvider._(argument: camera, from: this);

  @override
  String toString() => r'routeStopItemsProvider';
}
