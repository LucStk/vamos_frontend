import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

void main() {
  final a = Id<StoredSketch>('a');
  final b = Id<StoredSketch>('b');
  final c = Id<StoredSketch>('c');
  final ends = <Id<StoredSketch>, List<LatLng>>{
    a: const [LatLng(0, 0), LatLng(0, 1)],
    // À rebours : sa fin touche la fin de a.
    b: const [LatLng(0, 2), LatLng(0, 1)],
    c: const [LatLng(0, 2), LatLng(0, 3)],
  };

  test('les calques se mettent bout à bout, chacun dans son sens', () {
    expect(chained([a, b, c], (l) => ends[l]), const [
      CompositionPiece(Id('a')),
      CompositionPiece(Id('b'), reversed: true),
      CompositionPiece(Id('c')),
    ]);
  });

  test('le premier se retourne pour toucher le second', () {
    expect(chained([b, a], (l) => ends[l]), const [
      CompositionPiece(Id('b')),
      CompositionPiece(Id('a'), reversed: true),
    ]);
  });

  test('deux calques qui ne se touchent pas ne se composent pas', () {
    expect(chained([a, c], (l) => ends[l]), isNull);
  });

  test('choisis dans le désordre, ils se remettent bout à bout', () {
    final found = chainedInAnyOrder([c, a, b], (l) => ends[l])!;
    final order = [for (final p in found) p.layer];
    expect(order.toSet(), {a, b, c});
    // Dans cet ordre-là, ils se suivent vraiment.
    expect(chained(order, (l) => ends[l]), found);
    expect(chainedInAnyOrder([a, c], (l) => ends[l]), isNull);
  });

  test('une branche part du milieu du précédent', () {
    // d part du milieu de a, vers le nord : on quitte a au raccord.
    final d = Id<StoredSketch>('d');
    final lines = {
      ...ends,
      d: const [LatLng(0, 0.5), LatLng(1, 0.5)],
    };
    expect(chained([a, d], (l) => lines[l]), const [
      CompositionPiece(Id('a'), exit: LatLng(0, 0.5)),
      CompositionPiece(Id('d')),
    ]);
  });

  test('le précédent finit au milieu du suivant', () {
    // e arrive du sud au milieu de a : on entre dans a au raccord.
    final e = Id<StoredSketch>('e');
    final lines = {
      ...ends,
      e: const [LatLng(-1, 0.5), LatLng(0, 0.5)],
    };
    expect(chained([e, a], (l) => lines[l]), const [
      CompositionPiece(Id('e')),
      CompositionPiece(Id('a'), entry: LatLng(0, 0.5)),
    ]);
  });

  test('un raccord garde sa place dans le JSON', () {
    const piece = CompositionPiece(
      Id('a'),
      entry: LatLng(1, 2),
      exit: LatLng(3, 4),
    );
    expect(CompositionPiece.fromJson(piece.toJson()), piece);
  });

  test('un calque à fourche ne se compose pas', () {
    expect(chained([a, b], (l) => l == b ? null : ends[l]), isNull);
  });

  test('le JSON aller-retour garde le sens', () {
    const piece = CompositionPiece(Id('b'), reversed: true);
    expect(CompositionPiece.fromJson(piece.toJson()), piece);
  });
}
