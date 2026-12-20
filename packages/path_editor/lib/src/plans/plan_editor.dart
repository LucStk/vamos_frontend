import 'dart:async';

import 'package:latlong2/latlong.dart';

import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/plans/sketch_projector.dart';
import 'package:path_editor/src/plans/stored_sketches_repository.dart';
import 'package:path_editor/src/domain/routing_failure.dart';
import 'package:path_editor/src/plans/plan_step.dart';
import 'package:path_editor/src/plans/plan_merge.dart';
import 'package:path_editor/src/plans/plan_restore.dart';
import 'package:path_editor/src/plans/plan_rub.dart';
import 'package:path_editor/src/plans/plan_store.dart';
import 'package:path_editor/src/plans/sketch_action.dart';
import 'package:path_editor/src/plans/sketch_anchor.dart';
import 'package:path_editor/src/plans/sketch_draft.dart';
import 'package:path_editor/src/plans/sketch_write.dart';
import 'package:path_editor/src/domain/geometry_source.dart';
import 'package:path_editor/src/domain/mobility_type.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';
import 'package:path_editor/src/layers/layer_editor.dart';

/// L'édition des plans d'un propriétaire [K] (un voyage, pour l'app) : le
/// tracé en cours, et ceux qui sont gardés.
///
/// Comme `RouteEditor` et `WaypointEditor` : un mixin qui fait avancer un état
/// ([PlanStore]) et écrit à côté, que l'application monte sur un provider en
/// lui fournissant ses dépendances. Il ne passe pas par la file de mutations :
/// les plans ne sont pas la route, et leur dépôt ordonne ses écritures.
///
/// Les gestes lui parlent par intentions — `release`, `erase`, `dropPlan` — et non
/// en lui passant un tracé : lui seul sait ce qu'il tient, et lui seul décide
/// ce qui mérite le disque. C'est aussi pourquoi ses intentions sont
/// synchrones et ne rendent rien : un trait doit suivre le doigt pendant qu'un
/// itinéraire se calcule.
mixin PlanEditor<K> implements StateWriter<PlanStore> {
  /// À qui sont les plans.
  K get owner;

  /// Les plans gardés.
  StoredSketchesRepository<K> get plansRepo;

  /// Le pont entre les latitudes du disque et les offsets de la scène.
  SketchProjector get projector;

  /// Les plans gardés, tels qu'ils ont déjà été lus. Vides tant que la lecture
  /// n'a pas abouti : ce qui s'en sert se décide dans le tour du geste, et ne
  /// peut pas l'attendre.
  List<StoredSketch> get keptPlans;

  /// L'appareil a changé : ce qui lit les plans gardés doit les relire.
  void plansChanged();

  /// L'historique : le crayon et la gomme y rangent leurs pas, et leurs
  /// écritures passent par sa file.
  PlanRecorder get history;

  // --- Ce que les gestes veulent dire -------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant.
  void start(SketchAnchor anchor, {bool opensAtAnchor = false}) {
    _onSource = null;
    _chain = Object();
    _apply(state.startedAt(anchor, opensAtAnchor: opensAtAnchor));
  }

  /// Le tracé devient [draft] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  void adopt(SketchDraft draft) {
    _chain = Object();
    _apply(state.adopted(draft));
  }

  /// Oublie le tracé, sur l'appareil comme en mémoire.
  ///
  /// L'historique est oublié : on efface aussi quand le tracé vient de
  /// devenir de la route, et revenir à une photo d'avant le doublerait.
  void clear() {
    _onSource = null;
    final at = state.target;
    final chain = _chain;
    _apply(state.cleared());
    history.forget();
    // Le seul moment où l'on peut encore oublier ce qui était gardé : après,
    // plus personne ne sait où il était. Une écriture encore en route peut
    // l'apprendre entre-temps : la chaîne le retrouvera.
    _forget(at, chain);
  }

  /// Le doigt se lève : le geste devient une action annulable, et ce qui est
  /// tracé mérite le disque.
  ///
  /// Parti d'une arête gardée, le trait y greffe une branche, à l'endroit où
  /// le doigt l'a quittée.
  void release() {
    final on = _onSource;
    _onSource = null;
    if (on != null && on.count > 0) return _releaseOffPlan(on);
    _apply(state.released(), keeps: true);
  }

  /// Reprend l'arête gardée [edgeId] là où elle s'arrête : le crayon s'y pose,
  /// et le trait qui suit la prolonge.
  ///
  /// Rien si le crayon y est déjà posé pour ouvrir un calque neuf dans une
  /// autre mobilité (voir [chooseMobility]) : son bout est sous le crayon, et
  /// le saisir ne doit pas rouvrir le calque qu'on vient de fermer, dans son
  /// ancienne mobilité. Revenu à la sienne, on le prolonge.
  void continuePlan({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
  }) {
    final (plan, edge) = _edgeOf(keptPlans, (planId: planId, edgeId: edgeId));
    if (plan == null || edge == null) return;
    if (state.draft
        case SketchDraft(
          target: null,
          points: [],
          startAnchor: PlanSketchAnchor(
            planId: final at,
            spot: PlanVertexSpot(edgeId: final on, :final vertex),
          ),
        )
        when at == planId &&
            on == edgeId &&
            vertex == plan.lineOf(edge).length - 1 &&
            state.mobility != edge.mobilities.lastOrNull?.value) {
      return;
    }
    adopt(plan.draftOf(edge, projector: projector));
  }

  /// Retient où le pointeur a saisi le crayon.
  void grab(WorldOffset pointer) => _apply(state.grabbedAt(pointer));

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  void extend(WorldOffset pointer, {SketchAnchor? endingAt}) =>
      _apply(state.extended(pointer, endingAt: endingAt));

  void erase(int count) => _apply(state.erased(count), keeps: true);

  // --- Repasser sur un tracé gardé -----------------------------------------

  /// Le trait en cours, s'il est parti d'une arête gardée : combien de ses
  /// premiers points sont restés posés sur elle, où sur elle était le dernier,
  /// et si le doigt l'a quittée depuis. Null pour tout autre trait.
  ({int count, double position, bool left})? _onSource;

  /// Ouvre un tracé sur l'arête gardée [edgeId], au sommet le plus proche de
  /// [position] : le trait qui suit la redessine s'il se lève sur elle
  /// ([releaseOn]), et y greffe une branche sinon ([release]).
  void startOnPlan({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) {
    final anchor = planAnchorAt(
      planId: planId,
      edgeId: edgeId,
      position: position,
    );
    if (anchor == null) return;
    start(anchor);
    _onSource = (count: 0, position: position, left: false);
  }

  /// Le doigt parti d'une arête gardée est sur elle : en [position] sur sa
  /// polyligne, en [pointer] sur la carte, déjà posé sur l'arête — elle est
  /// collante.
  void alongPlan(WorldOffset pointer, {required double position}) {
    extend(pointer);
    final on = _onSource;
    if (on != null && !on.left) {
      _onSource = (count: on.count + 1, position: position, left: false);
    }
  }

  /// Le doigt parti d'une arête gardée l'a quittée : le trait va où il est.
  void offPlan(WorldOffset pointer) {
    extend(pointer);
    final on = _onSource;
    if (on != null && !on.left) {
      _onSource = (count: on.count, position: on.position, left: true);
    }
  }

  /// Le trait parti d'une arête gardée se lève ailleurs : c'est une branche,
  /// greffée là où le doigt a quitté l'arête. Ce qu'il a suivi sur elle avant
  /// de la quitter ne compte pas.
  ///
  /// Rien si le doigt ne l'a jamais quittée.
  void _releaseOffPlan(({int count, double position, bool left}) on) {
    final drawn = state.released().draft;
    final start = drawn?.startAnchor;
    final spot = start is PlanSketchAnchor ? start.spot : null;
    final rest = drawn == null || on.count >= drawn.points.length
        ? const <WorldOffset>[]
        : drawn.points.sublist(on.count);
    final anchor = start is PlanSketchAnchor && spot is PlanVertexSpot
        ? planAnchorAt(
            planId: start.planId,
            edgeId: spot.edgeId,
            position: on.position,
          )
        : null;
    if (!on.left || rest.isEmpty || anchor == null) {
      _apply(state.cleared());
      return;
    }
    _apply(state.startedAt(anchor).appended(rest), keeps: true);
  }

  /// Le doigt se lève sur l'arête gardée [edgeId] du plan [planId], en
  /// [position] sur elle.
  ///
  /// Un trait parti de cette même arête redessine la portion qui va de son
  /// départ jusqu'ici : elle est remplacée par ce qui vient d'être dessiné,
  /// dans un sens ou dans l'autre, et le tracé en mémoire s'arrête là.
  ///
  /// Tout autre trait se lève comme d'habitude ([release]) : parti d'une
  /// arête, c'est une branche.
  void releaseOn(
    Id<StoredEdge> edgeId,
    double position, {
    Id<StoredSketch>? planId,
  }) {
    final released = state.released();
    final drawn = released.draft;
    final start = drawn?.startAnchor;
    if (drawn == null ||
        drawn.target != null ||
        !drawn.hasSegment ||
        start is! PlanSketchAnchor) {
      return release();
    }
    final spot = start.spot;
    final (_, edge) = _edgeOf(keptPlans, (
      planId: start.planId,
      edgeId: edgeId,
    ));
    if (spot is! PlanVertexSpot ||
        edge == null ||
        spot.edgeId != edgeId ||
        (planId != null && planId != start.planId)) {
      return release();
    }
    final end = position.round().clamp(0, edge.pointCount - 1);
    if (end == spot.vertex) return release();
    _onSource = null;

    // Dessiné à rebours de l'arête : on retourne le trait, l'arête garde son
    // sens. Un seul geste, donc une seule provenance ; la mobilité reste
    // celle du calque.
    final forward = spot.vertex < end;
    final points = [for (final p in drawn.points) projector.toLatLng(p)];
    final sources = [
      for (final s in drawn.sources) StoredSpan(s.startIndex, s.value),
    ];

    _apply(released.cleared());
    _after(
      () => _recording(
        () => _splicing(
          start.planId,
          edgeId,
          from: forward ? spot.vertex : end,
          to: forward ? end : spot.vertex,
          points: forward ? points : points.reversed.toList(),
          sources: forward ? sources : [StoredSpan(0, sources.last.value)],
        ),
      ),
    );
  }

  // --- L'outil Lignes ------------------------------------------------------

  /// Tire une ligne droite, ou une multiligne : un calque neuf, qui part de
  /// [from] puis passe par les jointures [joints], et s'arrête en [end] s'il
  /// est donné. Le calque d'où il part ne change pas. Un pas de l'historique.
  void drawLine({
    required WorldOffset from,
    required List<WorldOffset> joints,
    WorldOffset? end,
  }) {
    final mobility = state.mobility;
    final points = [
      for (final p in joints) projector.toLatLng(p),
      if (end != null) projector.toLatLng(end),
    ];
    if (points.isEmpty) return;
    final start = projector.toLatLng(from);
    _after(
      () => _recording(() async {
        await plansRepo.save(
          owner,
          StoredSketch.singleEdge(
            id: await _freePlanId(),
            points: points,
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: [StoredSpan(0, mobility)],
            startPoint: start,
            updatedAt: DateTime.now(),
          ),
        );
        plansChanged();
      }),
    );
  }

  // --- L'outil ligne -------------------------------------------------------
  //
  // Une ligne posée par ses deux bouts, puis reprise : chaque point déplacé,
  // ajouté ou retiré est un pas de l'historique. Le calque est désigné par
  // son id, choisi par l'outil.

  /// Fait de [a] et [b] le calque ligne [id], dans la mobilité du crayon.
  void startLine(Id<StoredSketch> id, WorldOffset a, WorldOffset b) {
    final mobility = state.mobility;
    final points = [projector.toLatLng(a), projector.toLatLng(b)];
    _after(
      () => _recording(() async {
        await plansRepo.save(owner, _line(id, points, mobility));
        plansChanged();
      }),
    );
  }

  /// Déplace le point [index] de la ligne [id] en [point].
  void moveLinePoint(Id<StoredSketch> id, int index, WorldOffset point) {
    final at = projector.toLatLng(point);
    _reshapeLine(id, (line) => [...line]..[index] = at);
  }

  /// Ajoute un point en [point] à la ligne [id] : il devient son point
  /// [index], entre ceux qui l'encadraient.
  void insertLinePoint(Id<StoredSketch> id, int index, WorldOffset point) {
    final at = projector.toLatLng(point);
    _reshapeLine(id, (line) => [...line]..insert(index, at));
  }

  /// Retire le point [index] de la ligne [id]. Avec moins de deux points,
  /// ce n'est plus une ligne : le calque disparaît.
  void removeLinePoint(Id<StoredSketch> id, int index) =>
      _reshapeLine(id, (line) => [...line]..removeAt(index));

  /// Le bout [index] de la ligne [id] est lâché sur le bout [ontoIndex] de
  /// la ligne [onto]. De même mobilité, elles n'en font plus qu'une, qui
  /// garde l'id et le titre de [id] ; sinon le bout se pose seulement sur
  /// l'autre. Un pas de l'historique.
  void joinLines(
    Id<StoredSketch> id,
    int index,
    Id<StoredSketch> onto,
    int ontoIndex,
  ) => _after(
    () => _recording(() async {
      final plans = await plansRepo.load(owner);
      final plan = _planOf(plans, id);
      final other = _planOf(plans, onto);
      if (plan == null || other == null || id == onto) return;
      if (plan.edges.length != 1 || other.edges.length != 1) return;
      final line = plan.line;
      final otherLine = other.line;
      if (index != 0 && index != line.length - 1) return;
      if (ontoIndex != 0 && ontoIndex != otherLine.length - 1) return;
      final at = otherLine[ontoIndex];

      if (plan.mobility != other.mobility) {
        await plansRepo.save(
          owner,
          _line(id, [...line]..[index] = at, plan.mobility, title: plan.title),
        );
        plansChanged();
        return;
      }
      // Le bout lâché finit la ligne, et l'autre ligne part du bout touché.
      final head = index == 0 ? line.reversed.toList() : line;
      final tail = ontoIndex == 0 ? otherLine : otherLine.reversed.toList();
      final joined = [...head.sublist(0, head.length - 1), ...tail];
      await plansRepo.save(
        owner,
        _line(id, joined, plan.mobility, title: plan.title),
      );
      await plansRepo.remove(owner, onto);
      plansChanged();
    }),
  );

  void _reshapeLine(
    Id<StoredSketch> id,
    List<LatLng> Function(List<LatLng> line) change,
  ) => _after(
    () => _recording(() async {
      final plan = _planOf(await plansRepo.load(owner), id);
      if (plan == null || plan.edges.length != 1) return;
      final line = plan.line;
      final List<LatLng> changed;
      try {
        changed = change(line);
      } on RangeError {
        return;
      }
      if (changed.length < 2) {
        await plansRepo.remove(owner, id);
      } else {
        await plansRepo.save(
          owner,
          _line(id, changed, plan.mobility, title: plan.title),
        );
      }
      plansChanged();
    }),
  );

  StoredSketch _line(
    Id<StoredSketch> id,
    List<LatLng> points,
    MobilityType mobility, {
    String? title,
  }) => StoredSketch.singleEdge(
    id: id,
    startPoint: points.first,
    points: points.sublist(1),
    sources: const [StoredSpan(0, GeometrySource.lined)],
    mobilities: [StoredSpan(0, mobility)],
    updatedAt: DateTime.now(),
    title: title,
  );

  /// Calcule l'itinéraire qui passe par [points], dans la mobilité du crayon,
  /// et en fait un calque neuf. Un pas de l'historique, comme [drawLine].
  ///
  /// Rend la raison si le routeur a échoué (le calque garde alors [points]
  /// tels quels), ou l'erreur de l'écriture.
  Future<RoutingFailure?> computeLine(List<LatLng> points) {
    final mobility = state.mobility;
    final computed = Completer<RoutingFailure?>();
    _after(
      () => _recording(() async {
        try {
          computed.complete(
            await plansRepo.compute(
              owner,
              planId: await _freePlanId(),
              points: points,
              mobility: mobility,
            ),
          );
          plansChanged();
        } on Object catch (e, stack) {
          computed.completeError(e, stack);
        }
      }),
    );
    return computed.future;
  }

  /// Remplace la portion en cours par le tracé recalé sur les voies.
  void snap(List<SketchSection> sections) =>
      _apply(state.snapped(sections), keeps: true);

  /// Dit où le tracé est désormais gardé. Vient de l'écriture elle-même.
  void targetedAt(SketchTarget at) => _apply(state.targetedAt(at));

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  void fail(Failure failure) => _apply(state.failing(failure));

  /// Choisit la mobilité des gestes à venir.
  ///
  /// Un calque n'a qu'une mobilité : changer de mobilité au milieu d'un
  /// tracé déjà gardé le ferme, et la suite part dans un calque neuf,
  /// accroché à son bout. On reprend le dessin là où on l'avait laissé.
  void chooseMobility(MobilityType type) {
    final draft = state.draft;
    if (draft == null || !draft.hasSegment || draft.lastRun.mobility == type) {
      _apply(state.choosing(type));
      return;
    }
    // Après les écritures en cours : la cible du tracé en vient.
    _after(() async {
      final at = state.draft?.target;
      final end = at == null
          ? null
          : planAnchorAt(planId: at.planId, edgeId: at.edgeId, position: 1e9);
      _apply(
        end == null
            ? state.choosing(type)
            : state.cleared().startedAt(end).choosing(type),
      );
    });
  }

  /// Sème [type] comme mobilité du crayon, à défaut de choix déjà fait.
  void seedMobility(MobilityType? type) => _apply(state.seeded(type));

  /// Laisse le tracé sur l'appareil et le retire de la mémoire : on quitte
  /// l'outil, la carte le reprendra de là.
  void forgetInMemory() {
    if (state.draft != null) state = state.cleared();
  }

  // --- Les pins et les arêtes désignées -------------------------------------

  /// Supprime le calque [planId] en entier. Un pas de l'historique.
  void dropPlan(Id<StoredSketch> planId) {
    if (state.target?.planId == planId) _apply(state.cleared());
    _after(
      () => _recording(() async {
        await plansRepo.remove(owner, planId);
        plansChanged();
      }),
    );
  }

  /// Supprime les calques [planIds] en entier, en un seul pas de
  /// l'historique. [along] : ce que la même suppression a changé aux calques
  /// (`LayerEditor.takeBranches`), rangé dans ce pas.
  void dropPlans(List<Id<StoredSketch>> planIds, {LayerChange? along}) {
    if (planIds.isEmpty) return;
    if (planIds.contains(state.target?.planId)) _apply(state.cleared());
    _after(
      () => _recording(along: along, () async {
        for (final id in planIds) {
          await plansRepo.remove(owner, id);
        }
        plansChanged();
      }),
    );
  }

  /// Fond les calques [planIds] en un seul : le premier les reçoit tous, de
  /// proche en proche, chacun au bout de ce qui est déjà fondu ; les autres
  /// disparaissent. Un seul pas de l'historique. Faux si l'un d'eux ne
  /// touche pas les autres bout à bout, ou n'a pas leur mobilité ; rien n'a
  /// alors changé.
  bool mergeAll(List<Id<StoredSketch>> planIds) {
    if (planIds.length < 2) return false;
    if (mergedAll(_plansIn(keptPlans, planIds)) == null) return false;
    if (planIds.skip(1).contains(state.target?.planId)) {
      _apply(state.cleared());
    }
    _after(
      () => _recording(() async {
        final merged = mergedAll(
          _plansIn(await plansRepo.load(owner), planIds),
        );
        if (merged == null) return;
        await plansRepo.save(owner, merged);
        for (final id in planIds.skip(1)) {
          await plansRepo.remove(owner, id);
        }
        plansChanged();
      }),
    );
    return true;
  }

  /// Les calques [planIds] de [plans], dans cet ordre ; null s'il en manque.
  List<StoredSketch>? _plansIn(
    List<StoredSketch> plans,
    List<Id<StoredSketch>> planIds,
  ) {
    final byId = {for (final p in plans) p.id: p};
    final found = [for (final id in planIds) ?byId[id]];
    return found.length == planIds.length ? found : null;
  }

  /// Fond le calque [source] dans [target] : leurs lignes bout à bout dans
  /// [target], et [source] disparaît. Un seul pas de l'historique : Annuler
  /// rend les deux calques. Faux s'ils ne se touchent pas bout à bout ou
  /// n'ont pas la même mobilité ; rien n'a alors changé.
  bool mergeInto(Id<StoredSketch> source, Id<StoredSketch> target) {
    StoredSketch? find(Id<StoredSketch> id) =>
        keptPlans.where((p) => p.id == id).firstOrNull;
    final from = find(source);
    final into = find(target);
    if (from == null || into == null || source == target) return false;
    if (mergedInto(into, from) == null) return false;
    if (state.target?.planId == source) _apply(state.cleared());
    _after(
      () => _recording(() async {
        final plans = await plansRepo.load(owner);
        final now = {for (final p in plans) p.id: p};
        final merged = switch ((now[target], now[source])) {
          (final t?, final s?) => mergedInto(t, s),
          _ => null,
        };
        if (merged == null) return;
        await plansRepo.save(owner, merged);
        await plansRepo.remove(owner, source);
        plansChanged();
      }),
    );
    return true;
  }

  // --- La gomme ------------------------------------------------------------

  /// Le doigt de la gomme passe par [points], dans l'ordre : ce qui est à
  /// moins de [radius] de son chemin s'efface, à l'écran seulement.
  ///
  /// Le premier point d'un geste le commence, sur les plans tels que la
  /// carte les montre.
  void rubThrough(List<WorldOffset> points, {required double radius}) {
    final current = state.rub;
    var rub = current != null && current.last != null
        ? current
        : PlanRub.over(current?.shown ?? keptPlans, projector.toWorld);
    for (final p in points) {
      rub = rub.rubbedTo(p, radius: radius);
    }
    _apply(state.rubbing(rub));
  }

  /// Le doigt de la gomme se lève : ce qu'il a effacé va sur l'appareil, et
  /// devient un pas de l'historique.
  void endRub() {
    final rub = state.rub;
    if (rub == null || rub.last == null) return;
    _apply(state.rubbing(rub.lifted()));
    if (!rub.changed) return;
    _after(() async {
      final step = PlanStep.between(rub.before, rub.shown);
      await _put(step, back: false);
      history.recordPlans(step);
      _apply(state.withSeams(seamsBetween(rub.before, rub.shown)));
      plansChanged();
    });
  }

  /// Remplace des segments laissés par la gomme ([PlanStore.seams]) par leur
  /// recalage sur les voies : [matched] donne, pour chacun, les points à
  /// poser entre ses deux bouts. Un seul pas de l'historique.
  ///
  /// Les segments d'une même arête se recousent du dernier au premier : les
  /// sommets d'avant ne bougent pas.
  void snapSeams(List<(RubSeam, List<LatLng>)> matched) {
    final todo = [
      for (final (seam, points) in matched)
        if (points.isNotEmpty) (seam, points),
    ]..sort((a, b) => b.$1.vertex.compareTo(a.$1.vertex));
    if (todo.isEmpty) return;
    _apply(state.withSeams(const []));
    _after(
      () => _recording(() async {
        final plans = {for (final p in await plansRepo.load(owner)) p.id: p};
        final touched = <Id<StoredSketch>>{};
        for (final (seam, points) in todo) {
          final plan = plans[seam.planId];
          final edge = plan?.edges
              .where((e) => e.id == seam.edgeId)
              .firstOrNull;
          if (plan == null || edge == null) continue;
          if (seam.vertex + 1 > edge.pointCount - 1) continue;
          plans[plan.id] = plan.withSplicedEdge(
            edge,
            from: seam.vertex,
            to: seam.vertex + 1,
            points: points,
            sources: const [StoredSpan(0, GeometrySource.matched)],
            mobilities: [StoredSpan(0, seam.mobility)],
          );
          touched.add(plan.id);
        }
        for (final id in touched) {
          await plansRepo.save(owner, plans[id]!);
        }
        if (touched.isNotEmpty) plansChanged();
      }),
    );
  }

  /// Le système a repris le doigt : rien de ce coup de gomme ne reste.
  void cancelRub() {
    final rub = state.rub;
    if (rub == null || rub.last == null) return;
    _apply(state.rubbing(PlanRub.over(rub.before, projector.toWorld)));
  }

  /// On quitte la gomme : la carte montre de nouveau le disque.
  void forgetRub() => _apply(state.rubbing(null));

  // --- Les plans gardés ----------------------------------------------------

  /// Le tracé de l'arête [edgeId], prêt à être adopté. Null si elle n'est
  /// plus là.
  ///
  /// Il repart du premier bout de la ligne.
  Future<SketchDraft?> loadSketch(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId,
  ) async {
    final (plan, edge) = _edgeOf(await plansRepo.load(owner), (
      planId: planId,
      edgeId: edgeId,
    ));
    if (plan == null || edge == null) return null;
    return plan.draftOf(edge, projector: projector);
  }

  /// Le sommet de l'arête [edgeId] le plus proche de [position] sur sa
  /// polyligne, prêt à ancrer une branche. Null si l'arête n'est plus là.
  ///
  /// Un sommet, et non le point exact du doigt : les deux pistes d'une arête
  /// sont indexés par sommet, et fourcher entre deux obligerait à les
  /// ré-interpoler.
  ///
  /// Lu dans le tour du geste, donc sur les plans déjà lus ([keptPlans]).
  PlanSketchAnchor? planAnchorAt({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) {
    final (plan, edge) = _edgeOf(keptPlans, (planId: planId, edgeId: edgeId));
    if (plan == null || edge == null) return null;

    final line = plan.lineOf(edge);
    final vertex = position.round().clamp(0, line.length - 1);
    return PlanSketchAnchor(
      planId: planId,
      spot: PlanVertexSpot(edgeId: edgeId, vertex: vertex),
      point: projector.toWorld(line[vertex]),
    );
  }

  /// La route a avancé sur un plan, ou reculé dans un : le serveur a écrit
  /// les plans avec elle, ceux d'ici sont à relire.
  void routeMovedPlans() {
    plansRepo.forget(owner);
    _changedElsewhere();
  }

  // --- Poser l'état, puis écrire -------------------------------------------

  /// Une intention qui n'a rien changé rend l'état tel quel : il n'y a alors
  /// ni rendu à refaire, ni rien à écrire.
  void _apply(PlanStore next, {bool keeps = false}) {
    if (next == state) return;
    // Un tracé qui ne part plus de la même ancre est un autre tracé.
    if (!identical(next.draft?.startAnchor, state.draft?.startAnchor)) {
      _chain = Object();
    }
    state = next;
    if (keeps) _keep();
  }

  /// Les écritures en cours, dans la file de l'historique. L'édition ne les
  /// attend pas — c'est tout l'intérêt —, mais un test, lui, doit pouvoir.
  Future<void> get writes => history.settled;

  /// Les traits d'un même tracé : ceux qui partent de la même ancre, entre
  /// deux [start] ou [adopt].
  ///
  /// Un trait levé avant que l'écriture du précédent ait abouti ne sait pas
  /// encore quelle arête elle a choisie : il la retrouve par sa chaîne, au
  /// lieu de créer un calque de plus.
  Object _chain = Object();

  /// L'arête que la dernière écriture de chaque chaîne a choisie.
  final _chainTargets = Expando<SketchTarget>();

  /// Garde le tracé tel qu'il est maintenant. L'écriture part après les
  /// autres : si elle relisait l'état à ce moment-là, deux traits rapprochés
  /// n'en feraient qu'un, et Annuler les déferait ensemble.
  void _keep() {
    final draft = state.draft;
    final chain = _chain;
    _after(() => _recording(() => _write(draft, chain)));
  }

  /// Les plans ont changé hors du crayon et de la gomme : ce qui les lit doit
  /// les relire, et l'historique ne peut plus y revenir.
  void _changedElsewhere() {
    plansChanged();
    history.forget();
  }

  /// Fait [write], et en retient un pas de l'historique s'il a changé
  /// quelque chose sur l'appareil.
  Future<void> _recording(
    Future<void> Function() write, {
    LayerChange? along,
  }) async {
    final before = await plansRepo.load(owner);
    await write();
    final after = await plansRepo.load(owner);
    final step = PlanStep.between(before, after).along(along);
    if (step.isEmpty) return;
    _record(step);
  }

  /// Retient [step]. Les coutures de la gomme ne valent plus : les plans ont
  /// changé.
  void _record(PlanStep step) {
    history.recordPlans(step);
    if (state.seams.isNotEmpty) _apply(state.withSeams(const []));
  }

  /// Remet [step] sur l'appareil (ou le défait), puis reprend le tracé en
  /// mémoire là où cette photo le laisse. C'est ce qu'Annuler et Rétablir
  /// font d'un pas du crayon ou de la gomme (voir `TripHistory`).
  Future<void> replayPlan(PlanStep step, {required bool back}) async {
    await _put(step, back: back);
    final plans = await plansRepo.load(owner);
    _apply(state.resumed(_resumedOn(plans)));
    plansChanged();
  }

  /// Le tracé en mémoire, tel que [plans] le gardent : relu de son arête,
  /// ou repartant de son ancre si elle n'y est plus.
  ///
  /// Repartant de son ancre, il garde sa cible : Rétablir la retrouvera. Le
  /// trait suivant, lui, l'écrira dans un plan neuf (voir [writeSketch]).
  SketchDraft? _resumedOn(List<StoredSketch> plans) {
    final draft = state.draft;
    final at = draft?.target;
    if (draft == null || at == null) return draft;
    final (plan, edge) = _edgeOf(plans, at);
    if (plan == null || edge == null) {
      return SketchDraft(
        startAnchor: draft.startAnchor,
        opensAtAnchor: draft.opensAtAnchor,
      ).targetedAt(at);
    }
    return plan.draftOf(edge, projector: projector);
  }

  /// Remet sur l'appareil les plans que [step] a touchés, tels qu'il les a
  /// trouvés ([back]) ou laissés. Les autres ne sont pas réécrits.
  Future<void> _put(PlanStep step, {required bool back}) async {
    for (final change in step.changes) {
      final plan = change.side(back: back);
      if (plan == null) {
        await plansRepo.remove(owner, change.side(back: !back)!.id);
      } else {
        await plansRepo.save(owner, plan);
      }
    }
  }

  void _forget(SketchTarget? at, Object chain) => _after(() async {
    final target = at ?? _chainTargets[chain];
    if (target != null) await _forgetting(target);
  });

  /// Les écritures se suivent, dans la file de l'historique : deux gestes
  /// rapprochés ne doivent pas se croiser, sans quoi la géométrie la plus
  /// ancienne peut arriver la dernière.
  void _after(Future<void> Function() work) => history.after(work);

  /// L'historique est oublié après coup aussi : un geste encore en cours
  /// d'écriture quand on a effacé y aurait laissé son pas.
  Future<void> _forgetting(SketchTarget at) async {
    await _dropping(at);
    _changedElsewhere();
  }

  /// Retire le calque : sa ligne est sa seule arête.
  Future<void> _dropping(SketchTarget at) async {
    try {
      final (plan, edge) = _edgeOf(await plansRepo.load(owner), at);
      if (plan == null || edge == null) return;
      await plansRepo.remove(owner, plan.id);
    } on Object catch (e, stack) {
      reportFailure('Tracé non supprimé', e, stack);
    }
  }

  Future<void> _write(SketchDraft? draft, Object chain) async {
    final target = draft?.target ?? _chainTargets[chain];
    // Un tracé sans segment n'est pas un plan : ce qui était gardé est oublié.
    if (draft == null || !draft.hasSegment) {
      final at = target;
      if (at != null) {
        await _dropping(at);
        plansChanged();
      }
      return;
    }

    // Le service décide seul entre calque neuf et réécriture de l'arête : ici on ne fait que traduire ce que le tracé a en mémoire.
    final written = writeSketch(
      plans: await plansRepo.load(owner),
      newPlanId: await _freePlanId(),
      write: SketchWrite(
        origin: _originOf(draft.startAnchor),
        points: [for (final p in draft.points) projector.toLatLng(p)],
        sources: [
          for (final s in draft.sources) StoredSpan(s.startIndex, s.value),
        ],
        // Les vraies portions du tracé : chacune garde la mobilité dans
        // laquelle elle a été dessinée.
        mobilities: [
          for (final s in draft.mobilities) StoredSpan(s.startIndex, s.value),
        ],
        opensAtAnchor: draft.opensAtAnchor,
        target: target,
      ),
    );

    await plansRepo.save(owner, written.plan);
    plansChanged();

    // Le tracé retient l'arête que l'écriture a choisie : le geste suivant la
    // retrouve au lieu d'en créer une autre. Un autre tracé, ouvert depuis,
    // n'a rien à en savoir.
    _chainTargets[chain] = written.at;
    if (identical(chain, _chain)) _apply(state.targetedAt(written.at));
  }

  /// Remplace, dans l'arête telle que le disque la garde, la portion qui va
  /// du sommet [from] au sommet [to] par [points], dans la mobilité du
  /// calque.
  Future<void> _splicing(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId, {
    required int from,
    required int to,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
  }) async {
    final (plan, edge) = _edgeOf(await plansRepo.load(owner), (
      planId: planId,
      edgeId: edgeId,
    ));
    if (plan == null || edge == null) return;
    await plansRepo.save(
      owner,
      plan.withSplicedEdge(
        edge,
        from: from,
        to: to,
        points: points,
        sources: sources,
        mobilities: [StoredSpan(0, plan.mobility)],
      ),
    );
    plansChanged();
  }

  /// L'ancre du tracé telle que le modèle la comprend.
  SketchOrigin _originOf(SketchAnchor anchor) {
    final point = projector.toLatLng(anchor.point);
    return switch (anchor) {
      PlanSketchAnchor(:final planId, spot: PlanNodeSpot(:final nodeId)) =>
        NodeOrigin(planId: planId, nodeId: nodeId, point: point),
      _ => PointOrigin(point: point),
    };
  }

  /// Un id qu'aucun plan gardé n'occupe.
  ///
  /// Le premier tracé d'un voyage prend le nom simple ; les suivants se
  /// distinguent par l'instant de leur création, sans compteur à tenir.
  Future<Id<StoredSketch>> _freePlanId() async {
    final base = 'sketch-$owner';
    final taken = {for (final p in await plansRepo.load(owner)) p.id.value};
    return Id<StoredSketch>(
      taken.contains(base)
          ? '$base-${DateTime.now().microsecondsSinceEpoch}'
          : base,
    );
  }

  /// Les mêmes plans, au moment de leur écriture près.
  StoredSketch? _planOf(List<StoredSketch> plans, Id<StoredSketch> planId) =>
      plans.where((p) => p.id == planId).firstOrNull;

  /// Le plan et l'arête que [at] désigne, s'ils sont toujours là.
  (StoredSketch?, StoredEdge?) _edgeOf(
    List<StoredSketch> plans,
    SketchTarget at,
  ) {
    final plan = _planOf(plans, at.planId);
    final edge = plan?.edges.where((e) => e.id == at.edgeId).firstOrNull;
    return (plan, edge);
  }

  /// Signale un échec d'écriture locale. Sans lui, il serait invisible : rien
  /// n'attend ces écritures, et elles ne rendent pas d'erreur.
  void reportFailure(String what, Object error, StackTrace stack);
}
