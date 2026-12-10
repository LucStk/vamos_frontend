import 'package:map_engine/src/mode_engine/command_scope.dart';
import 'package:map_engine/src/mode_engine/command.dart';
import 'package:map_engine/src/mode_engine/dispatch.dart';
import 'package:map_engine/src/mode_engine/effect/effect.dart';
import 'package:map_engine/src/mode_engine/mode.dart';
import 'package:map_engine/src/mode_engine/mode_state.dart';
import 'package:map_engine/src/mode_engine/overlay.dart';
import 'package:map_engine/src/mode_engine/slots.dart';

// Les commandes importent `Done` depuis ici : on le réexporte.

part 'transition/resolved.dart';
part 'transition/deferred.dart';

/// Ce qu'une transition différée peut lire pour se décider : l'état du mode,
/// et l'application elle-même quand elle est joignable.
final class TransitionContext {
  const TransitionContext(this.state, [this.scope]);
  final ModeState state;
  final CommandScope? scope;
}

/// Ce qu'un mode ou un intent renvoie :
/// - [ResolvedTransition] : décrite complètement ;
/// - [DeferredTransition] : construite avec le contexte et le mode courants.
///
/// Les combinateurs d'instance (`and`, `withOverlay`, `closingOverlay`,
/// `switchingTo`, `running`) décrivent un ENREGISTREMENT de champs, pas une
/// séquence : `.running(c).switchingTo(m)` et `.switchingTo(m).running(c)`
/// sont équivalents (le mode est toujours posé avant l'effet).
sealed class Transition {
  const Transition();

  ResolvedTransition? resolve(TransitionContext context);

  /// Applique [f] au résultat, quand il sera connu.
  Transition _map(ResolvedTransition Function(ResolvedTransition) f);

  // --- Combinateurs (chaînables sur Resolved ET Deferred) ------------------

  /// Ajoute un changement de slot. `null` vide le slot.
  Transition and<T extends Object>(Slot<T> slot, T? value) =>
      _map((r) => r.and(slot, value));

  Transition clearSlot<T extends Object>(Slot<T> slot) =>
      _map((r) => r.clearSlot(slot));

  /// Ouvre / remplace l'overlay.
  Transition withOverlay(Overlay o) => _map((r) => r.withOverlay(o));

  /// Ferme explicitement l'overlay.
  Transition closingOverlay() => _map((r) => r.closingOverlay());

  /// Appelle [d] dans le tour du geste, juste après que l'état est posé.
  Transition dispatching(Dispatch d) => _map((r) => r.dispatching(d));

  /// Dit que le moteur attend l'effet de cette transition : les gestes ne
  /// l'atteignent plus, et l'interface peut le montrer.
  ///
  /// [token] revient dans `ModeState.busy` : celui qui lance l'effet le
  /// reconnaît dans son `then` et sait si sa réponse est encore attendue. Le
  /// moteur efface l'attente quand cet effet-là se termine, quoi qu'il
  /// advienne — rien ne reste figé parce qu'on a oublié de la lever.
  Transition waiting(Object token) => _map((r) => r.waiting(token));

  /// Lève l'attente en cours sans attendre sa réponse : celui qui l'a lancée
  /// ne reconnaîtra plus son jeton et ignorera ce qui lui reviendra. C'est ce
  /// que veut dire « Annuler » sur un calcul en cours.
  Transition cancelling() => _map((r) => r.cancelling());

  /// Change de mode. Dernier appel gagnant.
  Transition switchingTo(Mode mode) => _map((r) => r.switchingTo(mode));

  /// Lance un effet. `then` reçoit le mode COURANT à la fin, et seulement
  /// si l'effet a réussi. Un seul effet par transition : pour enchaîner,
  /// utiliser `then`.
  Transition running<R extends Object>(
    Command<R> command, {
    Transition? Function(ModeState current, R result)? then,
  }) => _map((r) => r.running(command, then: then));

  // --- Immédiates (renvoient ResolvedTransition : les combinateurs sont
  //     disponibles avec leur type de retour précis) -----------------------

  static ResolvedTransition stay() => const ResolvedTransition();

  static ResolvedTransition to(Mode mode) => ResolvedTransition(mode: mode);

  static ResolvedTransition overlay(Overlay o) =>
      ResolvedTransition(overlay: o);

  static ResolvedTransition dismiss() =>
      const ResolvedTransition(closesOverlay: true);

  /// Ne change que le slot. `null` le vide.
  static ResolvedTransition set<T extends Object>(Slot<T> slot, T? value) =>
      ResolvedTransition(slots: [(slot, value)]);

  /// Lance un effet sans changer de mode.
  static ResolvedTransition run<R extends Object>(
    Command<R> command, {
    Transition? Function(ModeState current, R result)? then,
  }) => const ResolvedTransition().running(command, then: then);

  // --- Différées : `null` annule l'action ----------------------------------

  static DeferredTransition withState(
    Transition? Function(ModeState state) build,
  ) => DeferredTransition((c) => build(c.state));

  /// Se décide sur ce que l'application tient en ce moment, sans passer par la
  /// file : un mode y lit ce dont il a besoin pour choisir, là où un dispatch
  /// ne ferait qu'agir. Rien si le scope n'est pas là, ou pas de la forme
  /// [S].
  static DeferredTransition withScope<S extends CommandScope>(
    Transition? Function(S scope) build,
  ) => DeferredTransition((c) {
    final scope = c.scope;
    return scope is S ? build(scope) : null;
  });

  static DeferredTransition withMode<S extends Mode>(
    Transition? Function(S mode) build,
  ) => withState((st) => st.mode is S ? build(st.mode as S) : null);

  static DeferredTransition withSlot<T extends Object>(
    Slot<T> slot,
    Transition? Function(T value) build,
  ) => withState((st) {
    final v = st.slots.get(slot);
    return v == null ? null : build(v);
  });

  static DeferredTransition update<T extends Object>(
    Slot<T> slot,
    T? Function(T current) change,
  ) => withSlot<T>(slot, (v) => set<T>(slot, change(v)));
}
