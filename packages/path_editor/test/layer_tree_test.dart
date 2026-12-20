import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:test/test.dart';

StoredSketch _sketch(
  String id, {
  GeometrySource source = GeometrySource.drawn,
}) => StoredSketch.singleEdge(
  id: Id<StoredSketch>(id),
  points: [LatLng(0, 1)],
  sources: [StoredSpan(0, source)],
  mobilities: const [StoredSpan(0, MobilityType.bike)],
  startPoint: LatLng(0, 0),
  updatedAt: DateTime.utc(2026, 12, 20),
);

StoredComposition _assembly(String id, List<String> layers) =>
    StoredComposition(
      id: Id<StoredComposition>(id),
      pieces: [for (final l in layers) CompositionPiece(Id<StoredSketch>(l))],
      updatedAt: DateTime.utc(2026, 12, 20),
    );

List<String> _keys(List<LayerRow> rows) => [for (final r in rows) r.key];

void main() {
  final a = _sketch('a');
  final b = _sketch('b');
  final c = _sketch('c');
  final d = _sketch('d');

  group('construire', () {
    test('un dossier prend la place de son premier calque ; vide, en tête', () {
      final tree = LayerTree.build(
        [a, b, c],
        const [
          LayerFolder(id: 'f', layers: ['b', 'c']),
          LayerFolder(id: 'vide', layers: []),
        ],
        const [],
      );
      expect(_keys(tree.rows), ['/vide', '/a', '/f', '/f/b', '/f/c']);
      expect(tree.byKey('/f/b')!.depth, 1);
    });

    test('un calque assemblé ne paraît que sous son assemblage', () {
      final ab = _assembly('ab', ['a', 'b']);
      final tree = LayerTree.build([ab, a, b, c], const [], [ab]);
      expect(_keys(tree.rows), ['/ab', '/ab/a', '/ab/b', '/c']);
      expect(tree.byKey('/ab/a')!.parent, ab);
    });

    test('replié, une branche cache ce qui est sous elle', () {
      final tree = LayerTree.build(
        [a, b, c],
        const [
          LayerFolder(id: 'f', layers: ['a', 'b']),
        ],
        const [],
      );
      expect(_keys(tree.shown((_) => false)), ['/f', '/c']);
      expect(_keys(tree.shown((k) => k == '/f')), ['/f', '/f/a', '/f/b', '/c']);
    });

    test('les calques sous un dossier et un assemblage, sans doublon', () {
      final ab = _assembly('ab', ['a', 'b']);
      final tree = LayerTree.build(
        [ab, a, b, c, d],
        const [
          LayerFolder(id: 'f', layers: ['ab', 'c']),
        ],
        [ab],
      );
      final f = tree.byKey('/f')!;
      expect(
        [
          for (final p in tree.sketchesUnder([f, f])) p.id.value,
        ],
        ['a', 'b', 'c'],
      );
    });
  });

  group('glisser', () {
    test('un calque du haut lâché dans un dossier ouvert y entre', () {
      final tree = LayerTree.build(
        [a, b, c],
        const [
          LayerFolder(id: 'f', layers: ['b']),
        ],
        const [],
      );
      final shown = tree.shown((k) => k == '/f');
      expect(_keys(shown), ['/a', '/f', '/f/b', '/c']);
      // L'espace juste après le dossier ouvert.
      final site = dropSiteAt(shown, 2, (k) => k == '/f');
      final move = tree.dropBefore(tree.byKey('/a')!, site.before, site.into);
      expect(move, isA<Place>());
      move as Place;
      expect(move.ids, ['a', 'b', 'c']);
      expect(move.layer, 'a');
      expect(move.folder, 'f');
    });

    test('un calque d\'un dossier lâché en haut en sort', () {
      final tree = LayerTree.build(
        [a, b],
        const [
          LayerFolder(id: 'f', layers: ['a']),
        ],
        const [],
      );
      final shown = tree.shown((_) => true);
      final site = dropSiteAt(shown, shown.length, (_) => true);
      final move = tree.dropBefore(tree.byKey('/f/a')!, site.before, site.into);
      move as Place;
      expect(move.folder, isNull);
      expect(move.ids, ['b', 'a']);
    });

    test('déplacé au même niveau, il ne fait que réordonner', () {
      final tree = LayerTree.build([a, b, c], const [], const []);
      final move = tree.dropBefore(tree.byKey('/c')!, tree.byKey('/a'), null);
      expect((move as Reorder).ids, ['c', 'a', 'b']);
    });

    test('posé parmi ce qu\'il emmène, il ne bouge pas', () {
      final tree = LayerTree.build(
        [a, b],
        const [
          LayerFolder(id: 'f', layers: ['a', 'b']),
        ],
        const [],
      );
      final move = tree.dropBefore(tree.byKey('/f')!, tree.byKey('/f/b'), null);
      expect(move, isA<NoMove>());
    });

    test('ce qui entre où', () {
      final ab = _assembly('ab', ['a', 'b']);
      final tree = LayerTree.build(
        [ab, a, b, c],
        const [
          LayerFolder(id: 'f', layers: ['c']),
        ],
        [ab],
      );
      final folder = tree.byKey('/f')!.item;
      // Un dossier ne va pas dans un dossier, ni un calque d'assemblage.
      expect(canDropInto(tree.byKey('/f')!, folder), isFalse);
      expect(canDropInto(tree.byKey('/ab/a')!, folder), isFalse);
      expect(canDropInto(tree.byKey('/ab')!, folder), isTrue);
      // Un assemblage ne prend qu'un calque qu'il n'a pas.
      expect(canDropInto(tree.byKey('/f/c')!, ab), isTrue);
      expect(canDropInto(tree.byKey('/ab/a')!, ab), isFalse);
      expect(dropInto(tree.byKey('/f/c')!, ab), isA<JoinComposition>());
    });
  });

  test('numéro de naissance et trace GPS', () {
    expect(numberByBirth('b', ['c', 'a', 'b']), 2);
    expect(
      isGpsTrace(_sketch('g', source: GeometrySource.gpsRecorded)),
      isTrue,
    );
    expect(isGpsTrace(a), isFalse);
  });
}
