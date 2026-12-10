import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

final _trip = TripId('t');

/// Le rangement et les compositions, en mémoire.
final class _Repo implements LayersRepository {
  LayerArrangement arrangement = (order: const [], hidden: const {});
  final compositions = <StoredComposition>[];
  Id<StoredComposition>? followed;

  @override
  LayerArrangement arrangementOf(TripId tripId) => arrangement;

  @override
  Future<void> arrange(TripId tripId, LayerArrangement arrangement) async =>
      this.arrangement = arrangement;

  @override
  List<StoredComposition> compositionsOf(TripId tripId) => compositions;

  @override
  Future<void> saveComposition(
    TripId tripId,
    StoredComposition composition,
  ) async => compositions
    ..removeWhere((c) => c.id == composition.id)
    ..add(composition);

  @override
  Future<void> follow(TripId tripId, Id<StoredComposition>? id) async =>
      followed = id;

  @override
  Future<void> removeComposition(
    TripId tripId,
    Id<StoredComposition> id,
  ) async => compositions.removeWhere((c) => c.id == id);
}

final class _Editor with LayerEditor {
  _Editor(this.layersRepo, this.keptPlans);

  @override
  TripId get tripId => _trip;

  @override
  final _Repo layersRepo;

  @override
  final List<StoredSketch> keptPlans;

  int changes = 0;
  @override
  void layersChanged() => changes++;

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      fail('$what : $error');
}

/// Un calque à vélo de [from] à [to], le long de l'équateur.
StoredSketch _layer(String id, double from, double to) =>
    StoredSketch.singleEdge(
      id: Id<StoredSketch>(id),
      points: [LatLng(0, to)],
      sources: const [StoredSpan(0, GeometrySource.drawn)],
      mobilities: const [StoredSpan(0, MobilityType.bike)],
      startPoint: LatLng(0, from),
      updatedAt: DateTime.utc(2026, 12, 10),
    );

void main() {
  late _Repo repo;
  late _Editor editor;

  setUp(() {
    repo = _Repo();
    editor = _Editor(repo, [
      _layer('a', 0, 1),
      _layer('b', 1, 2),
      // Loin des deux autres.
      _layer('c', 5, 6),
    ]);
  });

  test('ranger garde le masquage, et le dit', () async {
    repo.arrangement = (order: const [], hidden: const {'a'});
    editor.reorder(['c', 'b', 'a']);
    await Future<void>.delayed(Duration.zero);

    expect(repo.arrangement.order, ['c', 'b', 'a']);
    expect(repo.arrangement.hidden, {'a'});
    expect(editor.changes, 1);
  });

  test('masquer puis montrer un calque ne touche pas aux autres', () {
    repo.arrangement = (order: const ['b'], hidden: const {'c'});
    editor.toggleHidden('a');
    expect(repo.arrangement.hidden, {'c', 'a'});
    editor.toggleHidden('a');
    expect(repo.arrangement.hidden, {'c'});
    expect(repo.arrangement.order, ['b']);
  });

  test(
    'les calques non rangés passent devant, du plus récent au plus ancien',
    () {
      repo.arrangement = (order: const ['a'], hidden: const {});
      expect(editor.orderedIds, ['c', 'b', 'a']);
    },
  );

  group('composer', () {
    test('des calques qui se suivent font une composition, rangée en haut', () {
      expect(editor.compose([Id('b'), Id('a')]), isNull);

      final composition = repo.compositions.single;
      // b va de 1 à 2 et a de 0 à 1 : pour qu'ils se suivent dans cet
      // ordre, b est retourné (2 → 1), puis a aussi (1 → 0).
      expect(composition.pieces, const [
        CompositionPiece(Id<StoredSketch>('b'), reversed: true),
        CompositionPiece(Id<StoredSketch>('a'), reversed: true),
      ]);
      expect(repo.arrangement.order.first, composition.id.value);
      expect(repo.arrangement.order.skip(1), ['c', 'b', 'a']);
    });

    test(
      'refuse moins de deux calques, ou des calques qui ne se touchent pas',
      () {
        expect(editor.compose([Id('a')]), CompositionRefusal.tooFew);
        expect(
          editor.compose([Id('a'), Id('c')]),
          CompositionRefusal.notChained,
        );
        expect(repo.compositions, isEmpty);
        expect(editor.changes, 0);
      },
    );

    test('suivre, puis oublier une composition', () {
      editor.compose([Id('a'), Id('b')]);
      final id = repo.compositions.single.id;

      editor.follow(id);
      expect(repo.followed, id);

      editor.dropComposition(id);
      expect(repo.compositions, isEmpty);
    });
  });
}
