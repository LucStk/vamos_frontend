import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/domain/route.dart';
import 'package:trip_application/src/route/domain/route_source.dart';
import 'package:trip_application/src/route/domain/spans/spans.dart';

/// La route d'un trip et ses pistes, dans UNE seule valeur immuable.
///
/// Les `startIndex` de toutes les pistes sont des indices dans `route` : ils ne
/// sont cohérents qu'ensemble. D'où un seul store, remplacé d'un bloc par le
/// serveur, plutôt qu'un store par piste qui pourrait exposer une route à la
/// version N et une piste à la version N-1.
class RouteStore {
  final GraphNode<RouteFields>? route;

  /// Piste modalité. Modifiable de façon optimiste (modalité, recalcul) :
  /// d'où les nœuds révisés de GraphCollectionStore.
  final GraphCollectionStore<MobilitySpanFields> mobilitySpans;

  /// Piste d'édition. Jamais modifié côté client, remplacé en bloc par le
  /// serveur : une liste suffit, triée par `startIndex` dès la construction.
  final List<EditSpan> editSpans;

  const RouteStore({
    required this.route,
    required this.mobilitySpans,
    required this.editSpans,
  });

  const RouteStore.empty()
    : route = null,
      mobilitySpans = const GraphCollectionStore<MobilitySpanFields>(),
      editSpans = const [];

  /// Monte un store à partir de modèles confirmés par le serveur
  /// (chargement d'un trip). `route == null` : le trip n'a pas de route.
  factory RouteStore.fromRemote({
    RouteRemoteModel? route,
    Iterable<MobilitySpanFields> mobilitySpans = const [],
    Iterable<EditSpan> editSpans = const [],
  }) {
    if (route == null) return const RouteStore.empty();
    return RouteStore(
      route: GraphNode<RouteFields>.initial(route),
      mobilitySpans: _upsertMobility(
        const GraphCollectionStore<MobilitySpanFields>(),
        mobilitySpans,
      ),
      editSpans: _sortedEdits(editSpans),
    );
  }

  RouteStore withRoute(GraphNode<RouteFields>? route) => RouteStore(
    route: route,
    mobilitySpans: mobilitySpans,
    editSpans: editSpans,
  );

  /// Après une édition : remplace la route et TOUTES ses pistes d'un coup, en
  /// gardant la révision des nœuds existants.
  RouteStore replacedByServer({
    required RouteRemoteModel remoteRoute,
    required Iterable<MobilitySpanFields> remoteMobilitySpans,
    required Iterable<EditSpan> remoteEditSpans,
  }) {
    return RouteStore(
      route:
          route?.set(remoteRoute) ??
          GraphNode<RouteFields>.initial(remoteRoute),
      mobilitySpans: _upsertMobility(mobilitySpans, remoteMobilitySpans),
      editSpans: _sortedEdits(remoteEditSpans),
    );
  }

  /// Reconstruit la collection depuis le serveur. Un span absent de la réponse
  /// disparaît (fusionné ou remplacé côté serveur) ; un span connu garde sa
  /// révision ; un nouveau span part d'un nœud initial.
  static GraphCollectionStore<MobilitySpanFields> _upsertMobility(
    GraphCollectionStore<MobilitySpanFields> previous,
    Iterable<MobilitySpanFields> remote,
  ) => remote.fold(const GraphCollectionStore<MobilitySpanFields>(), (
    acc,
    span,
  ) {
    final existing = previous.get(span.id);
    return acc.replaceNode(
      existing?.set(span) ?? GraphNode<MobilitySpanFields>.initial(span),
    );
  });

  static List<EditSpan> _sortedEdits(Iterable<EditSpan> spans) =>
      List.unmodifiable(
        [...spans]..sort((a, b) => a.startIndex.compareTo(b.startIndex)),
      );

  RouteStore copyWith({
    GraphCollectionStore<MobilitySpanFields>? mobilitySpans,
  }) => RouteStore(
    route: route,
    mobilitySpans: mobilitySpans ?? this.mobilitySpans,
    editSpans: editSpans,
  );
}

/// Modifications optimistes. Seule la piste modalité en a : créer ou supprimer
/// un span est toujours une décision du serveur (découpe, fusion), qui revient
/// par `replacedByServer`.
extension RouteStoreActions on RouteStore {
  /// Changement de modalité ou marquage « recalcul en cours ». Ne touche
  /// jamais `startIndex` : l'ordre des spans ne bouge pas.
  RouteStore setMobilitySpan(MobilitySpanFields span) =>
      copyWith(mobilitySpans: mobilitySpans.setNode(span));

  RouteStore rollbackMobilitySpan(MobilitySpanId id) =>
      copyWith(mobilitySpans: mobilitySpans.rollbackNode(id));

  RouteStore patchRoute(RoutePatchModel value) =>
      withRoute(route?.set(value) ?? GraphNode<RouteFields>.initial(value));

  /// La route que donnent ses calques ([RouteSource.derive]), montrée avant
  /// que le serveur ne l'ait recalculée : géométrie et piste modalité sont
  /// des patchs, la piste d'édition est vidée (ses indices ne valent plus).
  /// [derived] null : il ne reste rien de la route. Sans route encore, rien
  /// ne change : c'est le serveur qui la fait naître.
  RouteStore derivedFromLayers(DerivedRoute? derived, RouteSource? source) {
    final node = route;
    if (node == null) return this;
    if (derived == null) return const RouteStore.empty();
    final current = node.current;
    return RouteStore(
      route: node.set(
        RoutePatchModel.internal(
          id: current.id,
          geometry: derived.geometry,
          startPoint: derived.geometry.first,
          bounds: current.bounds,
          source: source,
        ),
      ),
      mobilitySpans: derived.mobilities.indexed.fold(
        const GraphCollectionStore<MobilitySpanFields>(),
        (acc, span) => acc.replaceNode(
          GraphNode<MobilitySpanFields>.initial(
            MobilitySpanPatchModel(
              // Le même d'un recalcul à l'autre : sous le doigt, il y en a un
              // par image, et chaque id neuf laissait ses providers derrière.
              id: Id('derived-${span.$1}'),
              startIndex: span.$2.startIndex,
              mobilityType: span.$2.mobility,
            ),
          ),
        ),
      ),
      editSpans: const [],
    );
  }

  /// Annule un patch. Un nœud jamais confirmé par le serveur disparaît,
  /// car GraphNode.rollback() le laisserait tel quel.
  RouteStore rollbackRoute() {
    final node = route;
    if (node == null) return this;
    return withRoute(node.isPendingCreation ? null : node.rollback());
  }
}
