import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/sketch/sketch_action.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_draft.dart';
import 'package:trip_application/src/route/sketch/sketch_write.dart';

/// L'engine du tracé : le tracé en cours et la mobilité dans laquelle on
/// dessine, avec ce que les gestes veulent dire sur eux.
///
/// Une valeur, sans Riverpod ni caméra : l'application la monte sur un
/// provider, qui traduit les coordonnées et écrit sur l'appareil. Ici tout
/// s'éprouve sans moteur ni carte.
///
/// Chaque intention rend l'engine d'après. Celles qui demandent un tracé se
/// rendent telles quelles quand il n'y en a pas : un geste qui arrive sans
/// tracé ne fabrique pas de tracé par surprise — seul [startedAt] en ouvre un.
///
/// Pas d'égalité de valeur, volontairement. Un trait pose un point par image,
/// et chaque comparaison parcourrait toute sa liste de points ; l'identité
/// suffit, puisqu'une intention qui ne change rien rend déjà `this`.
final class SketchEngine {
  const SketchEngine({this.draft, this.mobility = kDefaultMobility});

  /// Rien en cours, dans la mobilité par défaut.
  static const idle = SketchEngine();

  /// Le tracé en cours, null s'il n'y en a pas.
  final SketchDraft? draft;

  /// La mobilité des gestes à venir. Ce qui est déjà tracé garde la sienne :
  /// en changer ouvre une portion, ça ne repeint pas le tracé.
  final MobilityType mobility;

  /// Il y a de quoi écrire : un tracé, et au moins un segment dedans.
  bool get hasSegment => draft?.hasSegment ?? false;

  /// Où ce tracé est gardé, null tant qu'il ne l'est pas.
  SketchTarget? get target => draft?.target;

  // --- Ce que veulent dire les gestes --------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant s'il y en avait un.
  ///
  /// Sans cible : il fera son propre plan, donc repartir de la route laisse le
  /// précédent là où il est gardé.
  SketchEngine startedAt(SketchAnchor anchor, {bool opensAtAnchor = false}) =>
      _with(SketchDraft(startAnchor: anchor, opensAtAnchor: opensAtAnchor));

  /// Reprend un tracé gardé.
  ///
  /// Le crayon reprend la mobilité où ce tracé s'est arrêté : sans ça on le
  /// prolongerait dans celle du dernier tracé de la route.
  SketchEngine resumed(SketchDraft kept) => SketchEngine(
    draft: kept,
    mobility: kept.mobilities.lastOrNull?.value ?? mobility,
  );

  /// Oublie le tracé. La mobilité choisie reste : elle appartient au crayon,
  /// pas au tracé.
  SketchEngine cleared() => draft == null ? this : _with(null);

  /// Retient où le pointeur a saisi le crayon, par rapport à sa pointe.
  SketchEngine grabbedAt(WorldOffset pointer) =>
      _changing((d) => d.grabbedAt(pointer));

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  ///
  /// [endingAt] nul détache : le tracé ne va plus à la route, il va où le
  /// doigt est.
  SketchEngine extended(WorldOffset pointer, {SketchAnchor? endingAt}) =>
      _changing(
        (d) => d.extendStroke(pointer, mobility).endingAt(endingAt),
      );

  /// Le doigt se lève : le geste devient une action, annulable d'un seul undo.
  SketchEngine released() => _changing((d) => d.endStroke());

  /// Ajoute des points comme un geste déjà achevé (un point posé, le curseur).
  SketchEngine appended(List<WorldOffset> points) =>
      _changing((d) => d.appending(points, mobility));

  /// Efface les [count] derniers points.
  SketchEngine erased(int count) => _changing((d) => d.erase(count));

  SketchEngine undone() => _changing((d) => d.undo());

  SketchEngine redone() => _changing((d) => d.redo());

  /// Remplace le dessin par le tracé recalé sur les voies, portion par
  /// portion.
  SketchEngine snapped(List<SketchSection> sections) =>
      _changing((d) => d.snapped(sections, mobility));

  /// Détache l'arrivée du tracé de la route.
  SketchEngine detached() => _changing((d) => d.detached());

  /// Dit où le tracé est désormais gardé. Vient de l'écriture, qui seule
  /// choisit l'arête d'un tracé qui vient de naître.
  SketchEngine targetedAt(SketchTarget at) =>
      _changing((d) => d.targetedAt(at));

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  SketchEngine failing(Failure failure) => _changing((d) => d.failing(failure));

  /// Choisit la mobilité des gestes à venir.
  SketchEngine choosing(MobilityType type) =>
      type == mobility ? this : SketchEngine(draft: draft, mobility: type);

  // --- Copies --------------------------------------------------------------

  SketchEngine _with(SketchDraft? next) =>
      SketchEngine(draft: next, mobility: mobility);

  /// Applique [change] au tracé en cours. Sans tracé, ou si l'action ne change
  /// rien — un undo sans rien à annuler —, rend `this` : l'appelant y lit qu'il
  /// n'a rien à écrire.
  SketchEngine _changing(SketchDraft Function(SketchDraft draft) change) {
    final current = draft;
    if (current == null) return this;
    final next = change(current);
    return next == current ? this : _with(next);
  }
}
