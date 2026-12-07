// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'atlas_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le territoire dont on regarde la planche. `null` : le monde, dont on ne
/// connaît pas encore l'identifiant (il arrive avec la première planche).

@ProviderFor(AtlasFrame)
final atlasFrameProvider = AtlasFrameProvider._();

/// Le territoire dont on regarde la planche. `null` : le monde, dont on ne
/// connaît pas encore l'identifiant (il arrive avec la première planche).
final class AtlasFrameProvider
    extends $NotifierProvider<AtlasFrame, TerritoryId?> {
  /// Le territoire dont on regarde la planche. `null` : le monde, dont on ne
  /// connaît pas encore l'identifiant (il arrive avec la première planche).
  AtlasFrameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasFrameProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasFrameHash();

  @$internal
  @override
  AtlasFrame create() => AtlasFrame();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TerritoryId? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TerritoryId?>(value),
    );
  }
}

String _$atlasFrameHash() => r'7c62e886f3d56f22ca28c16cec7dbad58ffebe03';

/// Le territoire dont on regarde la planche. `null` : le monde, dont on ne
/// connaît pas encore l'identifiant (il arrive avec la première planche).

abstract class _$AtlasFrame extends $Notifier<TerritoryId?> {
  TerritoryId? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TerritoryId?, TerritoryId?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TerritoryId?, TerritoryId?>,
              TerritoryId?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// L'arbre entier des territoires, téléchargé une fois par lancement.
///
/// Mesuré sur les contours réellement stockés, une région pèse une quarantaine
/// de points : les 4 600 régions du monde tiennent en trois mégaoctets. Tout
/// garder fait disparaître une requête par navigation — la planche, les
/// ancêtres et le territoire sous le doigt se calculent ici. Il ne reste à
/// demander que les voyages.
///
/// **Il arrive en deux temps**, et c'est pour ça que ce flux émet deux fois :
/// l'ossature — identité, parent, nom, boîte, teinte — pèse quelques centaines
/// de kio et suffit à composer une planche, à remonter les ancêtres et à
/// chercher par nom ; les contours sont cent fois plus lourds et suivent
/// derrière. Mesuré : tout attendre d'un bloc tenait l'Atlas bloqué dix
/// secondes à la première ouverture, pour des formes dont il n'a besoin que
/// pour peindre.
///
/// Un échec des contours laisse l'ossature en place : on navigue sans voir les
/// aplats plutôt que de ne rien voir du tout.
///
/// **En mémoire et non sur disque** : un cache disque demanderait
/// `path_provider` et un format à écrire, et ce qu'il économise — le
/// téléchargement d'un démarrage à froid — se mesure avant de se construire.
/// La version est déjà là pour ça, elle attend son cache.

@ProviderFor(territoryAtlas)
final territoryAtlasProvider = TerritoryAtlasProvider._();

/// L'arbre entier des territoires, téléchargé une fois par lancement.
///
/// Mesuré sur les contours réellement stockés, une région pèse une quarantaine
/// de points : les 4 600 régions du monde tiennent en trois mégaoctets. Tout
/// garder fait disparaître une requête par navigation — la planche, les
/// ancêtres et le territoire sous le doigt se calculent ici. Il ne reste à
/// demander que les voyages.
///
/// **Il arrive en deux temps**, et c'est pour ça que ce flux émet deux fois :
/// l'ossature — identité, parent, nom, boîte, teinte — pèse quelques centaines
/// de kio et suffit à composer une planche, à remonter les ancêtres et à
/// chercher par nom ; les contours sont cent fois plus lourds et suivent
/// derrière. Mesuré : tout attendre d'un bloc tenait l'Atlas bloqué dix
/// secondes à la première ouverture, pour des formes dont il n'a besoin que
/// pour peindre.
///
/// Un échec des contours laisse l'ossature en place : on navigue sans voir les
/// aplats plutôt que de ne rien voir du tout.
///
/// **En mémoire et non sur disque** : un cache disque demanderait
/// `path_provider` et un format à écrire, et ce qu'il économise — le
/// téléchargement d'un démarrage à froid — se mesure avant de se construire.
/// La version est déjà là pour ça, elle attend son cache.

final class TerritoryAtlasProvider
    extends
        $FunctionalProvider<
          AsyncValue<TerritoryAtlas>,
          TerritoryAtlas,
          Stream<TerritoryAtlas>
        >
    with $FutureModifier<TerritoryAtlas>, $StreamProvider<TerritoryAtlas> {
  /// L'arbre entier des territoires, téléchargé une fois par lancement.
  ///
  /// Mesuré sur les contours réellement stockés, une région pèse une quarantaine
  /// de points : les 4 600 régions du monde tiennent en trois mégaoctets. Tout
  /// garder fait disparaître une requête par navigation — la planche, les
  /// ancêtres et le territoire sous le doigt se calculent ici. Il ne reste à
  /// demander que les voyages.
  ///
  /// **Il arrive en deux temps**, et c'est pour ça que ce flux émet deux fois :
  /// l'ossature — identité, parent, nom, boîte, teinte — pèse quelques centaines
  /// de kio et suffit à composer une planche, à remonter les ancêtres et à
  /// chercher par nom ; les contours sont cent fois plus lourds et suivent
  /// derrière. Mesuré : tout attendre d'un bloc tenait l'Atlas bloqué dix
  /// secondes à la première ouverture, pour des formes dont il n'a besoin que
  /// pour peindre.
  ///
  /// Un échec des contours laisse l'ossature en place : on navigue sans voir les
  /// aplats plutôt que de ne rien voir du tout.
  ///
  /// **En mémoire et non sur disque** : un cache disque demanderait
  /// `path_provider` et un format à écrire, et ce qu'il économise — le
  /// téléchargement d'un démarrage à froid — se mesure avant de se construire.
  /// La version est déjà là pour ça, elle attend son cache.
  TerritoryAtlasProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'territoryAtlasProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$territoryAtlasHash();

  @$internal
  @override
  $StreamProviderElement<TerritoryAtlas> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<TerritoryAtlas> create(Ref ref) {
    return territoryAtlas(ref);
  }
}

String _$territoryAtlasHash() => r'eaac4ca2beccce3a182ea549838888a65482474d';

/// La planche du cadre courant : son contour, ses enfants, ses ancêtres.
///
/// Composée **en local** depuis l'arbre, donc sans requête : un clic ne coûte
/// plus que la page de voyages. `null` quand aucun territoire n'a été importé,
/// ou que le cadre a disparu d'un réimport — l'Atlas s'affiche vide plutôt
/// qu'en erreur.
///
/// Cadre `null` — la première ouverture, et elle seule — descend aussitôt sur
/// le continent de l'utilisateur : le monde en Mercator ne dit rien à
/// personne. Ça ne coûte plus rien depuis que l'arbre est en main. Le bouton
/// « remonter » passe l'identifiant du monde, pas `null`, donc y revenir à la
/// main n'est pas une première ouverture et n'y redescend pas.

@ProviderFor(atlasPlate)
final atlasPlateProvider = AtlasPlateProvider._();

/// La planche du cadre courant : son contour, ses enfants, ses ancêtres.
///
/// Composée **en local** depuis l'arbre, donc sans requête : un clic ne coûte
/// plus que la page de voyages. `null` quand aucun territoire n'a été importé,
/// ou que le cadre a disparu d'un réimport — l'Atlas s'affiche vide plutôt
/// qu'en erreur.
///
/// Cadre `null` — la première ouverture, et elle seule — descend aussitôt sur
/// le continent de l'utilisateur : le monde en Mercator ne dit rien à
/// personne. Ça ne coûte plus rien depuis que l'arbre est en main. Le bouton
/// « remonter » passe l'identifiant du monde, pas `null`, donc y revenir à la
/// main n'est pas une première ouverture et n'y redescend pas.

final class AtlasPlateProvider
    extends
        $FunctionalProvider<
          AsyncValue<AtlasPlate?>,
          AtlasPlate?,
          FutureOr<AtlasPlate?>
        >
    with $FutureModifier<AtlasPlate?>, $FutureProvider<AtlasPlate?> {
  /// La planche du cadre courant : son contour, ses enfants, ses ancêtres.
  ///
  /// Composée **en local** depuis l'arbre, donc sans requête : un clic ne coûte
  /// plus que la page de voyages. `null` quand aucun territoire n'a été importé,
  /// ou que le cadre a disparu d'un réimport — l'Atlas s'affiche vide plutôt
  /// qu'en erreur.
  ///
  /// Cadre `null` — la première ouverture, et elle seule — descend aussitôt sur
  /// le continent de l'utilisateur : le monde en Mercator ne dit rien à
  /// personne. Ça ne coûte plus rien depuis que l'arbre est en main. Le bouton
  /// « remonter » passe l'identifiant du monde, pas `null`, donc y revenir à la
  /// main n'est pas une première ouverture et n'y redescend pas.
  AtlasPlateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasPlateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasPlateHash();

  @$internal
  @override
  $FutureProviderElement<AtlasPlate?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AtlasPlate?> create(Ref ref) {
    return atlasPlate(ref);
  }
}

String _$atlasPlateHash() => r'c217b5da3519c91344871de6c5af3c8f1b98b1e0';

/// Les territoires choisis dans le cadre, par le lasso. Vide : tout le cadre.
///
/// Se remet à vide à chaque changement de cadre : une sélection ne survit pas
/// au changement d'échelle, ses territoires n'y existent plus.

@ProviderFor(AtlasSelection)
final atlasSelectionProvider = AtlasSelectionProvider._();

/// Les territoires choisis dans le cadre, par le lasso. Vide : tout le cadre.
///
/// Se remet à vide à chaque changement de cadre : une sélection ne survit pas
/// au changement d'échelle, ses territoires n'y existent plus.
final class AtlasSelectionProvider
    extends $NotifierProvider<AtlasSelection, Set<TerritoryId>> {
  /// Les territoires choisis dans le cadre, par le lasso. Vide : tout le cadre.
  ///
  /// Se remet à vide à chaque changement de cadre : une sélection ne survit pas
  /// au changement d'échelle, ses territoires n'y existent plus.
  AtlasSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasSelectionHash();

  @$internal
  @override
  AtlasSelection create() => AtlasSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<TerritoryId> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<TerritoryId>>(value),
    );
  }
}

