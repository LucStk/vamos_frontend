// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sketch_mobility_type_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Type de mobilité choisi pendant le dessin du tracé.
///
/// Dérivé de l'engine du tracé, et non l'inverse : la vérité est là-bas, parce
/// qu'un trait doit savoir, au moment où le doigt se lève, dans quelle
/// mobilité il a été dessiné. Ce provider n'est qu'une lecture confortable —
/// pour choisir, `SketchEdition.setMobility`.
///
/// Le choix survit à la sortie de l'outil et meurt avec le voyage.

@ProviderFor(sketchMobilityType)
final sketchMobilityTypeProvider = SketchMobilityTypeProvider._();

/// Type de mobilité choisi pendant le dessin du tracé.
///
/// Dérivé de l'engine du tracé, et non l'inverse : la vérité est là-bas, parce
/// qu'un trait doit savoir, au moment où le doigt se lève, dans quelle
/// mobilité il a été dessiné. Ce provider n'est qu'une lecture confortable —
/// pour choisir, `SketchEdition.setMobility`.
///
/// Le choix survit à la sortie de l'outil et meurt avec le voyage.

final class SketchMobilityTypeProvider
    extends $FunctionalProvider<MobilityType, MobilityType, MobilityType>
    with $Provider<MobilityType> {
  /// Type de mobilité choisi pendant le dessin du tracé.
  ///
  /// Dérivé de l'engine du tracé, et non l'inverse : la vérité est là-bas, parce
  /// qu'un trait doit savoir, au moment où le doigt se lève, dans quelle
  /// mobilité il a été dessiné. Ce provider n'est qu'une lecture confortable —
  /// pour choisir, `SketchEdition.setMobility`.
  ///
  /// Le choix survit à la sortie de l'outil et meurt avec le voyage.
  SketchMobilityTypeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sketchMobilityTypeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sketchMobilityTypeHash();

  @$internal
  @override
  $ProviderElement<MobilityType> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MobilityType create(Ref ref) {
    return sketchMobilityType(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MobilityType value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MobilityType>(value),
    );
  }
}

String _$sketchMobilityTypeHash() =>
    r'162cae20b66e2224063f3ebf625b9deea84064e9';
