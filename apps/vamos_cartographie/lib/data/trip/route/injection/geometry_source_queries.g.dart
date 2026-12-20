// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geometry_source_queries.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [GeometrySource] dominant pour un span de modalité.
///
/// Cherche le [EditSpan] qui couvre le milieu du span de modalité. Si aucun
/// edit span n'existe (lecture seule), renvoie [GeometrySource.computed].

@ProviderFor(mobilitySpanGeometrySource)
final mobilitySpanGeometrySourceProvider = MobilitySpanGeometrySourceFamily._();

/// [GeometrySource] dominant pour un span de modalité.
///
/// Cherche le [EditSpan] qui couvre le milieu du span de modalité. Si aucun
/// edit span n'existe (lecture seule), renvoie [GeometrySource.computed].

final class MobilitySpanGeometrySourceProvider
    extends $FunctionalProvider<GeometrySource, GeometrySource, GeometrySource>
    with $Provider<GeometrySource> {
  /// [GeometrySource] dominant pour un span de modalité.
  ///
  /// Cherche le [EditSpan] qui couvre le milieu du span de modalité. Si aucun
  /// edit span n'existe (lecture seule), renvoie [GeometrySource.computed].
  MobilitySpanGeometrySourceProvider._({
    required MobilitySpanGeometrySourceFamily super.from,
    required (TripId, MobilitySpanId) super.argument,
  }) : super(
         retry: null,
         name: r'mobilitySpanGeometrySourceProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mobilitySpanGeometrySourceHash();

  @override
  String toString() {
    return r'mobilitySpanGeometrySourceProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<GeometrySource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GeometrySource create(Ref ref) {
    final argument = this.argument as (TripId, MobilitySpanId);
    return mobilitySpanGeometrySource(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeometrySource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeometrySource>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MobilitySpanGeometrySourceProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mobilitySpanGeometrySourceHash() =>
    r'f2ee62998b3a139640e1e0a1ca8df3382b2faeb6';

/// [GeometrySource] dominant pour un span de modalité.
///
/// Cherche le [EditSpan] qui couvre le milieu du span de modalité. Si aucun
/// edit span n'existe (lecture seule), renvoie [GeometrySource.computed].

final class MobilitySpanGeometrySourceFamily extends $Family
    with $FunctionalFamilyOverride<GeometrySource, (TripId, MobilitySpanId)> {
  MobilitySpanGeometrySourceFamily._()
    : super(
        retry: null,
        name: r'mobilitySpanGeometrySourceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// [GeometrySource] dominant pour un span de modalité.
  ///
  /// Cherche le [EditSpan] qui couvre le milieu du span de modalité. Si aucun
  /// edit span n'existe (lecture seule), renvoie [GeometrySource.computed].

  MobilitySpanGeometrySourceProvider call(
    TripId tripId,
    MobilitySpanId mobilitySpanId,
  ) => MobilitySpanGeometrySourceProvider._(
    argument: (tripId, mobilitySpanId),
    from: this,
  );

  @override
  String toString() => r'mobilitySpanGeometrySourceProvider';
}
