import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:sketch_matching/sketch_matching.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/match_tile_loader.dart';

/// Prototype : recale le tracé en cours côté client, et l'affiche par-dessus
/// le trait (voir `localMatchItems`). Le passer à false le coupe entièrement
/// (aucune tuile chargée, rien d'affiché).
const kLocalSketchMatchPreview = true;

/// Délai après le dernier point dessiné avant de recaler : on ne relance pas
/// le calcul à chaque point pendant que le doigt bouge.
const _debounce = Duration(milliseconds: 350);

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

/// La portion en cours du tracé, recalée localement sur les tuiles
/// vectorielles. Null : rien à recaler (pas de tracé, prototype coupé).
///
/// La portion seulement, et sur le réseau de SA mobilité : recaler tout le
/// tracé le collerait aux rails parce que le dernier trait est en train, et
/// aplatirait les portions d'avant.
///
/// Le calcul tourne dans un isolate (`compute`) ; sur le web, `compute`
/// s'exécute sur le fil principal, l'interface peut alors marquer un temps.
final localSketchMatchProvider = FutureProvider.autoDispose
    .family<MatchResult?, MapCameraReader>((ref, camera) async {
      if (!kLocalSketchMatchPreview) return null;
      final draft = ref.watch(currentPlanProvider).draft;
      if (draft == null || !draft.hasSegment) return null;
      // Le recalage vient d'être fondu dans le tracé : le proposer de nouveau
      // le montrerait par-dessus lui-même.
      if (draft.lastRunSnapped) return null;
      final run = draft.lastRun;
      final mobility = matchMobilityOf(run.mobility);
      if (mobility == null) return null;

      // Un nouveau point avant la fin du délai : ce calcul est abandonné.
      var cancelled = false;
      ref.onDispose(() => cancelled = true);
      await Future<void>.delayed(_debounce);
      if (cancelled) return null;

      final line = <LatLng>[
        // Le point d'où la portion repart, s'il n'est pas déjà le premier des
        // siens : le mettre deux fois donnerait un point en double au matcher.
        if (run.from case final from?) camera.worldOffsetToLatLng(from),
        for (final p in run.points) camera.worldOffsetToLatLng(p),
      ];
      if (line.length < 2) return null;
      // Le zoom du moment : celui auquel on dessine.
      final drawZoom = camera.pose.zoom;

      final wanted = tilesFor(line, drawZoom, mobility: mobility);
      debugPrint(
        'Recalage local : ${wanted.length} tuiles à charger '
        '(zoom du dessin ${drawZoom.toStringAsFixed(1)})',
      );
      final clock = Stopwatch()..start();
      final tiles = await ref.read(matchTileLoaderProvider).load(wanted);
      final loadMs = clock.elapsedMilliseconds;
      if (cancelled) {
        debugPrint(
          'Recalage local : abandonné (tracé modifié pendant le chargement '
          'de ${tiles.length} tuiles, $loadMs ms)',
        );
        return null;
      }

      final MatchResult result;
      try {
        result = await compute(
          runMatchJob,
          MatchJob(
            sketch: line,
            drawZoom: drawZoom,
            mobility: mobility,
            tiles: tiles,
          ),
        );
      } catch (e, stack) {
        // Sans ce log, l'erreur resterait dans le provider, invisible.
        debugPrint('Recalage local : échec ($e)\n$stack');
        rethrow;
      }
      debugPrint(
        'Recalage local : ${result.stats} ; tuiles chargées en $loadMs ms, '
        'total ${clock.elapsedMilliseconds} ms',
      );
      return cancelled ? null : result;
    });

/// Les portions du recalage, en coordonnées monde, prêtes pour [SnapAction].
///
/// Deux portions voisines partagent leur point de jonction : il n'est gardé
/// qu'une fois, comme le fait [MatchResult.path].
List<SketchSection> sketchSectionsOf(
  MatchResult result,
  MapCameraReader camera,
) {
  final out = <SketchSection>[];
  LatLng? previous;
  for (final section in result.sections) {
    final points = <WorldOffset>[];
    for (final p in section.points) {
      if (previous != null &&
          previous.latitude == p.latitude &&
          previous.longitude == p.longitude) {
        continue;
      }
      points.add(camera.latLngToWorldOffset(p));
      previous = p;
    }
    if (points.isEmpty) continue;
    out.add(
      SketchSection(
        points: points,
        source: section.matched
            ? GeometrySource.matched
            : GeometrySource.drawn,
      ),
    );
  }
  return out;
}

/// Les segments droits laissés par la gomme, recalés un à un sur les voies
/// de leur mobilité. Pour chacun, les points à poser entre ses deux bouts ;
/// un segment que rien ne recale est laissé de côté.
Future<List<(RubSeam, List<LatLng>)>> matchSeams(
  MatchTileLoader loader,
  List<RubSeam> seams, {
  required double drawZoom,
}) async {
  final out = <(RubSeam, List<LatLng>)>[];
  for (final seam in seams) {
    final line = [seam.from, seam.to];
    final mobility = matchMobilityOf(seam.mobility);
    if (mobility == null) continue;
    final tiles = await loader.load(
      tilesFor(line, drawZoom, mobility: mobility),
    );
    final result = await compute(
      runMatchJob,
      MatchJob(
        sketch: line,
        drawZoom: drawZoom,
        mobility: mobility,
        tiles: tiles,
      ),
    );
    if (result.stats.matchedLength <= 0) continue;
    final points = [
      for (final p in result.path)
        if (p != seam.from && p != seam.to) p,
    ];
    if (points.isNotEmpty) out.add((seam, points));
  }
  return out;
}
