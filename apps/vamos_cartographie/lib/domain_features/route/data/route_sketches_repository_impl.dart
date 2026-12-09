import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/route/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';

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
final class RouteSketchesRepositoryImpl implements StoredSketchesRepository {
  RouteSketchesRepositoryImpl(this._client, {StoredSketchesStore? device})
    : _device = device ?? const StoredSketchesStore();

  final Client _client;

  /// Là où les plans étaient gardés avant : relu une fois par voyage, pour
  /// que rien de ce qui y était ne se perde.
  final StoredSketchesStore _device;

  final _loaded = <TripId, Future<List<StoredSketch>>>{};

  /// La dernière écriture partie pour chaque voyage : la suivante l'attend.
  final _pending = <TripId, Future<void>>{};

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
    _loaded[tripId] = Future.value([
      plan,
      for (final p in plans)
        if (p.id != plan.id) p,
    ]);
    await _send(tripId, () => _upload(tripId, plan));
  }

  @override
  Future<void> remove(TripId tripId, Id<StoredSketch> planId) async {
    final plans = await load(tripId);
    _loaded[tripId] = Future.value([
      for (final p in plans)
        if (p.id != planId) p,
    ]);
    await _send(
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
  }

  @override
  void forget(TripId tripId) => _loaded.remove(tripId);

  /// Les écritures d'un voyage partent l'une après l'autre. Un échec est rendu
  /// à celui qui écrivait, mais ne bloque pas les suivantes.
  Future<void> _send(TripId tripId, Future<Object?> Function() write) {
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
    final plans = <StoredSketch>[];
    for (final raw in data.routeSketches) {
      try {
        plans.add(_fromServer(raw));
      } on FormatException {
        // Le serveur vérifie ce qu'il garde : un plan qu'on ne relit pas ici
        // vient d'une autre version de l'application. On ne le devine pas.
        continue;
      }
    }
    return _adoptDevicePlans(tripId, plans);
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

  static StoredSketch _fromServer(GRouteSketchFields raw) =>
      StoredSketch.fromJson({
        'id': raw.id,
        'title': raw.title,
        'updatedAt': raw.updatedAt,
        'nodes': raw.nodes,
        'edges': raw.edges,
      });
}
