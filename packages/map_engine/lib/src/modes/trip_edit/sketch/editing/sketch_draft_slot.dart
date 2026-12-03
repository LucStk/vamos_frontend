import 'package:map_engine/src/mode_engine/mode_state.dart';
import 'package:map_engine/src/mode_engine/slots.dart';
import 'package:map_engine/src/mode_engine/transition.dart';
import 'package:trip_application/trip_application.dart';

/// Le tracé en cours d'édition.
///
/// Le tracé lui-même vit dans `trip_application` : c'est une valeur de domaine,
/// sans rien de la scène, et elle s'y laisse éprouver. Seul son rangement
/// — un slot — appartient au moteur.
const sketchDraftSlot = Slot<SketchDraft>('sketchDraft');

/// Modifie le tracé en cours, sur place.
///
/// [change] reçoit le tracé tel qu'il est — null s'il n'y en a pas — et rend
/// celui d'après ; null l'efface. C'est appliqué dans le tour du geste, et non
/// par la file d'effets : le dessin suit le doigt même pendant un appel
/// réseau.
///
/// [keep] dit que le tracé s'arrête là sur un état qui mérite le disque : la
/// fin d'un geste, pas chacun de ses points. Le mode sait quand un geste
/// s'achève ; c'est l'engine qui sait quoi en écrire.
Transition editSketch(
  SketchDraft? Function(SketchDraft? current) change, {
  bool keep = false,
}) {
  Transition edit(ModeState st) {
    final next = change(st.slots.get(sketchDraftSlot));
    final set = Transition.set(sketchDraftSlot, next);
    return keep ? set.keepingSketch() : set;
  }

  return Transition.withState(edit);
}
