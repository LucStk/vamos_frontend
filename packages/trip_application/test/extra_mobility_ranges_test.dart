import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

const _bike = MobilityType.bike;
const _train = MobilityType.train;
const _walk = MobilityType.walk;

/// Le cas réel : la route a été prolongée après son dernier sommet, donc le
/// sommet `i` du tracé est à la position `base + i`.
List<MobilityRange> _ranges(
  List<(int, MobilityType)> runs, {
  required MobilityType written,
  required int lastIndex,
  double base = 0,
}) => extraMobilityRanges(
  runs: runs,
  written: written,
  lastIndex: lastIndex,
  positionOf: (i) => base + i,
);

void main() {
  group('extraMobilityRanges', () {
    test('un tracé d\'une seule modalité ne demande aucun appel', () {
      expect(
        _ranges([(0, _bike)], written: _bike, lastIndex: 5),
        isEmpty,
      );
    });

    test('la portion suivante va du changement au bout du tracé', () {
      expect(
        _ranges(
          [(0, _bike), (3, _train)],
          written: _bike,
          lastIndex: 5,
          base: 10,
        ),
        equals([(from: 13.0, to: 15.0, mobility: _train)]),
      );
    });

    test('chaque portion s\'arrête au début de la suivante', () {
      expect(
        _ranges(
          [(0, _bike), (2, _train), (4, _walk)],
          written: _bike,
          lastIndex: 6,
        ),
        equals([
          (from: 2.0, to: 4.0, mobility: _train),
          (from: 4.0, to: 6.0, mobility: _walk),
        ]),
      );
    });

    test('une portion déjà dans la modalité écrite ne demande rien', () {
      // Vélo, train, vélo : seul le train a besoin d'un appel, le reste est
      // déjà posé par l'écriture elle-même.
      expect(
        _ranges(
          [(0, _bike), (2, _train), (4, _bike)],
          written: _bike,
          lastIndex: 6,
        ),
        equals([(from: 2.0, to: 4.0, mobility: _train)]),
      );
    });

    test('la première portion est reposée si le tracé a été écrit autrement', () {
      expect(
        _ranges([(0, _bike), (3, _train)], written: _train, lastIndex: 5),
        equals([(from: 0.0, to: 3.0, mobility: _bike)]),
      );
    });

    test('une portion qui commence au dernier sommet ne couvre rien', () {
      expect(
        _ranges([(0, _bike), (5, _train)], written: _bike, lastIndex: 5),
        isEmpty,
      );
    });

    test('les portions ne se chevauchent pas et tiennent dans le tracé', () {
      final ranges = _ranges(
        [(0, _walk), (1, _bike), (3, _train), (4, _walk)],
        written: _bike,
        lastIndex: 7,
      );
      // Vélo écarté : il reste marche, train, marche.
      expect(ranges.length, 3);
      expect(ranges.first.from, 0.0);
      expect(ranges.first.to, 1.0);
      expect(ranges.last.to, 7.0);
      for (var i = 0; i < ranges.length; i++) {
        expect(ranges[i].from, lessThan(ranges[i].to));
        if (i > 0) {
          expect(ranges[i - 1].to, lessThanOrEqualTo(ranges[i].from));
        }
      }
    });
  });
}
