import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:sketch_matching/sketch_matching.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/match_tile_loader.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';

/// Prototype : recale le tracé en cours côté client, et l'affiche par-dessus
/// le trait (voir `localMatchItems`). Le passer à false le coupe entièrement
/// (aucune tuile chargée, rien d'affiché).
const kLocalSketchMatchPreview = true;

/// Délai après le dernier point dessiné avant de recaler : on ne relance pas
/// le calcul à chaque point pendant que le doigt bouge.
const _debounce = Duration(milliseconds: 350);

/// La mobilité du recalage : elle choisit le réseau suivi (routes, voies
/// ferrées, lignes de ferry) et le zoom des tuiles.
MatchMobility matchMobilityOf(MobilityType type) => switch (type) {
  MobilityType.walk => MatchMobility.foot,
  MobilityType.bike => MatchMobility.bike,
  MobilityType.car => MatchMobility.car,
  MobilityType.bus => MatchMobility.bus,
  MobilityType.train => MatchMobility.train,
  MobilityType.boat => MatchMobility.boat,
};

/// Le tracé en cours, recalé localement sur les tuiles vectorielles. Null :
/// rien à recaler (pas de tracé, prototype coupé).
///
/// Le calcul tourne dans un isolate (`compute`) ; sur le web, `compute`
/// s'exécute sur le fil principal, l'interface peut alors marquer un temps.
final localSketchMatchProvider = FutureProvider.autoDispose
    .family<MatchResult?, MapCameraReader>((ref, camera) async {
      if (!kLocalSketchMatchPreview) return null;
      final draft = ref.watch(modeSlotProvider(sketchDraftSlot));
      final mobility = matchMobilityOf(ref.watch(sketchMobilityTypeProvider));
      if (draft == null || !draft.hasSegment) return null;

      // Un nouveau point avant la fin du délai : ce calcul est abandonné.
      var cancelled = false;
      ref.onDispose(() => cancelled = true);
      await Future<void>.delayed(_debounce);
      if (cancelled) return null;

      final sketch = <LatLng>[
        // Un tracé ouvert par son ancre la porte déjà dans ses points : la
        // mettre deux fois donnerait un point en double au matcher.
        if (!draft.opensAtAnchor)
          camera.worldOffsetToLatLng(draft.startAnchor.point),
        for (final p in draft.points) camera.worldOffsetToLatLng(p),
      ];
      // Le zoom du moment : celui auquel on dessine.
      final drawZoom = camera.pose.zoom;

      final wanted = tilesFor(sketch, drawZoom, mobility: mobility);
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
            sketch: sketch,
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
