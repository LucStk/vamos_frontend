import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/application/route_editor.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';

/// Un appel à poser : les deux bornes, en positions de route, et la modalité.
typedef MobilityRange = ({double from, double to, MobilityType mobility});

/// Les portions à reposer après qu'un tracé a été écrit tel quel.
///
/// `editRoute` ne prend qu'une modalité, [written], qui couvre donc tout ce
/// qu'elle écrit. Les autres portions demandent un appel chacune — c'est
/// possible parce que, sans routeur, la route gagne exactement les points
/// envoyés : la portion qui commençait au sommet `i` du tracé commence
/// maintenant à [positionOf]`(i)`.
///
/// [runs] sont les portions du tracé, triées, la première à 0. [lastIndex] est
/// son dernier sommet : au-delà, une portion ne couvre plus d'arête.
///
/// Une portion déjà dans [written] ne demande rien : l'écriture l'y a mise.
/// Les bornes se suivent sans se chevaucher, donc l'ordre des appels est
/// indifférent.
List<MobilityRange> extraMobilityRanges({
  required List<(int, MobilityType)> runs,
  required MobilityType written,
  required int lastIndex,
  required double Function(int index) positionOf,
}) {
  final ranges = <MobilityRange>[];
  for (var i = 0; i < runs.length; i++) {
    final (at, mobility) = runs[i];
    if (at >= lastIndex) break;
    if (mobility == written) continue;

    // Une portion court jusqu'au début de la suivante, sans dépasser le tracé.
    final next = i + 1 < runs.length ? runs[i + 1].$1 : lastIndex;
    ranges.add((
      from: positionOf(at),
      to: positionOf(next < lastIndex ? next : lastIndex),
      mobility: mobility,
    ));
  }
  return ranges;
}

/// Pose [extraMobilityRanges] sur la route, dans l'ordre.
///
/// Rend la première erreur et s'arrête là : la géométrie, elle, est déjà
/// écrite — on ne la défait pas parce qu'une couleur manque. Null si tout est
/// passé.
Future<Failure?> applyExtraMobilities(
  RouteEditor editor, {
  required List<(int, MobilityType)> runs,
  required MobilityType written,
  required int lastIndex,
  required double Function(int index) positionOf,
}) async {
  final ranges = extraMobilityRanges(
    runs: runs,
    written: written,
    lastIndex: lastIndex,
    positionOf: positionOf,
  );
  for (final range in ranges) {
    final result = await editor.setPortionMobility(
      from: range.from,
      to: range.to,
      mobilityType: range.mobility,
    );
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) return failure;
  }
  return null;
}
