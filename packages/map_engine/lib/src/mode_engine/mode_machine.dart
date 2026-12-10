import 'package:map_engine/src/gesture_engine/hit_test.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/command_scope.dart';
import 'package:map_engine/src/mode_engine/effect/effect.dart';
import 'package:map_engine/src/mode_engine/mode.dart';
import 'package:map_engine/src/mode_engine/mode_state.dart';
import 'package:map_engine/src/mode_engine/overlay.dart';
import 'package:map_engine/src/mode_engine/transition.dart';

mixin ModeMachine implements GestureSink {
  void setState(ModeState state);
  Mode get mode => state.mode;
  ModeState get state;

  HandlerRegistry get registry;
  EffectQueue get effectQueue;

  void schedule(PendingRun run, {Object? waiting}) {
    final reg = registry; // lu ici, donc après le _commit de apply()
    effectQueue.add(() async {
      try {
        apply(await run.execute(reg, () => state));
      } catch (e, st) {
        print('effet en échec : $e\n$st');
        rethrow;
      } finally {
        // L'attente que cette transition avait posée est finie, quoi qu'il
        // soit arrivé. Si une autre a été posée entre-temps — le `then` a
        // relancé un calcul —, ce n'est pas la nôtre et on la laisse.
        if (waiting != null && identical(state.busy, waiting)) {
          _commit(state.idle());
        }
      }
    });
  }

  void apply(Transition? transition) {
    final reg = registry;
    final t = transition?.resolve(
      TransitionContext(state, reg.maybeOf<CommandScope>()),
    );
    if (t == null) return;
    _commit(state.after(t));
    // Hors de la file : le geste vient de changer l'état dans ce tour-ci, et
    // ce qui s'ensuit n'a pas à attendre derrière un appel réseau en cours.
    t.dispatch?.run(reg);
    final pending = t.pending;
    if (pending != null) schedule(pending, waiting: t.busy);
  }

  @override
  void send(MapGesture event) {
    final overlay = state.overlay;
    final interception = overlay?.intercept(event) ?? Interception.pass;

    if (interception.dismisses) {
      dismissOverlay();
    } else if (overlay != null) {
      final visible = overlay.visibleAfter(event);
      if (visible != null) _commit(state.withOverlayVisible(visible));
    }

    if (interception.consumes) return;
    // Le moteur attend une réponse : le geste n'a rien à changer d'ici là,
    // et ce qui est en train d'être écrit ne doit pas bouger sous la main.
    // La caméra, elle, n'est pas concernée : elle ne passe pas par ici.
    if (state.isBusy) return;
    apply(mode.dispatchGesture(event));
  }

  @override
  void dismissOverlay() => _commit(state.withoutOverlay());

  void _commit(ModeState next) {
    if (!identical(next, state)) setState(next);
  }
}
