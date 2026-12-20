import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:test/test.dart';

const _owner = 't';

const _noArrangement = (
  order: <String>[],
  hidden: <String>{},
  folders: <LayerFolder>[],
);

/// Un serveur qu'on fait répondre quand on veut : chaque écriture attend
/// qu'on la tranche ; la lecture rend [kept].
final class _Server implements LayersRepository<String> {
  final writes = <Completer<bool>>[];
  List<StoredSketch> kept = [];
  Completer<void>? reading;

  Future<Either<Failure, T>> _write<T>(T value) async {
    final verdict = Completer<bool>();
    writes.add(verdict);
    return await verdict.future
        ? Right(value)
        : Left(UnexpectedFailure(message: 'refusé'));
  }

  @override
  Future<Either<Failure, LayersRead>> fetch(String owner) async {
    await reading?.future;
    return Right((
      sketches: kept,
      arrangement: _noArrangement,
      compositions: const <StoredComposition>[],
    ));
  }

  @override
  Future<Either<Failure, Unit>> saveSketch(String owner, StoredSketch sketch) =>
      _write(unit);

  @override
  Future<Either<Failure, Unit>> removeSketch(
    String owner,
    Id<StoredSketch> sketchId,
  ) => _write(unit);

  @override
  Future<Either<Failure, ComputedLayer>> compute(
    String owner, {
    required Id<StoredSketch> sketchId,
    required List<LatLng> points,
    required MobilityType mobility,
  }) => _write((
    sketch: _sketch(sketchId.value, points.first.latitude),
    failure: null,
  ));

  @override
  Future<Either<Failure, Unit>> arrange(
    String owner,
    LayerArrangement arrangement,
  ) => _write(unit);

  @override
  Future<Either<Failure, Unit>> saveComposition(
    String owner,
    StoredComposition composition,
  ) => _write(unit);

  @override
  Future<Either<Failure, Unit>> follow(
    String owner,
    Id<StoredComposition>? compositionId,
  ) => _write(unit);

  @override
  Future<Either<Failure, Unit>> removeComposition(
    String owner,
    Id<StoredComposition> compositionId,
  ) => _write(unit);
}

final class _Layers
    with OptimisticRunner<LayersStore>, LayersStoreEditor<String> {
  _Layers(this.layersRepo);

  @override
  final _Server layersRepo;

  @override
  String get owner => _owner;

  @override
  final mutationQueue = MutationQueue<Object>();

  @override
  LayersStore state = LayersStore.empty;

  final changed = <String>[];
  @override
  void layerChanged(
    Id<StoredSketch> layer,
    List<StoredSketch> sketches,
    Future<void> written,
  ) => changed.add(layer.value);

  List<String> get ids => [for (final p in state.sketches) p.id.value];
}

StoredSketch _sketch(String id, double lat) => StoredSketch.singleEdge(
  id: Id<StoredSketch>(id),
  startPoint: LatLng(lat, 0),
  points: [LatLng(lat, 1)],
  sources: const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: const [StoredSpan(0, MobilityType.walk)],
  updatedAt: DateTime.utc(2026, 1, 1, 0, 0, lat.round()),
);

/// Laisse passer la file et les réponses déjà tranchées.
Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Server server;
  late _Layers layers;

  setUp(() async {
    server = _Server();
    layers = _Layers(server);
    await layers.ready;
  });

  test('un tracé gardé se voit sans attendre le serveur', () async {
    layers.save(_sketch('a', 1));

    expect(layers.ids, ['a']);
    expect(layers.changed, ['a']);
    await _settle();
    expect(server.writes, hasLength(1));
    expect(server.writes.single.isCompleted, isFalse);
  });

  test('un tracé retiré disparaît sans attendre le serveur', () async {
    layers.save(_sketch('a', 1));
    await _settle();
    server.writes.single.complete(true);
    await _settle();
    layers.remove(const Id('a'));

    expect(layers.ids, isEmpty);
  });

  test('refusé, un tracé neuf disparaît', () async {
    layers.save(_sketch('a', 1));
    await _settle();
    server.writes.single.complete(false);
    await _settle();

    expect(layers.ids, isEmpty);
  });

  test('refusée, une réécriture rend ce que le serveur avait gardé', () async {
    layers.save(_sketch('a', 1));
    await _settle();
    server.writes[0].complete(true);
    await _settle();
    layers.save(_sketch('a', 2));
    await _settle();
    server.writes[1].complete(false);
    await _settle();

    expect(layers.state.sketches.single.line.first, const LatLng(1, 0));
  });

  test('refusé, un retrait rend le tracé', () async {
    layers.save(_sketch('a', 1));
    await _settle();
    server.writes[0].complete(true);
    await _settle();
    layers.remove(const Id('a'));
    await _settle();
    server.writes[1].complete(false);
    await _settle();

    expect(layers.ids, ['a']);
  });

  test('un refus déjà dépassé par une écriture plus récente ne défait '
      'rien', () async {
    layers.save(_sketch('a', 1));
    layers.save(_sketch('a', 2));
    await _settle();
    server.writes[0].complete(false);
    await _settle();
    server.writes[1].complete(true);
    await _settle();

    expect(layers.state.sketches.single.line.first, const LatLng(2, 0));
  });

  test('relire garde ce qui a été écrit ici pendant la lecture', () async {
    server.kept = [_sketch('server', 3)];
    server.reading = Completer();
    final read = layers.reread();
    layers.save(_sketch('mine', 4));
    server.reading!.complete();
    await read;

    expect(layers.ids, unorderedEquals(['server', 'mine']));
  });

  test('un calque calculé entre quand le serveur l\'a gardé', () async {
    final failure = layers.compute(
      sketchId: const Id('c'),
      points: const [LatLng(5, 0), LatLng(5, 1)],
      mobility: MobilityType.bike,
    );
    await _settle();
    expect(layers.ids, isEmpty);
    server.writes.single.complete(true);

    expect(await failure, isNull);
    expect(layers.ids, ['c']);
  });

  test('une écriture refusée du rangement est rendue', () async {
    final written = layers.arrange((
      order: const ['a'],
      hidden: const {},
      folders: const [],
    ));
    expect(layers.state.arrangement.order, ['a']);
    await _settle();
    server.writes.single.complete(false);
    await expectLater(written, throwsA(isA<Failure>()));
  });
}
