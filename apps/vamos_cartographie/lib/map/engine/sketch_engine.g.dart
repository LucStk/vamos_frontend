// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sketch_engine.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'engine du tracé, monté.
///
/// Il tient le tracé en cours (`SketchEngine`, dans `trip_application`) et
/// répond aux gestes que les modes lui dispatchent. C'est aussi lui qui écrit
/// sur l'appareil : traduire des offsets en latitudes demande la caméra, et
/// choisir entre plan neuf, fourche et réécriture d'arête demande les plans
/// gardés — deux choses que le moteur n'a pas et n'a pas à avoir.
///
/// La scène et les panneaux le lisent par `currentSketchProvider`, qui suit le
/// voyage ouvert.

@ProviderFor(SketchEngineNotifier)
final sketchEngineProvider = SketchEngineNotifierFamily._();

/// L'engine du tracé, monté.
///
/// Il tient le tracé en cours (`SketchEngine`, dans `trip_application`) et
/// répond aux gestes que les modes lui dispatchent. C'est aussi lui qui écrit
/// sur l'appareil : traduire des offsets en latitudes demande la caméra, et
/// choisir entre plan neuf, fourche et réécriture d'arête demande les plans
/// gardés — deux choses que le moteur n'a pas et n'a pas à avoir.
///
/// La scène et les panneaux le lisent par `currentSketchProvider`, qui suit le
/// voyage ouvert.
final class SketchEngineNotifierProvider
    extends $NotifierProvider<SketchEngineNotifier, SketchEngine> {
  /// L'engine du tracé, monté.
  ///
  /// Il tient le tracé en cours (`SketchEngine`, dans `trip_application`) et
  /// répond aux gestes que les modes lui dispatchent. C'est aussi lui qui écrit
  /// sur l'appareil : traduire des offsets en latitudes demande la caméra, et
  /// choisir entre plan neuf, fourche et réécriture d'arête demande les plans
  /// gardés — deux choses que le moteur n'a pas et n'a pas à avoir.
  ///
  /// La scène et les panneaux le lisent par `currentSketchProvider`, qui suit le
  /// voyage ouvert.
  SketchEngineNotifierProvider._({
    required SketchEngineNotifierFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'sketchEngineProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sketchEngineNotifierHash();

  @override
  String toString() {
    return r'sketchEngineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SketchEngineNotifier create() => SketchEngineNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SketchEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SketchEngine>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SketchEngineNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sketchEngineNotifierHash() =>
    r'fe96e5933cbbcb2eeaa7ec2f2a1a6462988fbdd5';

/// L'engine du tracé, monté.
///
/// Il tient le tracé en cours (`SketchEngine`, dans `trip_application`) et
/// répond aux gestes que les modes lui dispatchent. C'est aussi lui qui écrit
/// sur l'appareil : traduire des offsets en latitudes demande la caméra, et
/// choisir entre plan neuf, fourche et réécriture d'arête demande les plans
/// gardés — deux choses que le moteur n'a pas et n'a pas à avoir.
///
/// La scène et les panneaux le lisent par `currentSketchProvider`, qui suit le
/// voyage ouvert.

final class SketchEngineNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          SketchEngineNotifier,
          SketchEngine,
          SketchEngine,
          SketchEngine,
          TripId
        > {
  SketchEngineNotifierFamily._()
    : super(
        retry: null,
        name: r'sketchEngineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// L'engine du tracé, monté.
  ///
  /// Il tient le tracé en cours (`SketchEngine`, dans `trip_application`) et
  /// répond aux gestes que les modes lui dispatchent. C'est aussi lui qui écrit
  /// sur l'appareil : traduire des offsets en latitudes demande la caméra, et
  /// choisir entre plan neuf, fourche et réécriture d'arête demande les plans
  /// gardés — deux choses que le moteur n'a pas et n'a pas à avoir.
  ///
  /// La scène et les panneaux le lisent par `currentSketchProvider`, qui suit le
  /// voyage ouvert.

  SketchEngineNotifierProvider call(TripId tripId) =>
      SketchEngineNotifierProvider._(argument: tripId, from: this);

  @override
  String toString() => r'sketchEngineProvider';
}

/// L'engine du tracé, monté.
///
/// Il tient le tracé en cours (`SketchEngine`, dans `trip_application`) et
/// répond aux gestes que les modes lui dispatchent. C'est aussi lui qui écrit
/// sur l'appareil : traduire des offsets en latitudes demande la caméra, et
/// choisir entre plan neuf, fourche et réécriture d'arête demande les plans
/// gardés — deux choses que le moteur n'a pas et n'a pas à avoir.
///
/// La scène et les panneaux le lisent par `currentSketchProvider`, qui suit le
/// voyage ouvert.

abstract class _$SketchEngineNotifier extends $Notifier<SketchEngine> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  SketchEngine build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SketchEngine, SketchEngine>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SketchEngine, SketchEngine>,
              SketchEngine,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// L'engine du tracé du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un engine au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `SketchEngine` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.

@ProviderFor(currentSketch)
final currentSketchProvider = CurrentSketchProvider._();

/// L'engine du tracé du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un engine au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `SketchEngine` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.

final class CurrentSketchProvider
    extends $FunctionalProvider<SketchEngine, SketchEngine, SketchEngine>
    with $Provider<SketchEngine> {
  /// L'engine du tracé du voyage ouvert, pour la scène et les panneaux.
  ///
  /// Sans voyage ouvert, un engine au repos : une carte sans voyage n'a pas de
  /// tracé en cours, et personne n'a à s'en inquiéter.
  ///
  /// Pas de `select` ici : un `SketchEngine` n'a pas d'égalité de valeur, donc
  /// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
  /// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
  /// sélectionnent eux-mêmes ce qui les intéresse.
  CurrentSketchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentSketchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentSketchHash();

  @$internal
  @override
  $ProviderElement<SketchEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SketchEngine create(Ref ref) {
    return currentSketch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SketchEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SketchEngine>(value),
    );
  }
}

String _$currentSketchHash() => r'6e1ff90e649e033165fcefb169dc4113ec0b0079';
