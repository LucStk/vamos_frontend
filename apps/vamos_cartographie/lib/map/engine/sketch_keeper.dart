import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

part 'sketch_keeper.g.dart';

/// L'engine du tracé : ce qui décide de ce qui sort de la mémoire.
///
/// Le moteur le prévient à chaque point d'arrêt d'un geste ([keep]), sans
/// rien lui passer. À lui de lire le tracé, de le traduire en données durables
/// et de choisir où l'écrire — `writeSketch` tranche entre plan neuf, fourche
/// et réécriture d'une arête.
///
/// Les modes n'ont donc plus à nommer d'enregistrement, ni à se souvenir d'où
/// un tracé est gardé : ils disent qu'un geste s'achève, c'est tout.
@Riverpod(keepAlive: true)
Keeper sketchKeeper(Ref ref) => _SketchKeeper(ref);

class _SketchKeeper implements Keeper {
  _SketchKeeper(this._ref);

  final Ref _ref;

  @override
  void keep() {
    // Rien à attendre : le geste a déjà modifié le tracé en mémoire, et la
    // carte le montre. L'écriture suit à son rythme.
    _write().catchError((Object e, StackTrace stack) {
      // Garder un tracé est une commodité : l'échouer ne doit pas interrompre
      // l'édition. Sans ce log, l'erreur serait invisible.
      debugPrint('Tracé non gardé : $e\n$stack');
    });
  }

  Future<void> _write() async {
    final mode = _ref.read(mapModeProvider);
    if (mode is! TripMode) return;
    final tripId = mode.tripId;
    final draft = _ref.read(modeSlotProvider(sketchDraftSlot));
    final store = _ref.read(storedSketchesStoreProvider);

    // Plus rien à garder : ce qui l'était est oublié.
    if (draft == null || !draft.hasSegment) {
      final at = draft?.target;
      if (at != null) await store.remove(tripId, at.planId);
      _ref.invalidate(storedSketchesProvider(tripId));
      return;
    }

    final camera = _ref.read(mapCameraProvider);
    final written = writeSketch(
      plans: await _ref.read(storedSketchesProvider(tripId).future),
      newPlanId: await _freePlanId(tripId),
      write: SketchWrite(
        origin: _originOf(draft.startAnchor, camera),
        points: [for (final p in draft.points) camera.worldOffsetToLatLng(p)],
        sources: [
          for (final s in draft.sources) StoredSpan(s.startIndex, s.value),
        ],
        // Les vraies portions du tracé : chacune garde la mobilité dans
        // laquelle elle a été dessinée.
        mobilities: [
          for (final s in draft.mobilities) StoredSpan(s.startIndex, s.value),
        ],
        end: draft.endAnchor?.toRouteAnchor(camera),
        opensAtAnchor: draft.opensAtAnchor,
        target: draft.target,
      ),
    );

    await store.save(tripId, written.plan);
    _ref.invalidate(storedSketchesProvider(tripId));

    // Le tracé retient l'arête que l'écriture a choisie : le geste suivant la
    // retrouve au lieu d'en créer une autre. Par le même dispatch synchrone
    // que les gestes, donc sans repasser par la file d'effets.
    _ref
        .read(appModeMachineProvider.notifier)
        .apply(editSketch((d) => d?.targetedAt(written.at)));
  }

  /// Un id qu'aucun plan gardé n'occupe.
  ///
  /// Le premier tracé d'un voyage prend le nom simple ; les suivants se
  /// distinguent par l'instant de leur création, sans compteur à tenir.
  Future<Id<StoredSketch>> _freePlanId(TripId tripId) async {
    final base = 'sketch-${tripId.value}';
    final taken = {
      for (final p in await _ref.read(storedSketchesProvider(tripId).future))
        p.id.value,
    };
    return Id<StoredSketch>(
      taken.contains(base)
          ? '$base-${DateTime.now().microsecondsSinceEpoch}'
          : base,
    );
  }

  /// L'ancre du tracé telle que le modèle la comprend.
  ///
  /// C'est le seul endroit où la caméra sert à ça : la scène parle en offsets,
  /// le disque en ancres de route et en latitudes.
  SketchOrigin _originOf(SketchAnchor anchor, MapCameraReader camera) {
    final point = camera.worldOffsetToLatLng(anchor.point);
    return switch (anchor) {
      // Une ancre de route en a toujours une : c'est la branche qui n'en a
      // pas, et elle passe par l'autre branche de ce switch.
      RouteSketchAnchor() => RouteOrigin(
        anchor.toRouteAnchor(camera)!,
        point: point,
      ),
      PlanSketchAnchor(:final planId, :final edgeId, :final vertex) =>
        ForkOrigin(
          planId: planId,
          edgeId: edgeId,
          vertex: vertex,
          point: point,
        ),
    };
  }
}
