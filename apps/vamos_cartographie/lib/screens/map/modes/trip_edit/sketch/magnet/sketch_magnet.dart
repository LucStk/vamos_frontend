import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_editor/path_editor.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/stroke_matcher.dart';

/// Pourquoi un trait est resté tel que dessiné.
enum MagnetProblem {
  /// Aucune voie près du trait : réessayer n'y changerait rien.
  noWay,

  /// Les tuiles n'ont pas pu être chargées.
  offline,

  /// Le calcul a échoué.
  failed;

  bool get canRetry => this != noWay;
}

/// Un trait confié à l'aimant, et le zoom auquel il a été dessiné : il fixe
/// la précision attendue du doigt.
typedef MagnetJob = ({DrawnStroke stroke, double zoom});

final class MagnetState {
  const MagnetState({
    this.on = true,
    this.working = const [],
    this.failed = const [],
    this.problem,
  });

  final bool on;

  /// Les traits en cours de recalage : la carte les fait pulser.
  final List<MagnetJob> working;

  /// Les traits que Réessayer reprend.
  final List<MagnetJob> failed;

  /// Ce qu'il y a à dire du dernier échec ; null : rien.
  final MagnetProblem? problem;
}

/// L'aimant du crayon : allumé, chaque trait se pose sur les voies dès que le
/// doigt se lève.
///
/// Un trait est recalé une fois, et lui seul : ce qui le précède est acquis.
/// Le résultat se pose dans le tracé comme un pas de l'historique, donc
/// Annuler rend le trait dessiné.
final sketchMagnetProvider =
    NotifierProvider.family<SketchMagnet, MagnetState, TripId>(
      SketchMagnet.new,
    );

class SketchMagnet extends Notifier<MagnetState> {
  SketchMagnet(this.tripId);

  final TripId tripId;

  @override
  MagnetState build() {
    // Un trait annulé n'attend plus rien.
    ref.listen(tripHistoryProvider(tripId), (_, history) {
      if (!history.canRedo) return;
      final editor = ref.read(sketchEditorProvider(tripId).notifier);
      bool held(MagnetJob job) => editor.holds(job.stroke);
      final failed = state.failed.where(held).toList();
      _set(
        working: state.working.where(held).toList(),
        failed: failed,
        problem: failed.isEmpty ? null : state.problem,
      );
    });
    return const MagnetState();
  }

  void _set({
    bool? on,
    List<MagnetJob>? working,
    List<MagnetJob>? failed,
    required MagnetProblem? problem,
  }) => state = MagnetState(
    on: on ?? state.on,
    working: working ?? state.working,
    failed: failed ?? state.failed,
    problem: problem,
  );

  /// Éteint, il abandonne ce qu'il faisait : les traits restent dessinés.
  void toggle() => state = MagnetState(on: !state.on);

  /// Oublie ce qui a échoué : les traits restent dessinés.
  void dismiss() => _set(failed: const [], problem: null);

  void retry() {
    final again = state.failed;
    dismiss();
    for (final job in again) {
      unawaited(_snap(job));
    }
  }

  void strokeDrawn(DrawnStroke stroke) {
    if (!state.on || matchMobilityOf(stroke.mobility) == null) return;
    final zoom = ref.read(mapCameraProvider).pose.zoom;
    unawaited(_snap((stroke: stroke, zoom: zoom)));
  }

  Future<void> _snap(MagnetJob job) async {
    final (:stroke, :zoom) = job;
    _set(
      working: [...state.working, job],
      // Ce qui peut être réessayé reste dit ; le reste a été lu.
      problem: state.failed.isEmpty ? null : state.problem,
    );
    final camera = ref.read(mapCameraProvider);
    MagnetProblem? problem;
    try {
      final result = await ref.read(strokeMatcherProvider)(
        [
          camera.worldOffsetToLatLng(stroke.from),
          for (final p in stroke.points) camera.worldOffsetToLatLng(p),
        ],
        zoom,
        matchMobilityOf(stroke.mobility)!,
      );
      if (!_expects(job)) return;
      if (result.stats.matchedLength > 0) {
        await _place(
          job,
          .snap(stroke, sketchSectionsOf(result, camera, from: stroke.from)),
        );
      } else {
        problem = MagnetProblem.noWay;
      }
    } on MatchTilesUnavailable {
      problem = MagnetProblem.offline;
    } on Object catch (e, stack) {
      debugPrint('Recalage : échec ($e)\n$stack');
      problem = MagnetProblem.failed;
    }
    // Annulé ou aimant éteint entre-temps : il n'y a plus rien à en dire.
    if (!_expects(job)) return;
    _set(
      working: [
        for (final j in state.working)
          if (!identical(j.stroke, stroke)) j,
      ],
      failed: [...state.failed, if (problem?.canRetry ?? false) job],
      problem: problem ?? state.problem,
    );
  }

  bool _expects(MagnetJob job) =>
      ref.mounted && state.working.any((j) => identical(j.stroke, job.stroke));

  /// Pose le résultat. L'éditeur le refuse tant qu'un doigt dessine : on
  /// attend qu'il se lève.
  Future<void> _place(MagnetJob job, SketchIntent snap) async {
    final provider = sketchEditorProvider(tripId);
    while (_expects(job) && !ref.read(provider.notifier).dispatch(snap)) {
      final changed = Completer<void>();
      // Par le conteneur : l'éditeur lit l'aimant, un `ref.listen` ferait une
      // dépendance circulaire.
      final sub = ref.container.listen(provider, (_, _) {
        if (!changed.isCompleted) changed.complete();
      });
      await changed.future;
      sub.close();
    }
  }
}

/// L'aimant du voyage ouvert travaille : l'horloge de la carte tourne.
final magnetWorkingProvider = Provider<bool>((ref) {
  final mode = ref.watch(mapModeProvider);
  return mode is TripMode &&
      ref.watch(
        sketchMagnetProvider(mode.tripId).select((m) => m.working.isNotEmpty),
      );
});
