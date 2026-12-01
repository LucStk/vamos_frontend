// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_queries.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pinNode)
final pinNodeProvider = PinNodeFamily._();

final class PinNodeProvider
    extends
        $FunctionalProvider<
          GraphNode<PinFields>,
          GraphNode<PinFields>,
          GraphNode<PinFields>
        >
    with $Provider<GraphNode<PinFields>> {
  PinNodeProvider._({
    required PinNodeFamily super.from,
    required (TripId, PinId) super.argument,
  }) : super(
         retry: null,
         name: r'pinNodeProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pinNodeHash();

  @override
  String toString() {
    return r'pinNodeProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<GraphNode<PinFields>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GraphNode<PinFields> create(Ref ref) {
    final argument = this.argument as (TripId, PinId);
    return pinNode(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GraphNode<PinFields> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GraphNode<PinFields>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PinNodeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pinNodeHash() => r'b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0';

final class PinNodeFamily extends $Family
    with $FunctionalFamilyOverride<GraphNode<PinFields>, (TripId, PinId)> {
  PinNodeFamily._()
    : super(
        retry: null,
        name: r'pinNodeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  PinNodeProvider call(TripId tripId, PinId id) =>
      PinNodeProvider._(argument: (tripId, id), from: this);

  @override
  String toString() => r'pinNodeProvider';
}

@ProviderFor(pin)
final pinProvider = PinFamily._();

final class PinProvider
    extends $FunctionalProvider<PinFields, PinFields, PinFields>
    with $Provider<PinFields> {
  PinProvider._({
    required PinFamily super.from,
    required (TripId, PinId) super.argument,
  }) : super(
         retry: null,
         name: r'pinProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pinHash();

  @override
  String toString() {
    return r'pinProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<PinFields> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PinFields create(Ref ref) {
    final argument = this.argument as (TripId, PinId);
    return pin(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PinFields value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PinFields>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PinProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pinHash() => r'c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1';

final class PinFamily extends $Family
    with $FunctionalFamilyOverride<PinFields, (TripId, PinId)> {
  PinFamily._()
    : super(
        retry: null,
        name: r'pinProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  PinProvider call(TripId tripId, PinId id) =>
      PinProvider._(argument: (tripId, id), from: this);

  @override
  String toString() => r'pinProvider';
}

@ProviderFor(allPinIds)
final allPinIdsProvider = AllPinIdsFamily._();

final class AllPinIdsProvider
    extends
        $FunctionalProvider<List<PinId>, List<PinId>, List<PinId>>
    with $Provider<List<PinId>> {
  AllPinIdsProvider._({
    required AllPinIdsFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'allPinIdsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$allPinIdsHash();

  @override
  String toString() {
    return r'allPinIdsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<PinId>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<PinId> create(Ref ref) {
    final argument = this.argument as TripId;
    return allPinIds(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PinId> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PinId>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AllPinIdsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$allPinIdsHash() => r'd3e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2';

final class AllPinIdsFamily extends $Family
    with $FunctionalFamilyOverride<List<PinId>, TripId> {
  AllPinIdsFamily._()
    : super(
        retry: null,
        name: r'allPinIdsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  AllPinIdsProvider call(TripId tripId) =>
      AllPinIdsProvider._(argument: tripId, from: this);

  @override
  String toString() => r'allPinIdsProvider';
}
