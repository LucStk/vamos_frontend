import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:tile_analysis/matching.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/match_run_stub.dart'
    if (dart.library.io) 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/match_run_io.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/match_tile_loader.dart';

/// La mobilité du recalage : elle choisit le réseau suivi (routes, voies
/// ferrées, lignes de ferry) et le zoom des tuiles. Null : mobilité non
/// déclarée, aucun réseau à suivre, rien à recaler.
MatchMobility? matchMobilityOf(MobilityType type) => switch (type) {
  MobilityType.walk => MatchMobility.foot,
  MobilityType.bike => MatchMobility.bike,
  MobilityType.car => MatchMobility.car,
  MobilityType.bus => MatchMobility.bus,
  MobilityType.train => MatchMobility.train,
  MobilityType.boat => MatchMobility.boat,
  MobilityType.unknown => null,
};

/// Il manque des tuiles : recaler sur un réseau troué poserait le trait au
/// mauvais endroit.
final class MatchTilesUnavailable implements Exception {
  const MatchTilesUnavailable();
}

/// Recale [line], dessinée au zoom [drawZoom], sur le réseau de [mobility].
/// Dès que [stop] aboutit, le travail s'arrête : plus personne n'attend la
/// réponse.
typedef StrokeMatcher =
    Future<MatchResult> Function(
      List<LatLng> line,
      double drawZoom,
      MatchMobility mobility,
      Future<void> stop,
    );

/// Le recalage sur les tuiles vectorielles de la carte.
///
/// Le calcul tourne dans un isolate ; sur le web, il s'exécute sur le fil
/// principal, l'interface peut alors marquer un temps.
final strokeMatcherProvider = Provider<StrokeMatcher>((ref) {
  final loader = ref.watch(matchTileLoaderProvider);
  return (line, drawZoom, mobility, stop) async {
    final wanted = tilesFor(line, drawZoom, mobility: mobility);
    final tiles = await loader.load(wanted, stop: stop);
    if (tiles.length < wanted.length) throw const MatchTilesUnavailable();
    final result = await runMatch(
      MatchJob(
        sketch: line,
        drawZoom: drawZoom,
        mobility: mobility,
        tiles: tiles,
      ),
      stop,
    );
    debugPrint('Recalage : ${result.stats}');
    return result;
  };
});

/// Les portions du recalage, en coordonnées monde, prêtes pour
/// `SketchIntent.snap`.
///
/// Deux portions voisines partagent leur point de jonction : il n'est gardé
/// qu'une fois. [from], le point d'où part le trait, est déjà dans le tracé.
List<SketchSection> sketchSectionsOf(
  MatchResult result,
  MapCameraReader camera, {
  required WorldOffset from,
}) {
  final out = <SketchSection>[];
  var previous = from;
  for (final section in result.sections) {
    final points = <WorldOffset>[];
    for (final p in section.points) {
      final at = camera.latLngToWorldOffset(p);
      // Environ un centimètre : le même point, à un arrondi près.
      if ((at.value - previous.value).distance < 1e-7) continue;
      points.add(at);
      previous = at;
    }
    if (points.isEmpty) continue;
    out.add(
      SketchSection(
        points: points,
        source: section.matched ? GeometrySource.matched : GeometrySource.drawn,
      ),
    );
  }
  return out;
}
