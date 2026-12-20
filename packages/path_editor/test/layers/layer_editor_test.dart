import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:path_editor/path_editor.dart';

/// Le propriétaire des calques : pour l'app, un voyage.
const _owner = 't';

/// Le serveur des calques : il garde tout, une fois [server] passé.
final class _Remote implements LayersRepository<String> {
  /// Ce que le serveur met à répondre : la mémoire change avant.
  Future<void> server = Future.value();

  Future<Either<Failure, Unit>> _kept() async {
    await server;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, LayersRead>> fetch(String owner) async => const Right((
    sketches: <StoredSketch>[],
    arrangement: (
      order: <String>[],
      hidden: <String>{},
      folders: <LayerFolder>[],
    ),
    compositions: <StoredComposition>[],
  ));

  @override
  Future<Either<Failure, Unit>> saveSketch(String owner, StoredSketch sketch) =>
      _kept();

  @override
  Future<Either<Failure, Unit>> removeSketch(
    String owner,
    Id<StoredSketch> sketchId,
  ) => _kept();

  @override
  Future<Either<Failure, ComputedLayer>> compute(
    String owner, {
    required Id<StoredSketch> sketchId,
    required List<LatLng> points,
    required MobilityType mobility,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> arrange(
    String owner,
    LayerArrangement arrangement,
  ) => _kept();

  @override
  Future<Either<Failure, Unit>> saveComposition(
    String owner,
    StoredComposition composition,
  ) => _kept();

  @override
  Future<Either<Failure, Unit>> follow(
    String owner,
    Id<StoredComposition>? compositionId,
  ) => _kept();

  @override
  Future<Either<Failure, Unit>> removeComposition(
    String owner,
    Id<StoredComposition> compositionId,
  ) => _kept();
}

/// Les calques gardés, en mémoire.
final class _Repo
    with OptimisticRunner<LayersStore>, LayersStoreEditor<String> {
  final remote = _Remote();

  @override
  String get owner => _owner;

  @override
  LayersRepository<String> get layersRepo => remote;

  @override
  final mutationQueue = MutationQueue<Object>();

  LayersStore _state = LayersStore.empty;

  /// Combien de fois l'état a changé : ce que la barre relit.
  int changes = 0;

  @override
  LayersStore get state => _state;

  @override
  set state(LayersStore next) {
    _state = next;
    changes++;
  }

  LayerArrangement get arrangement => state.arrangement;
  set arrangement(LayerArrangement next) => state = state.arranged(next);

  List<StoredComposition> get compositions => state.compositions;

  Id<StoredComposition>? get followed =>
      compositions.where((c) => c.followed).firstOrNull?.id;

  set server(Future<void> next) => remote.server = next;
}

final class _Editor with LayerEditor<String> {
  _Editor(this.layerStore, this.keptSketches);

  @override
  String get owner => _owner;

  @override
  final _Repo layerStore;

  @override
  final List<StoredSketch> keptSketches;

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      fail('$what : $error');

  final steps = <LayerChange>[];
  @override
  void recordLayers(LayerChange change) => steps.add(change);
}

/// Un historique qui ne connaît que les calques, et les rejoue par [_Both].
final class _History with HistoryRunner<LayerChange> {
  @override
  EditHistory<LayerChange> state = const EditHistory.empty();

  late final _Both layers;

  @override
  Future<void> replay(LayerChange step, {required bool back}) =>
      layers.restoreLayers(back ? step.before : step.after);

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      fail('$what : $error');
}

/// L'éditeur de calques branché sur l'historique, comme l'application le
/// monte.
final class _Both with LayerEditor<String> {
  _Both(this.layerStore, this.keptSketches) {
    history.layers = this;
  }

  final history = _History();

  void undo() => history.undo();
  void redo() => history.redo();
  Future<void> get writes => history.settled;

  @override
  String get owner => _owner;

  @override
  final _Repo layerStore;

  @override
  final List<StoredSketch> keptSketches;

  @override
  void recordLayers(LayerChange change) => history.recordAfter(change);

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
    repo.arrangement = (
      order: const [],
      hidden: const {'a'},
      folders: const [],
    );
    final before = repo.changes;
    editor.reorder(['c', 'b', 'a']);
    await Future<void>.delayed(Duration.zero);

    expect(repo.arrangement.order, ['c', 'b', 'a']);
    expect(repo.arrangement.hidden, {'a'});
    expect(repo.changes, before + 1);
  });

  test('masquer puis montrer un calque ne touche pas aux autres', () {
    repo.arrangement = (
      order: const ['b'],
      hidden: const {'c'},
      folders: const [],
    );
    editor.toggleHidden('a');
    expect(repo.arrangement.hidden, {'c', 'a'});
    editor.toggleHidden('a');
    expect(repo.arrangement.hidden, {'c'});
    expect(repo.arrangement.order, ['b']);
  });

  test(
    'les calques non rangés passent devant, du plus récent au plus ancien',
    () {
      repo.arrangement = (
        order: const ['a'],
        hidden: const {},
        folders: const [],
      );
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
        expect(repo.changes, 0);
      },
    );

    test('un calque qui touche un assemblage s\'y ajoute', () {
      final more = _Editor(repo, [
        _layer('a', 0, 1),
        _layer('b', 1, 2),
        _layer('c', 5, 6),
        _layer('d', 2, 3),
      ]);
      more.compose([Id('a'), Id('b')]);
      final id = repo.compositions.single.id;
      expect(more.addToComposition(id, Id('d')), isNull);
      expect(
        [for (final p in repo.compositions.single.pieces) p.layer.value],
        ['a', 'b', 'd'],
      );
      expect(more.addToComposition(id, Id('c')), CompositionRefusal.notChained);
    });

    test('suivre, puis oublier une composition', () {
      editor.compose([Id('a'), Id('b')]);
      final id = repo.compositions.single.id;

      editor.follow(id);
      expect(repo.followed, id);

      editor.dropComposition(id);
      expect(repo.compositions, isEmpty);
    });
  });

  group('historique', () {
    test('ranger, composer, suivre et oublier sont des pas ; masquer non', () {
      editor.reorder(['c', 'b', 'a']);
      editor.toggleHidden('a');
      editor.compose([Id('a'), Id('b')]);
      final id = repo.compositions.single.id;
      editor.follow(id);
      editor.dropComposition(id);

      expect(editor.steps, hasLength(4));
      expect(editor.steps.first.before.order, isEmpty);
      expect(editor.steps.first.after.order, ['c', 'b', 'a']);
    });

    test('un geste qui ne change rien ne fait pas de pas', () {
      repo.arrangement = (
        order: const ['c', 'b', 'a'],
        hidden: const {},
        folders: const [],
      );
      editor.reorder(['c', 'b', 'a']);
      editor.follow(null);
      expect(editor.steps, isEmpty);
    });
  });

  group('annuler et rétablir', () {
    late _Both both;

    setUp(() {
      both = _Both(repo, [_layer('a', 0, 1), _layer('b', 1, 2)]);
    });

    test('un rangement se défait et se refait, le masquage reste', () async {
      both.reorder(['a', 'b']);
      await both.writes;
      both.toggleHidden('b');

      both.undo();
      await both.writes;
      expect(repo.arrangement.order, isEmpty);
      expect(repo.arrangement.hidden, {'b'});

      both.redo();
      await both.writes;
      expect(repo.arrangement.order, ['a', 'b']);
      expect(repo.arrangement.hidden, {'b'});
    });

    test('Annuler n\'attend pas le serveur', () async {
      both.reorder(['a', 'b']);
      await both.writes;
      repo.server = Completer<void>().future;

      both.undo();
      await both.writes;
      expect(repo.arrangement.order, isEmpty);
      expect(both.history.state.canRedo, isTrue);
    });

    test('une composition suivie puis oubliée revient, suivie', () async {
      both.compose([Id('a'), Id('b')]);
      final id = repo.compositions.single.id;
      both.follow(id);
      both.dropComposition(id);
      await both.writes;
      expect(repo.compositions, isEmpty);

      both.undo();
      await both.writes;
      expect(repo.compositions.single.id, id);
      expect(repo.followed, id);

      both.undo();
      await both.writes;
      expect(repo.compositions.single.id, id);
      expect(repo.followed, isNull);

      both.undo();
      await both.writes;
      expect(repo.compositions, isEmpty);
      expect(repo.arrangement.order, isEmpty);

      both.redo();
      both.redo();
      await both.writes;
      expect(repo.followed, id);
      expect(repo.arrangement.order.first, id.value);
    });
  });

  group('dossiers', () {
    test(
      'un dossier regroupe des calques, qui quittent leur ancien dossier',
      () {
        final first = editor.createFolder(['a', 'b']);
        final second = editor.createFolder(['b', 'c']);

        expect(editor.folderOf('a')?.id, first);
        expect(editor.folderOf('b')?.id, second);
        expect(repo.arrangement.folders.first.layers, ['a']);
        expect(editor.steps, hasLength(2));
      },
    );

    test('ranger un calque dans un dossier, puis l\'en sortir', () {
      final id = editor.createFolder(['a']);
      editor.fileInto('c', id);
      expect(editor.folderOf('c')?.layers, ['a', 'c']);

      editor.fileInto('a', null);
      expect(editor.folderOf('a'), isNull);
      expect(editor.folderOf('c')?.layers, ['c']);
    });

    test('masquer un dossier masque tous ses calques, puis les montre', () {
      repo.arrangement = (
        order: const [],
        hidden: const {'a'},
        folders: const [],
      );
      final id = editor.createFolder(['a', 'b']);
      final steps = editor.steps.length;

      editor.toggleFolderHidden(id);
      expect(repo.arrangement.hidden, {'a', 'b'});
      editor.toggleFolderHidden(id);
      expect(repo.arrangement.hidden, isEmpty);
      expect(editor.steps, hasLength(steps));
    });

    test('glisser un calque dans un dossier est un seul pas', () {
      final id = editor.createFolder(['a']);
      final steps = editor.steps.length;
      editor.place(['b', 'a', 'c'], 'b', id);
      expect(editor.folderOf('b')?.id, id);
      expect(repo.arrangement.order, ['b', 'a', 'c']);
      expect(editor.steps, hasLength(steps + 1));

      editor.place(['a', 'b', 'c'], 'b', null);
      expect(editor.folderOf('b'), isNull);
    });

    test('nommer, puis défaire un dossier : ses calques restent', () {
      final id = editor.createFolder(['a', 'b']);
      editor.renameFolder(id, '  Jour 1 ');
      expect(repo.arrangement.folders.single.title, 'Jour 1');
      editor.renameFolder(id, '');
      expect(repo.arrangement.folders.single.title, isNull);

      editor.dropFolder(id);
      expect(repo.arrangement.folders, isEmpty);
      expect(editor.orderedIds, ['c', 'b', 'a']);
    });
  });

  test('un dossier défait revient avec Annuler', () async {
    final both = _Both(repo, [_layer('a', 0, 1), _layer('b', 1, 2)]);
    final id = both.createFolder(['a', 'b']);
    both.dropFolder(id);
    await both.writes;
    expect(repo.arrangement.folders, isEmpty);

    both.undo();
    await both.writes;
    expect(repo.arrangement.folders.single.layers, ['a', 'b']);

    both.undo();
    await both.writes;
    expect(repo.arrangement.folders, isEmpty);
  });

  test('défaire un dossier vide est un pas, qui revient', () async {
    final both = _Both(repo, [_layer('a', 0, 1)]);
    both.createFolder(const []);
    await both.writes;
    final tree = LayerTree.build(
      both.keptSketches,
      repo.arrangement.folders,
      const [],
    );

    final gone = both.dropBranches(tree, [tree.rows.first]);
    await both.writes;
    expect(gone.sketches, isEmpty);
    expect(gone.change, isNull);
    expect(repo.arrangement.folders, isEmpty);

    both.undo();
    await both.writes;
    expect(repo.arrangement.folders, hasLength(1));
  });

  test('un dossier qui garde un assemblage se défait, et rend de quoi faire un '
      'seul pas avec ses calques', () {
    expect(editor.compose([Id('a'), Id('b')]), isNull);
    final ab = repo.compositions.single;
    editor.fileAllInto([ab.id.value], editor.createFolder(const []));
    final before = editor.steps.length;

    final tree = LayerTree.build(
      [ab, ...editor.keptSketches],
      repo.arrangement.folders,
      repo.compositions,
    );
    final gone = editor.dropBranches(tree, [tree.rows.first]);
    expect(gone.sketches, [Id<StoredSketch>('a'), Id<StoredSketch>('b')]);
    expect(repo.compositions, isEmpty);
    expect(repo.arrangement.folders, isEmpty);
    // Rien n'est rangé ici : le pas part avec la suppression des calques.
    expect(editor.steps, hasLength(before));
    expect(gone.change!.before.compositions.single.id, ab.id);
    expect(gone.change!.after.compositions, isEmpty);
  });

  test('un glisser décidé par l\'arbre se fait par l\'éditeur', () {
    expect(editor.apply(const Reorder(['b', 'a', 'c'])), isNull);
    expect(repo.arrangement.order, ['b', 'a', 'c']);
    expect(editor.apply(const NoMove()), isNull);
    expect(editor.steps, hasLength(1));
  });
}
