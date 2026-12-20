import 'dart:async';

import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/route/data/route_sketches_repository_impl.dart';
import 'package:path_editor/path_editor.dart';

final _trip = TripId('t');

/// Un serveur qu'on fait répondre quand on veut : les lectures répondent
/// tout de suite, vides ; chaque écriture attend qu'on la tranche.
final class _Server implements Client {
  final writes = <Completer<bool>>[];

  @override
  Stream<OperationResponse<TData, TVars>> request<TData, TVars>(
    OperationRequest<TData, TVars> request, [
    Stream<OperationResponse<TData, TVars>> Function(
      OperationRequest<TData, TVars>,
    )?
    forward,
  ]) {
    final read = switch (request) {
      GFetchRouteSketchesReq() => {'routeSketches': <Object>[]},
      GFetchRouteCompositionsReq() => {'routeCompositions': <Object>[]},
      GFetchLayerFoldersReq() => {'layerFolders': <Object>[]},
      _ => null,
    };
    if (read != null) {
      return Stream.value(_answer(request, {...read, '__typename': 'Query'}));
    }
    final verdict = Completer<bool>();
    writes.add(verdict);
    return Stream.fromFuture(
      verdict.future.then(
        (kept) => kept
            ? _answer(request, _kept(request))
            : OperationResponse(
                operationRequest: request,
                linkException: const ServerException(),
              ),
      ),
    );
  }

  static OperationResponse<TData, TVars> _answer<TData, TVars>(
    OperationRequest<TData, TVars> request,
    Map<String, dynamic> json,
  ) => OperationResponse(
    operationRequest: request,
    data: request.parseData(json),
    dataSource: DataSource.Link,
  );

  static Map<String, dynamic> _kept(OperationRequest<Object?, Object?> r) =>
      switch (r) {
        GSaveRouteSketchReq(:final vars) => {
          'saveRouteSketch': {
            'id': vars.sketch.id,
            'updatedAt': vars.sketch.updatedAt,
            'nodes': vars.sketch.nodes,
            'edges': vars.sketch.edges,
            'hidden': false,
            '__typename': 'RouteSketch',
          },
          '__typename': 'Mutation',
        },
        _ => {'deleteRouteSketch': true, '__typename': 'Mutation'},
      };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

StoredSketch _plan(String id, double lat) => StoredSketch.singleEdge(
  id: Id<StoredSketch>(id),
  startPoint: LatLng(lat, 0),
  points: [LatLng(lat, 1)],
  sources: const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: const [StoredSpan(0, MobilityType.walk)],
  updatedAt: DateTime.utc(2026, 1, 1, 0, 0, lat.round()),
);

void main() {
  late _Server server;
  late RouteSketchesRepositoryImpl repo;
  late List<TripId> reverted;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    reverted = [];
    repo = RouteSketchesRepositoryImpl(
      server,
      onPlansReverted: (tripId, _, _) => reverted.add(tripId),
    );
  });

  Future<List<String>> ids() async => [
    for (final p in await repo.load(_trip)) p.id.value,
  ];

  test('un plan gardé se voit sans attendre le serveur', () async {
    await repo.save(_trip, _plan('a', 1));

    expect(await ids(), ['a']);
    await pumpEventQueue();
    expect(server.writes, hasLength(1));
    expect(server.writes.single.isCompleted, isFalse);
  });

  test('un plan retiré disparaît sans attendre le serveur', () async {
    await repo.save(_trip, _plan('a', 1));
    await pumpEventQueue();
    server.writes.single.complete(true);
    await repo.remove(_trip, Id<StoredSketch>('a'));

    expect(await ids(), isEmpty);
  });

  test('refusé, un plan neuf disparaît', () async {
    await repo.save(_trip, _plan('a', 1));
    await pumpEventQueue();
    server.writes.single.complete(false);
    await pumpEventQueue();

    expect(await ids(), isEmpty);
    expect(reverted, [_trip]);
  });

  test('refusée, une réécriture rend ce que le serveur avait gardé', () async {
    await repo.save(_trip, _plan('a', 1));
    await pumpEventQueue();
    server.writes[0].complete(true);
    await pumpEventQueue();
    await repo.save(_trip, _plan('a', 2));
    await pumpEventQueue();
    server.writes[1].complete(false);
    await pumpEventQueue();

    final plans = await repo.load(_trip);
    expect(plans.single.line.first, LatLng(1, 0));
  });

  test('refusé, un retrait rend le plan', () async {
    await repo.save(_trip, _plan('a', 1));
    await pumpEventQueue();
    server.writes[0].complete(true);
    await pumpEventQueue();
    await repo.remove(_trip, Id<StoredSketch>('a'));
    await pumpEventQueue();
    server.writes[1].complete(false);
    await pumpEventQueue();

    expect(await ids(), ['a']);
  });

  test('un refus déjà dépassé par une écriture plus récente ne défait '
      'rien', () async {
    await repo.save(_trip, _plan('a', 1));
    await repo.save(_trip, _plan('a', 2));
    await pumpEventQueue();
    server.writes[0].complete(false);
    await pumpEventQueue();
    server.writes[1].complete(true);
    await pumpEventQueue();

    final plans = await repo.load(_trip);
    expect(plans.single.line.first, LatLng(2, 0));
    expect(reverted, isEmpty);
  });
}
