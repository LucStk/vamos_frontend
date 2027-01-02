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

  /// [SketchMagnet.patience] est passée.
  slow,

  /// Le calcul a échoué.
  failed;

  bool get canRetry => this != noWay;
}

/// Un trait confié à l'aimant, et le zoom auquel il a été dessiné : il fixe
/// la précision attendue du doigt.
final class MagnetJob {
  MagnetJob(this.stroke, this.zoom);

  final DrawnStroke stroke;
  final double zoom;

  final _stop = Completer<void>();

  /// Aboutit quand son résultat n'intéresse plus personne.
  Future<void> get stopped => _stop.future;

  void stop() {
    if (!_stop.isCompleted) _stop.complete();
  }
}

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
///
/// Un trait annulé, effacé ou redessiné pendant son calcul l'arrête ; ce que
/// le nouveau trait en laisse repart avec lui, d'un seul tenant.
final sketchMagnetProvider =
    NotifierProvider.family<SketchMagnet, MagnetState, TripId>(
      SketchMagnet.new,
    );

class SketchMagnet extends Notifier<MagnetState> {
  SketchMagnet(this.tripId);

  final TripId tripId;

  /// Au-delà, le recalage s'arrête et on le dit.
  static const patience = Duration(seconds: 20);

  /// Les traits déjà vus dans un tracé : un trait levé peut n'y entrer
  /// qu'après coup, son absence ne veut alors rien dire.
  final _seen = Expando<bool>();

  @override
  MagnetState build() {
    ref.listen(
      tripHistoryProvider(tripId),
      (_, history) => _sketchesChanged(undone: history.canRedo),
    );
    return const MagnetState();
  }

  /// Arrête les traits qui ne sont plus dans les tracés. Annulés ([undone]),
  /// ils n'attendent plus rien ; redessinés ou gommés en partie, ce qu'il en
  /// reste repart, avec le trait qui les remplace.
  void _sketchesChanged({required bool undone}) {
    final editor = ref.read(sketchEditorProvider(tripId).notifier);
    final jobs = [...state.failed, ...state.working];
    final gone = <MagnetJob>[];
    for (final job in jobs) {
      if (editor.holds(job.stroke)) {
        _seen[job.stroke] = true;
      } else if (_seen[job.stroke] ?? false) {
        gone.add(job);
      }
    }
    if (gone.isEmpty && !undone) return;
    final again = [
      if (!undone)
        for (final stroke in editor.standing([for (final j in jobs) j.stroke]))
          if (gone.any((j) => stroke.shares(j.stroke)))
            MagnetJob(
              stroke,
              jobs.lastWhere((j) => stroke.shares(j.stroke)).zoom,
            ),
    ];
    bool stays(MagnetJob job) =>
        !gone.contains(job) && !again.any((a) => a.stroke.shares(job.stroke));
    final failed = state.failed.where(stays).toList();
    _set(
      working: state.working.where(stays).toList(),
      failed: failed,
      problem: failed.isEmpty ? null : state.problem,
    );
    for (final job in again) {
      unawaited(_snap(job));
    }
  }

  void _set({
    bool? on,
    List<MagnetJob>? working,
    List<MagnetJob>? failed,
    required MagnetProblem? problem,
  }) {
    final before = state.working;
    state = MagnetState(
      on: on ?? state.on,
      working: working ?? state.working,
      failed: failed ?? state.failed,
      problem: problem,
    );
    for (final job in before) {
      if (!state.working.contains(job)) job.stop();
    }
  }

  /// Éteint, il abandonne ce qu'il faisait : les traits restent dessinés.
  void toggle() =>
      _set(on: !state.on, working: const [], failed: const [], problem: null);

  /// Oublie ce qui a échoué : les traits restent dessinés.
  void dismiss() => _set(failed: const [], problem: null);

  void retry() {
    final again = state.failed;
    dismiss();
    for (final job in again) {
      unawaited(_snap(MagnetJob(job.stroke, job.zoom)));
    }
  }

  void strokeDrawn(DrawnStroke stroke) {
    if (!state.on || matchMobilityOf(stroke.mobility) == null) return;
    final zoom = ref.read(mapCameraProvider).pose.zoom;
    unawaited(_snap(MagnetJob(stroke, zoom)));
  }

  Future<void> _snap(MagnetJob job) async {
    final stroke = job.stroke;
    _set(
      working: [...state.working, job],
      // Ce qui peut être réessayé reste dit ; le reste a été lu.
      problem: state.failed.isEmpty ? null : state.problem,
    );
    final camera = ref.read(mapCameraProvider);
    final clock = Timer(patience, job.stop);
    final forget = ref.onDispose(clock.cancel);
    MagnetProblem? problem;
    try {
      final result = await Future.any([
        ref.read(strokeMatcherProvider)(
          [
            camera.worldOffsetToLatLng(stroke.from),
            for (final p in stroke.points) camera.worldOffsetToLatLng(p),
          ],
          job.zoom,
          matchMobilityOf(stroke.mobility)!,
          job.stopped,
        ),
        job.stopped.then((_) => throw TimeoutException(null, patience)),
      ]);
      clock.cancel();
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
    } on TimeoutException {
      problem = MagnetProblem.slow;
    } on Object catch (e, stack) {
      debugPrint('Recalage : échec ($e)\n$stack');
      problem = MagnetProblem.failed;
    } finally {
      clock.cancel();
      forget();
    }
    // Posé, annulé ou aimant éteint entre-temps : il n'y a plus rien à en dire.
    if (!_expects(job)) return;
    _set(
      working: [
        for (final j in state.working)
          if (j != job) j,
      ],
      failed: [...state.failed, if (problem?.canRetry ?? false) job],
      problem: problem ?? state.problem,
    );
  }

  bool _expects(MagnetJob job) => ref.mounted && state.working.contains(job);

  /// Pose le résultat. L'éditeur le refuse tant qu'un doigt dessine : on
  /// attend qu'il se lève, et que ce qu'il a dessiné soit écrit, car il a pu
  /// redessiner ce trait-ci.
  Future<void> _place(MagnetJob job, SketchIntent snap) async {
    final provider = sketchEditorProvider(tripId);
    while (true) {
      await ref.read(provider.notifier).writes;
      if (!_expects(job)) return;
      if (ref.read(provider.notifier).dispatch(snap)) {
        // Dans le même tour : le trait quitte le tracé parce qu'il est posé,
        // et non parce qu'on l'a redessiné.
        _set(
          working: [
            for (final j in state.working)
              if (j != job) j,
          ],
          problem: state.problem,
        );
        return;
      }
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