String _$atlasSelectionHash() => r'0ba2ab82b50c3c1081c32b8c9a4f1ac310c97edb';

/// Les territoires choisis dans le cadre, par le lasso. Vide : tout le cadre.
///
/// Se remet à vide à chaque changement de cadre : une sélection ne survit pas
/// au changement d'échelle, ses territoires n'y existent plus.

abstract class _$AtlasSelection extends $Notifier<Set<TerritoryId>> {
  Set<TerritoryId> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<TerritoryId>, Set<TerritoryId>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<TerritoryId>, Set<TerritoryId>>,
              Set<TerritoryId>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Charge la bibliothèque de la sélection, page par page.
///
/// Repart de la première page à chaque changement de sélection ou de filtres :
/// le classement du serveur est propre à une sélection, on ne peut pas y
/// recoller les pages d'une autre.

@ProviderFor(AtlasLibrary)
final atlasLibraryProvider = AtlasLibraryProvider._();

/// Charge la bibliothèque de la sélection, page par page.
///
/// Repart de la première page à chaque changement de sélection ou de filtres :
/// le classement du serveur est propre à une sélection, on ne peut pas y
/// recoller les pages d'une autre.
final class AtlasLibraryProvider
    extends $NotifierProvider<AtlasLibrary, AtlasLibraryState> {
  /// Charge la bibliothèque de la sélection, page par page.
  ///
  /// Repart de la première page à chaque changement de sélection ou de filtres :
  /// le classement du serveur est propre à une sélection, on ne peut pas y
  /// recoller les pages d'une autre.
  AtlasLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasLibraryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasLibraryHash();

  @$internal
  @override
  AtlasLibrary create() => AtlasLibrary();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AtlasLibraryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AtlasLibraryState>(value),
    );
  }
}

