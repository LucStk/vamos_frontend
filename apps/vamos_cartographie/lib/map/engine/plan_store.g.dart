// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'éditeur de plan, monté.
///
/// Tout ce qu'il fait est dans `PlanEditor` (`trip_application`), auprès de
/// `RouteEditor` : ici on ne lui donne que ce qu'il ne peut pas avoir —
/// l'appareil où les plans sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentPlanProvider].

@ProviderFor(PlanStoreNotifier)
final planStoreProvider = PlanStoreNotifierFamily._();

/// L'éditeur de plan, monté.
///
/// Tout ce qu'il fait est dans `PlanEditor` (`trip_application`), auprès de
/// `RouteEditor` : ici on ne lui donne que ce qu'il ne peut pas avoir —
/// l'appareil où les plans sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentPlanProvider].
final class PlanStoreNotifierProvider
    extends $NotifierProvider<PlanStoreNotifier, PlanStore> {
  /// L'éditeur de plan, monté.
  ///
  /// Tout ce qu'il fait est dans `PlanEditor` (`trip_application`), auprès de
  /// `RouteEditor` : ici on ne lui donne que ce qu'il ne peut pas avoir —
  /// l'appareil où les plans sont gardés, la caméra qui traduit les
  /// coordonnées, la route telle qu'elle est.
  ///
  /// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
  /// caméra, et sa durée de vie suit le mode.
  ///
  /// La scène et les panneaux le lisent par [currentPlanProvider].
  PlanStoreNotifierProvider._({
    required PlanStoreNotifierFamily super.from,
    required TripId super.argument,
  }) : super(
         retry: null,
         name: r'planStoreProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$planStoreNotifierHash();

  @override
  String toString() {
    return r'planStoreProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PlanStoreNotifier create() => PlanStoreNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlanStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlanStore>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PlanStoreNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$planStoreNotifierHash() => r'636bd8051636f803ed68c083a152ba70a1143073';

/// L'éditeur de plan, monté.
///
/// Tout ce qu'il fait est dans `PlanEditor` (`trip_application`), auprès de
/// `RouteEditor` : ici on ne lui donne que ce qu'il ne peut pas avoir —
/// l'appareil où les plans sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentPlanProvider].

final class PlanStoreNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          PlanStoreNotifier,
          PlanStore,
          PlanStore,
          PlanStore,
          TripId
        > {
  PlanStoreNotifierFamily._()
    : super(
        retry: null,
        name: r'planStoreProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// L'éditeur de plan, monté.
  ///
  /// Tout ce qu'il fait est dans `PlanEditor` (`trip_application`), auprès de
  /// `RouteEditor` : ici on ne lui donne que ce qu'il ne peut pas avoir —
  /// l'appareil où les plans sont gardés, la caméra qui traduit les
  /// coordonnées, la route telle qu'elle est.
  ///
  /// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
  /// caméra, et sa durée de vie suit le mode.
  ///
  /// La scène et les panneaux le lisent par [currentPlanProvider].

  PlanStoreNotifierProvider call(TripId tripId) =>
      PlanStoreNotifierProvider._(argument: tripId, from: this);

  @override
  String toString() => r'planStoreProvider';
}

/// L'éditeur de plan, monté.
///
/// Tout ce qu'il fait est dans `PlanEditor` (`trip_application`), auprès de
/// `RouteEditor` : ici on ne lui donne que ce qu'il ne peut pas avoir —
/// l'appareil où les plans sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentPlanProvider].

abstract class _$PlanStoreNotifier extends $Notifier<PlanStore> {
  late final _$args = ref.$arg as TripId;
  TripId get tripId => _$args;

  PlanStore build(TripId tripId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlanStore, PlanStore>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlanStore, PlanStore>,
              PlanStore,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// L'édition de plan du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un état au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `PlanStore` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.

@ProviderFor(currentPlan)
final currentPlanProvider = CurrentPlanProvider._();

/// L'édition de plan du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un état au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `PlanStore` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.

final class CurrentPlanProvider
    extends $FunctionalProvider<PlanStore, PlanStore, PlanStore>
    with $Provider<PlanStore> {
  /// L'édition de plan du voyage ouvert, pour la scène et les panneaux.
  ///
  /// Sans voyage ouvert, un état au repos : une carte sans voyage n'a pas de
  /// tracé en cours, et personne n'a à s'en inquiéter.
  ///
  /// Pas de `select` ici : un `PlanStore` n'a pas d'égalité de valeur, donc
  /// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
  /// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
  /// sélectionnent eux-mêmes ce qui les intéresse.
  CurrentPlanProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentPlanProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentPlanHash();

  @$internal
  @override
  $ProviderElement<PlanStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlanStore create(Ref ref) {
    return currentPlan(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlanStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlanStore>(value),
    );
  }
}

String _$currentPlanHash() => r'da57810989a487cdef16be3f6c68499985ebf65f';
