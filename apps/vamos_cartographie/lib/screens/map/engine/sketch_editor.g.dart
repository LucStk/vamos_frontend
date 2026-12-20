// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sketch_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'éditeur de tracé, monté.
///
/// Tout ce qu'il fait est dans `SketchEditor` (le noyau `path_editor`) : ici on
/// ne lui donne que ce qu'il ne peut pas avoir —
/// l'état des calques où les tracés sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentSketchEditorProvider].

@ProviderFor(SketchEditorNotifier)
final sketchEditorProvider = SketchEditorNotifierFamily._();

/// L'éditeur de tracé, monté.
///
/// Tout ce qu'il fait est dans `SketchEditor` (le noyau `path_editor`) : ici on
/// ne lui donne que ce qu'il ne peut pas avoir —
/// l'état des calques où les tracés sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentSketchEditorProvider].
final class SketchEditorNotifierProvider
    extends $NotifierProvider<SketchEditorNotifier, SketchEditorState> {
  /// L'éditeur de tracé, monté.
  ///
  /// Tout ce qu'il fait est dans `SketchEditor` (le noyau `path_editor`) : ici on
  /// ne lui donne que ce qu'il ne peut pas avoir —
  /// l'état des calques où les tracés sont gardés, la caméra qui traduit les
  /// coordonnées, la route telle qu'elle est.
  ///
  /// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
  /// caméra, et sa durée de vie suit le mode.
  ///
  /// La scène et les panneaux le lisent par [currentSketchEditorProvider].
  SketchEditorNotifierProvider._({
    required SketchEditorNotifierFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'sketchEditorProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sketchEditorNotifierHash();

  @override
  String toString() {
    return r'sketchEditorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SketchEditorNotifier create() => SketchEditorNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SketchEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SketchEditorState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SketchEditorNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sketchEditorNotifierHash() =>
    r'c61d11241770e903282ffe7a0f38c690aafedf89';

/// L'éditeur de tracé, monté.
///
/// Tout ce qu'il fait est dans `SketchEditor` (le noyau `path_editor`) : ici on
/// ne lui donne que ce qu'il ne peut pas avoir —
/// l'état des calques où les tracés sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentSketchEditorProvider].

final class SketchEditorNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          SketchEditorNotifier,
          SketchEditorState,
          SketchEditorState,
          SketchEditorState,
          TripId
        > {
  SketchEditorNotifierFamily._()
    : super(
        retry: null,
        name: r'sketchEditorProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// L'éditeur de tracé, monté.
  ///
  /// Tout ce qu'il fait est dans `SketchEditor` (le noyau `path_editor`) : ici on
  /// ne lui donne que ce qu'il ne peut pas avoir —
  /// l'état des calques où les tracés sont gardés, la caméra qui traduit les
  /// coordonnées, la route telle qu'elle est.
  ///
  /// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
  /// caméra, et sa durée de vie suit le mode.
  ///
  /// La scène et les panneaux le lisent par [currentSketchEditorProvider].

  SketchEditorNotifierProvider call(TripId tripId) =>
      SketchEditorNotifierProvider._(argument: tripId, from: this);

  @override
  String toString() => r'sketchEditorProvider';
}

/// L'éditeur de tracé, monté.
///
/// Tout ce qu'il fait est dans `SketchEditor` (le noyau `path_editor`) : ici on
/// ne lui donne que ce qu'il ne peut pas avoir —
/// l'état des calques où les tracés sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentSketchEditorProvider].

abstract class _$SketchEditorNotifier extends $Notifier<SketchEditorState> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  SketchEditorState build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SketchEditorState, SketchEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SketchEditorState, SketchEditorState>,
              SketchEditorState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// L'édition de tracé du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un état au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `SketchEditorState` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.

@ProviderFor(currentSketchEditor)
final currentSketchEditorProvider = CurrentSketchEditorProvider._();

/// L'édition de tracé du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un état au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `SketchEditorState` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.

final class CurrentSketchEditorProvider
    extends
        $FunctionalProvider<
          SketchEditorState,
          SketchEditorState,
          SketchEditorState
        >
    with $Provider<SketchEditorState> {
  /// L'édition de tracé du voyage ouvert, pour la scène et les panneaux.
  ///
  /// Sans voyage ouvert, un état au repos : une carte sans voyage n'a pas de
  /// tracé en cours, et personne n'a à s'en inquiéter.
  ///
  /// Pas de `select` ici : un `SketchEditorState` n'a pas d'égalité de valeur, donc
  /// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
  /// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
  /// sélectionnent eux-mêmes ce qui les intéresse.
  CurrentSketchEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentSketchEditorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentSketchEditorHash();

  @$internal
  @override
  $ProviderElement<SketchEditorState> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SketchEditorState create(Ref ref) {
    return currentSketchEditor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SketchEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SketchEditorState>(value),
    );
  }
}

String _$currentSketchEditorHash() =>
    r'0921be1b4c964a2f7737826176d0a4470f19bda0';