String _$atlasLibraryHash() => r'7214ad826f71ab6c5ea0291223ab284d2f46c6cb';

/// Charge la bibliothèque de la sélection, page par page.
///
/// Repart de la première page à chaque changement de sélection ou de filtres :
/// le classement du serveur est propre à une sélection, on ne peut pas y
/// recoller les pages d'une autre.

abstract class _$AtlasLibrary extends $Notifier<AtlasLibraryState> {
  AtlasLibraryState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AtlasLibraryState, AtlasLibraryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AtlasLibraryState, AtlasLibraryState>,
              AtlasLibraryState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// La fenêtre visible de la bibliothèque, poussée par son défilement.
///
/// C'est elle qui décide des tracés dessinés sur la planche : seuls les
/// voyages qu'on voit en bas sont tracés en haut.

@ProviderFor(AtlasVisibleRows)
final atlasVisibleRowsProvider = AtlasVisibleRowsProvider._();

/// La fenêtre visible de la bibliothèque, poussée par son défilement.
///
/// C'est elle qui décide des tracés dessinés sur la planche : seuls les
/// voyages qu'on voit en bas sont tracés en haut.
final class AtlasVisibleRowsProvider
    extends $NotifierProvider<AtlasVisibleRows, ({int first, int last})> {
  /// La fenêtre visible de la bibliothèque, poussée par son défilement.
  ///
  /// C'est elle qui décide des tracés dessinés sur la planche : seuls les
  /// voyages qu'on voit en bas sont tracés en haut.
  AtlasVisibleRowsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasVisibleRowsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasVisibleRowsHash();

  @$internal
  @override
  AtlasVisibleRows create() => AtlasVisibleRows();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({int first, int last}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({int first, int last})>(value),
    );
  }
}

