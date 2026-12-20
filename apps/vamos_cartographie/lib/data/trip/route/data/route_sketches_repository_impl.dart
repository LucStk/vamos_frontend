import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/data/trip/route/data/graphql/graphql.dart';
import 'package:vamos_cartographie/data/trip/route/data/mappers/mobility_type_mapper.dart';
import 'package:vamos_cartographie/data/trip/route/data/mappers/route_mappers.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:path_editor/path_editor.dart';

/// Les calques d'un voyage, gardés **au serveur** (`RouteSketch`, ses
/// compositions et ses dossiers) : ils suivent l'utilisateur d'un appareil à
/// l'autre.
///
/// Comme `RouteRepositoryImpl` : sans état. La mémoire, l'ordre des écritures
/// et le retour à ce que le serveur garde sont dans `LayersStoreEditor`
/// (path_editor), monté par `LayersStoreNotifier`.
///
/// Le serveur reçoit le plan tel que [StoredSketch.toJson] l'écrit, et le
/// vérifie avec les mêmes règles que lui.
final class RouteSketchesRepositoryImpl implements LayersRepository<TripId> {
  RouteSketchesRepositoryImpl(this._client, {StoredSketchesStore? device})
    : _device = device ?? const StoredSketchesStore();

  final Client _client;

  /// Là où les plans étaient gardés avant : relu à chaque lecture, pour que
  /// rien de ce qui y était ne se perde. Vide après la première.
  final StoredSketchesStore _device;

  @override
  Future<Either<Failure, LayersRead>> fetch(TripId tripId) => guard(() async {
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
    return (
      plans: await _adoptDevicePlans(tripId, plans),
      arrangement: (
        order: [for (final (_, id) in ranked) id],
        hidden: hidden,
        folders: _foldersFromServer(folders.layerFolders),
      ),
      compositions: composed,
    );
  });

  @override
  Future<Either<Failure, Unit>> saveSketch(TripId tripId, StoredSketch plan) =>
      guard(() async {
        await _upload(tripId, plan);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> removeSketch(
    TripId tripId,
    Id<StoredSketch> planId,
  ) => _done(
    _client.execute(
      GDeleteRouteSketchReq(
        vars: GDeleteRouteSketchVars(
          tripId: tripId.value,
          sketchId: planId.value,
        ),
      ),
    ),
  );

  @override
  Future<Either<Failure, ComputedLayer>> compute(
    TripId tripId, {
    required Id<StoredSketch> planId,
    required List<LatLng> points,
    required MobilityType mobility,
  }) => guard(() async {
    final data = await _client.execute(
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
    );
    return (
      plan: _fromServer(data.routeLayer.sketch),
      failure: data.routeLayer.refinementError?.toRoutingFailure(),
    );
  });

  /// Range les calques ([LayerArrangement.order], du dessus au dessous),
  /// masque ceux de [LayerArrangement.hidden], et garde les dossiers.
  @override
  Future<Either<Failure, Unit>> arrange(
    TripId tripId,
    LayerArrangement arrangement,
  ) => _done(
    _client.execute(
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

  @override
  Future<Either<Failure, Unit>> saveComposition(
    TripId tripId,
    StoredComposition composition,
  ) => _done(
    _client.execute(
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

  @override
  Future<Either<Failure, Unit>> follow(
    TripId tripId,
    Id<StoredComposition>? compositionId,
  ) => _done(
    _client.execute(
      GFollowRouteCompositionReq(
        vars: GFollowRouteCompositionVars(
          tripId: tripId.value,
          compositionId: Value.present(compositionId?.value),
        ),
      ),
    ),
  );

  @override
  Future<Either<Failure, Unit>> removeComposition(
    TripId tripId,
    Id<StoredComposition> compositionId,
  ) => _done(
    _client.execute(
      GDeleteRouteCompositionReq(
        vars: GDeleteRouteCompositionVars(
          tripId: tripId.value,
          compositionId: compositionId.value,
        ),
      ),
    ),
  );

  /// Une écriture dont la réponse ne dit rien de plus que « gardé ».
  static Future<Either<Failure, Unit>> _done(Future<Object?> request) =>
      guard(() async {
        await request;
        return unit;
      });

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
