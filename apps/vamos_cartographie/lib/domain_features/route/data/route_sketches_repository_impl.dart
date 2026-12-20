import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/route/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/mobility_type_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/route_mappers.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:path_editor/path_editor.dart';

/// Les plans d'un voyage, gardés **au serveur** (`RouteSketch`) : ils suivent
/// l'utilisateur d'un appareil à l'autre.
///
/// Le serveur reçoit le plan tel que [StoredSketch.toJson] l'écrit, et le
/// vérifie avec les mêmes règles que lui.
///
/// `PlanEditor` relit les plans avant chaque écriture, et un trait en écrit
/// une à chaque geste : sans mémoire, chaque geste coûterait un aller-retour
/// de lecture. Les plans d'un voyage sont donc lus une fois, puis tenus ici ;
/// les écritures les changent en mémoire tout de suite et partent au serveur
/// dans l'ordre où elles ont été faites. Le serveur garde de toute façon la
/// modification la plus récente, même si deux écritures se croisaient.
///
/// Optimiste : [save] et [remove] rendent la main dès la mémoire changée,
/// sans attendre le serveur. Le crayon, la gomme et Annuler n'ont ainsi
/// jamais à attendre le réseau. Comme un `GraphNode`, chaque plan garde la
/// dernière valeur que le serveur a confirmée : si sa dernière écriture est
/// refusée, il y revient, et [onPlansReverted] le dit.
///
/// Le rangement des calques et leurs compositions arrivent avec eux, et
/// s'écrivent de la même façon.
final class RouteSketchesRepositoryImpl
    implements StoredSketchesRepository<TripId>, LayersRepository<TripId> {
  RouteSketchesRepositoryImpl(
    this._client, {
    StoredSketchesStore? device,
    this.onLayerChanged,
    this.onPlansReverted,
  }) : _device = device ?? const StoredSketchesStore();

  final Client _client;

  /// Un calque vient de changer en mémoire ([plans] : tous ceux du voyage,
  /// tels qu'ils sont maintenant) ; [written] se termine quand le serveur a
  /// gardé l'écriture. La route qui passe par lui doit le suivre.
  final void Function(
    TripId tripId,
    Id<StoredSketch> layer,
    List<StoredSketch> plans,
    Future<void> written,
  )?
  onLayerChanged;

  /// Le serveur a refusé une écriture : les plans de ce voyage sont revenus,
  /// en mémoire, à ce qu'il en garde. Ce qui les lit doit les relire.
  final void Function(TripId tripId, Object error, StackTrace stack)?
  onPlansReverted;

  /// Là où les plans étaient gardés avant : relu une fois par voyage, pour
  /// que rien de ce qui y était ne se perde.
  final StoredSketchesStore _device;

  final _loaded = <TripId, Future<List<StoredSketch>>>{};

  /// Le rangement des calques de chaque voyage lu : leur ordre, du dessus au
  /// dessous, et ceux qui sont masqués. Tenu ici, comme les plans.
  final _arranged = <TripId, LayerArrangement>{};

  /// Les calques composés de chaque voyage lu, tenus comme les plans.
  final _compositions = <TripId, List<StoredComposition>>{};

  /// La dernière écriture partie pour chaque voyage : la suivante l'attend.
  final _pending = <TripId, Future<void>>{};

  /// Les plans de chaque voyage tels que le serveur les a confirmés : ce
  /// qu'on remet quand il refuse une écriture.
  final _confirmed = <TripId, Map<Id<StoredSketch>, StoredSketch>>{};

  /// La dernière écriture de chaque plan. Seule elle peut le faire revenir :
  /// une plus ancienne refusée est de toute façon dépassée par elle.
  final _latest = <(TripId, Id<StoredSketch>), Future<void>>{};

  @override
  Future<List<StoredSketch>> load(TripId tripId) async {
    final plans = await (_loaded[tripId] ??= _fetch(tripId).catchError((
      Object e,
    ) {
      // Un échec ne doit pas rester en mémoire : la lecture suivante réessaie.
      _loaded.remove(tripId);
      throw e;
    }));
    return [...plans]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<void> save(TripId tripId, StoredSketch plan) async {
    final plans = await load(tripId);
    final now = [
      plan,
      for (final p in plans)
        if (p.id != plan.id) p,
    ];
    _loaded[tripId] = Future.value(now);
    final written = _send(tripId, () => _upload(tripId, plan));
    _settle(tripId, plan.id, written, confirmed: plan);
    onLayerChanged?.call(tripId, plan.id, now, written);
  }

  @override
  Future<void> remove(TripId tripId, Id<StoredSketch> planId) async {
    final plans = await load(tripId);
    final now = [
      for (final p in plans)
        if (p.id != planId) p,
    ];
    _loaded[tripId] = Future.value(now);
    final written = _send(
      tripId,
      () => _client.execute(
        GDeleteRouteSketchReq(
          vars: GDeleteRouteSketchVars(
            tripId: tripId.value,
            sketchId: planId.value,
          ),
        ),
      ),
    );
    _settle(tripId, planId, written, confirmed: null);
    onLayerChanged?.call(tripId, planId, now, written);
  }

  /// Suit l'écriture [written] du plan [planId] : gardée, [confirmed] devient
  /// ce que le serveur en sait (null : il ne l'a plus) ; refusée, et si rien
  /// de plus récent n'a été écrit de ce plan, la mémoire revient à ce qu'il
  /// en sait.
  void _settle(
    TripId tripId,
    Id<StoredSketch> planId,
    Future<void> written, {
    required StoredSketch? confirmed,
  }) {
    final key = (tripId, planId);
    _latest[key] = written;
    final server = _confirmed[tripId];
    written.then(
      (_) {
        if (confirmed == null) {
          server?.remove(planId);
        } else {
          server?[planId] = confirmed;
        }
        if (identical(_latest[key], written)) _latest.remove(key);
      },
      onError: (Object e, StackTrace stack) async {
        if (!identical(_latest[key], written)) return;
        _latest.remove(key);
        final loaded = _loaded[tripId];
        // Relus depuis : la mémoire est déjà celle du serveur.
        if (loaded == null || !identical(server, _confirmed[tripId])) return;
        final kept = server?[planId];
        final plans = await loaded;
        _loaded[tripId] = Future.value([
          ?kept,
          for (final p in plans)
            if (p.id != planId) p,
        ]);
        onPlansReverted?.call(tripId, e, stack);
      },
    );
  }

  @override
  void forget(TripId tripId) {
    _loaded.remove(tripId);
    _confirmed.remove(tripId);
  }

  /// Part à la suite des écritures déjà parties ; le calque calculé entre en
  /// mémoire quand le serveur l'a gardé.
  @override
  Future<RoutingFailure?> compute(
    TripId tripId, {
    required Id<StoredSketch> planId,
    required List<LatLng> points,
    required MobilityType mobility,
  }) async {
    await load(tripId);
    final data = await _send(
      tripId,
      () => _client.execute(
        GRouteLayerReq(
          vars: GRouteLayerVars(
            tripId: tripId.value,
            input: GRouteLayerInput(
              sketchId: Value.present(planId.value),
              points: points.toGQLInput(),
              mobilityType: mobility.toGQL(),
              direct: true,
            ),
          ),
        ),
      ),
    );
    final plan = _fromServer(data.routeLayer.sketch);
    _confirmed[tripId]?[plan.id] = plan;
    final plans = await load(tripId);
    _loaded[tripId] = Future.value([
      plan,
      for (final p in plans)
        if (p.id != plan.id) p,
    ]);
    return data.routeLayer.refinementError?.toRoutingFailure();
  }

  /// Le rangement des calques du voyage, tel que lu ou dernièrement écrit.
  /// Vide tant que les plans n'ont pas été lus.
  @override
  LayerArrangement arrangementOf(TripId tripId) =>
      _arranged[tripId] ?? const (order: [], hidden: {}, folders: []);

  /// Range les calques ([order], du dessus au dessous) et masque [hidden].
  /// Le rangement change ici tout de suite et part au serveur à la suite des
  /// écritures déjà parties.
  @override
  Future<void> arrange(TripId tripId, LayerArrangement arrangement) {
    _arranged[tripId] = arrangement;
    return _send(
      tripId,
      () => _client.execute(
        GArrangeRouteSketchesReq(
          vars: GArrangeRouteSketchesVars(
            tripId: tripId.value,
            order: arrangement.order,
            hidden: arrangement.hidden.toList(),
            folders: Value.present([
              for (final f in arrangement.folders) f.toJson(),
            ]),
          ),
        ),
      ),
    );
  }

  /// Les écritures d'un voyage partent l'une après l'autre. Un échec est rendu
  /// à celui qui écrivait, mais ne bloque pas les suivantes.
  Future<T> _send<T>(TripId tripId, Future<T> Function() write) {
    final next = (_pending[tripId] ?? Future<void>.value())
        .catchError((Object _) {})
        .then((_) => write());
    _pending[tripId] = next;
    return next;
  }

  Future<List<StoredSketch>> _fetch(TripId tripId) async {
    final data = await _client.execute(
      GFetchRouteSketchesReq(
        vars: GFetchRouteSketchesVars(tripId: tripId.value),
      ),
    );
    final compositions = await _client.execute(
      GFetchRouteCompositionsReq(
        vars: GFetchRouteCompositionsVars(tripId: tripId.value),
      ),
    );
    final folders = await _client.execute(
      GFetchLayerFoldersReq(vars: GFetchLayerFoldersVars(tripId: tripId.value)),
    );
    final plans = <StoredSketch>[];
    final ranked = <(int, String)>[];
    final hidden = <String>{};
    final composed = <StoredComposition>[];
    for (final raw in compositions.routeCompositions) {
      try {
        composed.add(_compositionFromServer(raw));
      } on FormatException {
        continue;
      }
      if (raw.rank case final rank?) ranked.add((rank, raw.id));
      if (raw.hidden) hidden.add(raw.id);
    }
    _compositions[tripId] = composed;
    for (final raw in data.routeSketches) {
      try {
        final plan = _fromServer(raw);
        plans.add(plan);
        if (raw.rank case final rank?) ranked.add((rank, raw.id));
        if (raw.hidden) hidden.add(raw.id);
      } on FormatException {
        // Le serveur vérifie ce qu'il garde : un plan qu'on ne relit pas ici
        // vient d'une autre version de l'application. On ne le devine pas.
        continue;
      }
    }
    ranked.sort((a, b) => a.$1.compareTo(b.$1));
    _arranged[tripId] = (
      order: [for (final (_, id) in ranked) id],
      hidden: hidden,
      folders: _foldersFromServer(folders.layerFolders),
    );
    final adopted = await _adoptDevicePlans(tripId, plans);
    _confirmed[tripId] = {for (final p in adopted) p.id: p};
    return adopted;
  }

  /// Les dossiers tels que le serveur les garde ; un dossier qu'on ne relit
  /// pas ici vient d'une autre version de l'application, on le laisse.
  static List<LayerFolder> _foldersFromServer(Object raw) => [
    if (raw is List)
      for (final f in raw) ?_folderOrNull(f),
  ];

  static LayerFolder? _folderOrNull(Object? raw) {
    try {
      return LayerFolder.fromJson(raw);
    } on FormatException {
      return null;
    }
  }

  /// Les plans encore gardés sur l'appareil montent au serveur, puis quittent
  /// l'appareil. Une fois par voyage : ensuite il n'y en a plus.
  Future<List<StoredSketch>> _adoptDevicePlans(
    TripId tripId,
    List<StoredSketch> plans,
  ) async {
    final onDevice = await _device.load(tripId);
    if (onDevice.isEmpty) return plans;

    final byId = {for (final p in plans) p.id: p};
    for (final plan in onDevice) {
      final known = byId[plan.id];
      if (known != null && !known.updatedAt.isBefore(plan.updatedAt)) continue;
      byId[plan.id] = plan;
      await _upload(tripId, plan);
    }
    for (final plan in onDevice) {
      await _device.remove(tripId, plan.id);
    }
    return byId.values.toList();
  }

  Future<void> _upload(TripId tripId, StoredSketch plan) async {
    final json = plan.toJson();
    await _client.execute(
      GSaveRouteSketchReq(
        vars: GSaveRouteSketchVars(
          tripId: tripId.value,
          sketch: GRouteSketchInput(
            id: plan.id.value,
            title: Value.present(plan.title),
            updatedAt: plan.updatedAt.toUtc().toIso8601String(),
            nodes: json['nodes']!,
            edges: json['edges']!,
          ),
        ),
      ),
    );
  }

  /// Les calques composés du voyage. Vide tant que les plans n'ont pas été
  /// lus ([load]).
  @override
  List<StoredComposition> compositionsOf(TripId tripId) =>
      _compositions[tripId] ?? const [];

  /// Ajoute la composition, ou remplace celle de même id.
  @override
  Future<void> saveComposition(TripId tripId, StoredComposition composition) {
    _compositions[tripId] = [
      composition,
      for (final c in compositionsOf(tripId))
        if (c.id != composition.id) c,
    ];
    return _send(
      tripId,
      () => _client.execute(
        GSaveRouteCompositionReq(
          vars: GSaveRouteCompositionVars(
            tripId: tripId.value,
            composition: GRouteCompositionInput(
              id: composition.id.value,
              title: Value.present(composition.title),
              updatedAt: composition.updatedAt.toUtc().toIso8601String(),
              pieces: [for (final p in composition.pieces) p.toJson()],
            ),
          ),
        ),
      ),
    );
  }

  /// Fait de [compositionId] l'itinéraire suivi, à la place de l'ancien ;
  /// null : plus d'itinéraire.
  @override
  Future<void> follow(TripId tripId, Id<StoredComposition>? compositionId) {
    _compositions[tripId] = [
      for (final c in compositionsOf(tripId))
        StoredComposition(
          id: c.id,
          title: c.title,
          pieces: c.pieces,
          updatedAt: c.updatedAt,
          followed: c.id == compositionId,
        ),
    ];
    return _send(
      tripId,
      () => _client.execute(
        GFollowRouteCompositionReq(
          vars: GFollowRouteCompositionVars(
            tripId: tripId.value,
            compositionId: Value.present(compositionId?.value),
          ),
        ),
      ),
    );
  }

  /// Oublie la composition, pas ses calques.
  @override
  Future<void> removeComposition(
    TripId tripId,
    Id<StoredComposition> compositionId,
  ) {
    _compositions[tripId] = [
      for (final c in compositionsOf(tripId))
        if (c.id != compositionId) c,
    ];
    return _send(
      tripId,
      () => _client.execute(
        GDeleteRouteCompositionReq(
          vars: GDeleteRouteCompositionVars(
            tripId: tripId.value,
            compositionId: compositionId.value,
          ),
        ),
      ),
    );
  }

  static StoredComposition _compositionFromServer(GRouteCompositionFields raw) {
    final pieces = raw.pieces;
    if (pieces is! List) {
      throw const FormatException('composition sans morceaux');
    }
    return StoredComposition(
      id: Id<StoredComposition>(raw.id),
      title: raw.title,
      updatedAt: DateTime.parse(raw.updatedAt),
      pieces: [for (final p in pieces) CompositionPiece.fromJson(p)],
      followed: raw.followed,
    );
  }

  static StoredSketch _fromServer(GRouteSketchFields raw) =>
      StoredSketch.fromJson({
        'id': raw.id,
        'title': raw.title,
        'updatedAt': raw.updatedAt,
        'nodes': raw.nodes,
        'edges': raw.edges,
      });
}
