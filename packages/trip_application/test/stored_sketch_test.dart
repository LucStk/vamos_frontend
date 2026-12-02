import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

/// Un tracé passé par le disque : encodé en texte, relu, réencodé.
///
/// C'est le vrai aller-retour. Encoder en `Map` ne prouve rien si la Map
/// contient encore des `Id`, des `enum` ou des `DateTime` que `jsonEncode`
/// refuserait.
StoredSketch _throughDisk(StoredSketch sketch) => StoredSketch.fromJson(
  jsonDecode(jsonEncode(sketch.toJson())) as Map<String, Object?>,
);

final _updatedAt = DateTime.utc(2026, 12, 2, 17, 45, 12);

StoredSketch _full() => StoredSketch(
  id: Id<StoredSketch>('01JF-sketch'),
  title: 'Variante par la côte',
  points: const [
    LatLng(43.2951, 5.3758),
    LatLng(43.3012, 5.3801),
    LatLng(43.3100, 5.3900),
    LatLng(43.3201, 5.4012),
  ],
  sources: const [
    StoredSpan(0, GeometrySource.matched),
    StoredSpan(2, GeometrySource.drawn),
  ],
  mobilities: const [
    StoredSpan(0, MobilityType.bike),
    StoredSpan(3, MobilityType.train),
  ],
  start: SectionAnchor(
    sectionId: SpanId('section-7'),
    position: const LatLng(43.2951, 5.3758),
  ),
  end: const EndRouteAnchor(),
  updatedAt: _updatedAt,
);

void main() {
  group('StoredSketch', () {
    test('survit à un aller-retour par le disque', () {
      final sketch = _full();
      expect(_throughDisk(sketch).toJson(), equals(sketch.toJson()));
    });

    test('garde les portions de provenance et de modalité', () {
      final back = _throughDisk(_full());
      expect(back.sources, equals(_full().sources));
      expect(back.mobilities, equals(_full().mobilities));
      // Une portion par changement de valeur, la première à 0.
      expect(back.sources.first.startIndex, 0);
      expect(back.mobilities.first.startIndex, 0);
    });

    test("garde l'id de section ET sa position", () {
      // Si la route a changé et que la section n'existe plus, la position
      // reste juste : le tracé reste lisible.
      final start = _throughDisk(_full()).start;
      expect(start, isA<SectionAnchor>());
      final anchor = start as SectionAnchor;
      expect(anchor.sectionId.value, 'section-7');
      expect(anchor.position.latitude, closeTo(43.2951, 1e-9));
      expect(anchor.position.longitude, closeTo(5.3758, 1e-9));
    });

    test('garde les ancres d\'extrémité et l\'instant de sauvegarde', () {
      final back = _throughDisk(_full());
      expect(back.end, isA<EndRouteAnchor>());
      expect(back.updatedAt.toUtc(), equals(_updatedAt));
      expect(back.title, 'Variante par la côte');
    });

    test('un tracé ouvert par son ancre, sans titre ni arrivée', () {
      final sketch = StoredSketch(
        id: Id<StoredSketch>('01JF-origine'),
        points: const [LatLng(45.0, 1.0), LatLng(45.1, 1.1)],
        sources: const [StoredSpan(0, GeometrySource.drawn)],
        mobilities: const [StoredSpan(0, MobilityType.walk)],
        start: const StartRouteAnchor(),
        opensAtAnchor: true,
        updatedAt: _updatedAt,
      );
      final back = _throughDisk(sketch);
      expect(back.toJson(), equals(sketch.toJson()));
      expect(back.start, isA<StartRouteAnchor>());
      expect(back.end, isNull);
      expect(back.title, isNull);
      expect(back.opensAtAnchor, isTrue);
    });

    test("des portions qui violent l'invariant sont refusées", () {
      final json = _full().toJson();
      Object? hack(List<Map<String, Object?>> spans) =>
          StoredSketch.fromJson({...json, 'sources': spans});

      // La première portion ne commence pas à 0.
      expect(
        () => hack([
          {'at': 1, 'value': 'drawn'},
        ]),
        throwsA(isA<FormatException>()),
      );
      // Indices non croissants.
      expect(
        () => hack([
          {'at': 0, 'value': 'drawn'},
          {'at': 0, 'value': 'matched'},
        ]),
        throwsA(isA<FormatException>()),
      );
      // Deux portions voisines de même valeur.
      expect(
        () => hack([
          {'at': 0, 'value': 'drawn'},
          {'at': 2, 'value': 'drawn'},
        ]),
        throwsA(isA<FormatException>()),
      );
      // Une portion au-delà des points (il y en a quatre).
      expect(
        () => hack([
          {'at': 0, 'value': 'drawn'},
          {'at': 9, 'value': 'matched'},
        ]),
        throwsA(isA<FormatException>()),
      );
      // Des points sans aucune portion.
      expect(() => hack([]), throwsA(isA<FormatException>()));
    });

    test('un enregistrement illisible est refusé, pas deviné', () {
      final json = _full().toJson();
      // Une modalité que cette version ne connaît pas.
      final hacked = {
        ...json,
        'mobilities': [
          {'at': 0, 'value': 'teleportation'},
        ],
      };
      expect(
        () => StoredSketch.fromJson(hacked),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => StoredSketch.fromJson({...json}..remove('points')),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