String _$atlasVisibleRowsHash() => r'55d56014aa957e47711a99a440c79508e8c5b5d4';

/// La fenêtre visible de la bibliothèque, poussée par son défilement.
///
/// C'est elle qui décide des tracés dessinés sur la planche : seuls les
/// voyages qu'on voit en bas sont tracés en haut.

abstract class _$AtlasVisibleRows extends $Notifier<({int first, int last})> {
  ({int first, int last}) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<({int first, int last}), ({int first, int last})>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<({int first, int last}), ({int first, int last})>,
              ({int first, int last}),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Les voyages à tracer sur la planche, avec leur numéro de légende.

@ProviderFor(atlasVisibleTrips)
final atlasVisibleTripsProvider = AtlasVisibleTripsProvider._();

/// Les voyages à tracer sur la planche, avec leur numéro de légende.

final class AtlasVisibleTripsProvider
    extends
        $FunctionalProvider<
          List<AtlasTripRow>,
          List<AtlasTripRow>,
          List<AtlasTripRow>
        >
    with $Provider<List<AtlasTripRow>> {
  /// Les voyages à tracer sur la planche, avec leur numéro de légende.
  AtlasVisibleTripsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'atlasVisibleTripsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$atlasVisibleTripsHash();

  @$internal
  @override
  $ProviderElement<List<AtlasTripRow>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<AtlasTripRow> create(Ref ref) {
    return atlasVisibleTrips(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<AtlasTripRow> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<AtlasTripRow>>(value),
    );
  }
}

String _$atlasVisibleTripsHash() => r'2527cd7fe01e3a9caee1d4e88ac3e07705d35abe';
