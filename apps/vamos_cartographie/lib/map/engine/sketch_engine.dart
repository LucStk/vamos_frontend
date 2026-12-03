import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

part 'sketch_engine.g.dart';

/// L'engine du tracé, monté.
///
/// Il tient le tracé en cours (`SketchEngine`, dans `trip_application`) et
/// répond aux gestes que les modes lui dispatchent. C'est aussi lui qui écrit
/// sur l'appareil : traduire des offsets en latitudes demande la caméra, et
/// choisir entre plan neuf, fourche et réécriture d'arête demande les plans
/// gardés — deux choses que le moteur n'a pas et n'a pas à avoir.
///
/// La scène et les panneaux le lisent par `currentSketchProvider`, qui suit le
/// voyage ouvert.
@Riverpod(keepAlive: true)
class SketchEngineNotifier extends _$SketchEngineNotifier
    implements SketchScope {
  @override
  SketchEngine build(TripId tripId) {
    // Le tracé en mémoire ne vit que dans l'outil : en sortir le laisse sur
    // l'appareil, d'où la carte le propose à reprendre. C'est ce que
    // `retainedSlots` disait du temps où il vivait dans un slot.
    ref.listen(mapModeProvider, (_, next) {
      if (next is! SketchToolMode) _leftTool();
    });
    return SketchEngine.idle;
  }

  @override
  SketchEngine get engine => state;

  // --- Ce que les gestes veulent dire -------------------------------------

  @override
  void start(SketchAnchor anchor, {bool opensAtAnchor = false}) =>
      _apply(state.startedAt(anchor, opensAtAnchor: opensAtAnchor));

  @override
  void adopt(SketchDraft draft) => _apply(state.adopted(draft));

  @override
  void clear() {
    final at = state.target;
    _apply(state.cleared());
    // Le seul moment où l'on peut encore oublier ce qui était gardé : après,
    // plus personne ne sait où il était.
    if (at != null) _forget(at);
  }

  @override
  void grab(WorldOffset pointer) => _apply(state.grabbedAt(pointer));

  @override
  void extend(WorldOffset pointer, {SketchAnchor? endingAt}) =>
      _apply(state.extended(pointer, endingAt: endingAt));

  @override
  void release() => _apply(state.released(), keeps: true);

  @override
  void erase(int count) => _apply(state.erased(count), keeps: true);

  @override
  void undo() => _apply(state.undone(), keeps: true);

  @override
  void redo() => _apply(state.redone(), keeps: true);

  @override
  void snap(List<SketchSection> sections) =>
      _apply(state.snapped(sections), keeps: true);

  @override
  void targetedAt(SketchTarget at) => _apply(state.targetedAt(at));

  @override
  void fail(Failure failure) => _apply(state.failing(failure));

  @override
  void chooseMobility(MobilityType type) => _apply(state.choosing(type));

  @override
  void seedMobility(MobilityType? type) => _apply(state.seeded(type));

  // --- Poser l'état, puis écrire -------------------------------------------

  /// Une intention qui n'a rien changé rend l'engine tel quel : il n'y a alors
  /// ni rendu à refaire, ni rien à écrire.
  void _apply(SketchEngine next, {bool keeps = false}) {
    if (next == state) return;
    state = next;
    if (keeps) _keep();
  }

  void _leftTool() {
    // En mémoire seulement : ce qui est gardé sur l'appareil reste.
    if (state.draft != null) state = state.cleared();
  }

  /// Les écritures se suivent : deux gestes rapprochés ne doivent pas se
  /// croiser, sans quoi la géométrie la plus ancienne peut arriver la
  /// dernière.
  Future<void> _writes = Future.value();

  void _keep() => _after(_write);

  void _forget(SketchTarget at) => _after(() => _forgetting(at));

  void _after(Future<void> Function() work) {
    _writes = _writes.then((_) => work()).catchError((
      Object e,
      StackTrace stack,
    ) {
      // Garder un tracé est une commodité : l'échouer ne doit pas interrompre
      // l'édition. Sans ce log, l'erreur serait invisible.
      debugPrint('Tracé non gardé : $e\n$stack');
    });
  }

  Future<void> _forgetting(SketchTarget at) async {
    // Un tracé d'une seule arête est tout son plan. Oublier une branche sans
    // toucher à son hôte demandera de retirer l'arête seule.
    await ref.read(storedSketchesStoreProvider).remove(tripId, at.planId);
    ref.invalidate(storedSketchesProvider(tripId));
  }

  Future<void> _write() async {
    final draft = state.draft;
    // Un tracé sans segment n'est pas un plan : ce qui était gardé est oublié.
    if (draft == null || !draft.hasSegment) {
      final at = draft?.target;
      if (at != null) await _forgetting(at);
      return;
    }

    final camera = ref.read(mapCameraProvider);
    // Le service décide seul entre plan neuf, fourche et réécriture de
    // l'arête : ici on ne fait que traduire ce que le tracé a en mémoire.
    final written = writeSketch(
      plans: await ref.read(storedSketchesProvider(tripId).future),
      newPlanId: await _freePlanId(),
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

    await ref.read(storedSketchesStoreProvider).save(tripId, written.plan);
    ref.invalidate(storedSketchesProvider(tripId));

    // Le tracé retient l'arête que l'écriture a choisie : le geste suivant la
    // retrouve au lieu d'en créer une autre.
    _apply(state.targetedAt(written.at));
  }

  /// Un id qu'aucun plan gardé n'occupe.
  ///
  /// Le premier tracé d'un voyage prend le nom simple ; les suivants se
  /// distinguent par l'instant de leur création, sans compteur à tenir.
  Future<Id<StoredSketch>> _freePlanId() async {
    final base = 'sketch-${tripId.value}';
    final taken = {
      for (final p in await ref.read(storedSketchesProvider(tripId).future))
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

/// L'engine du tracé du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un engine au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `SketchEngine` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.
@Riverpod(keepAlive: true)
SketchEngine currentSketch(Ref ref) {
  final mode = ref.watch(mapModeProvider);
  return mode is TripMode
      ? ref.watch(sketchEngineProvider(mode.tripId))
      : SketchEngine.idle;
}
