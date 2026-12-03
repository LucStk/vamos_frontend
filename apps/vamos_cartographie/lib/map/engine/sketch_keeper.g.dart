// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sketch_keeper.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'engine du tracé : ce qui décide de ce qui sort de la mémoire.
///
/// Le moteur le prévient à chaque point d'arrêt d'un geste ([keepSketch]), sans
/// rien lui passer. À lui de lire le tracé, de le traduire en données durables
/// et de choisir où l'écrire — `writeSketch` tranche entre plan neuf, fourche
/// et réécriture d'une arête.
///
/// Les modes n'ont donc plus à nommer d'enregistrement, ni à se souvenir d'où
/// un tracé est gardé : ils disent qu'un geste s'achève, c'est tout.

@ProviderFor(sketchKeeper)
final sketchKeeperProvider = SketchKeeperProvider._();

/// L'engine du tracé : ce qui décide de ce qui sort de la mémoire.
///
/// Le moteur le prévient à chaque point d'arrêt d'un geste ([keepSketch]), sans
/// rien lui passer. À lui de lire le tracé, de le traduire en données durables
/// et de choisir où l'écrire — `writeSketch` tranche entre plan neuf, fourche
/// et réécriture d'une arête.
///
/// Les modes n'ont donc plus à nommer d'enregistrement, ni à se souvenir d'où
/// un tracé est gardé : ils disent qu'un geste s'achève, c'est tout.

final class SketchKeeperProvider
    extends $FunctionalProvider<SketchKeeper, SketchKeeper, SketchKeeper>
    with $Provider<SketchKeeper> {
  /// L'engine du tracé : ce qui décide de ce qui sort de la mémoire.
  ///
  /// Le moteur le prévient à chaque point d'arrêt d'un geste ([keepSketch]), sans
  /// rien lui passer. À lui de lire le tracé, de le traduire en données durables
  /// et de choisir où l'écrire — `writeSketch` tranche entre plan neuf, fourche
  /// et réécriture d'une arête.
  ///
  /// Les modes n'ont donc plus à nommer d'enregistrement, ni à se souvenir d'où
  /// un tracé est gardé : ils disent qu'un geste s'achève, c'est tout.
  SketchKeeperProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sketchKeeperProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sketchKeeperHash();

  @$internal
  @override
  $ProviderElement<SketchKeeper> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SketchKeeper create(Ref ref) {
    return sketchKeeper(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SketchKeeper value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SketchKeeper>(value),
    );
  }
}

String _$sketchKeeperHash() => r'a099a6de6a9babb6a240782d5feb54022d1fa439';
