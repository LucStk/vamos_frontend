// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sketch_mobility_type_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Type de mobilité choisi pendant le dessin du tracé.
///
/// Dérivé de `sketchMobilitySlot`, et non l'inverse : la vérité est dans l'état
/// du moteur, parce que les gestes y sont traités et qu'un trait doit savoir,
/// au moment où le doigt se lève, dans quelle mobilité il a été dessiné. Ce
/// provider n'est qu'une lecture confortable — pour choisir, appliquer
/// `chooseMobility`.
///
/// Le choix survit à la sortie de l'outil (`TripMode.retainedSlots`) et meurt
/// avec le voyage.

@ProviderFor(sketchMobilityType)
final sketchMobilityTypeProvider = SketchMobilityTypeProvider._();

/// Type de mobilité choisi pendant le dessin du tracé.
///
/// Dérivé de `sketchMobilitySlot`, et non l'inverse : la vérité est dans l'état
/// du moteur, parce que les gestes y sont traités et qu'un trait doit savoir,
/// au moment où le doigt se lève, dans quelle mobilité il a été dessiné. Ce
/// provider n'est qu'une lecture confortable — pour choisir, appliquer
/// `chooseMobility`.
///
/// Le choix survit à la sortie de l'outil (`TripMode.retainedSlots`) et meurt
/// avec le voyage.

final class SketchMobilityTypeProvider
    extends $FunctionalProvider<MobilityType, MobilityType, MobilityType>
    with $Provider<MobilityType> {
  /// Type de mobilité choisi pendant le dessin du tracé.
  ///
  /// Dérivé de `sketchMobilitySlot`, et non l'inverse : la vérité est dans l'état
  /// du moteur, parce que les gestes y sont traités et qu'un trait doit savoir,
  /// au moment où le doigt se lève, dans quelle mobilité il a été dessiné. Ce
  /// provider n'est qu'une lecture confortable — pour choisir, appliquer
  /// `chooseMobility`.
  ///
  /// Le choix survit à la sortie de l'outil (`TripMode.retainedSlots`) et meurt
  /// avec le voyage.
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
    r'a24df5287c5b915c585e6b025db9f128a360e1fe';
