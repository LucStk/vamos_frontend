import 'dart:convert';

import 'package:latlong2/latlong.dart';

import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/route/application/sketch_projector.dart';
import 'package:trip_application/src/route/application/stored_sketches_repository.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/route.dart';
import 'package:trip_application/src/route/domain/route_points.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/sketch/plan_history.dart';
import 'package:trip_application/src/route/sketch/plan_restore.dart';
import 'package:trip_application/src/route/sketch/plan_rub.dart';
import 'package:trip_application/src/route/sketch/plan_store.dart';
import 'package:trip_application/src/route/sketch/sketch_action.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_draft.dart';
import 'package:trip_application/src/route/sketch/sketch_write.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';
import 'package:trip_application/src/trip/domain/trip.dart';

/// L'édition des plans d'un voyage : le tracé en cours, et ceux qui sont
/// gardés.
///
/// Comme [RouteEditor] et `WaypointEditor` : un mixin qui fait avancer un état
/// ([PlanStore]) et écrit à côté, que l'application monte sur un provider en
/// lui fournissant ses dépendances. Il ne passe pas par la file de mutations :
/// les plans ne sont pas la route, et leur dépôt ordonne ses écritures.
///
/// Les gestes lui parlent par intentions — `release`, `erase`, `undo` — et non
/// en lui passant un tracé : lui seul sait ce qu'il tient, et lui seul décide
/// ce qui mérite le disque. C'est aussi pourquoi ses intentions sont
/// synchrones et ne rendent rien : un trait doit suivre le doigt pendant qu'un
/// itinéraire se calcule.
mixin PlanEditor implements StateWriter<PlanStore> {
  TripId get tripId;

  /// Les plans gardés.
  StoredSketchesRepository get plansRepo;

  /// Le pont entre les latitudes du disque et les offsets de la scène.
  SketchProjector get projector;

  /// Les plans gardés, tels qu'ils ont déjà été lus. Vides tant que la lecture
  /// n'a pas abouti : ce qui s'en sert se décide dans le tour du geste, et ne
  /// peut pas l'attendre.
  List<StoredSketch> get keptPlans;

  /// La route telle qu'elle est : un plan s'accroche à elle, et c'est elle qui
  /// dit où sont ses ancres d'extrémité.
  RouteFields? get route;

  /// L'appareil a changé : ce qui lit les plans gardés doit les relire.
  void plansChanged();

  /// Pose le pin [pin] en [to], ici et au serveur : Annuler et Rétablir
  /// rejouent ainsi les déplacements de pins.
  Future<void> movePin(PinId pin, LatLng to);

  // --- Ce que les gestes veulent dire -------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant.
  void start(SketchAnchor anchor, {bool opensAtAnchor = false}) {
    _onSource = null;
    _apply(state.startedAt(anchor, opensAtAnchor: opensAtAnchor));
  }

  /// Le tracé devient [draft] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  void adopt(SketchDraft draft) => _apply(state.adopted(draft));

  /// Oublie le tracé, sur l'appareil comme en mémoire.
  ///
  /// L'historique est oublié : on efface aussi quand le tracé vient de
  /// devenir de la route, et revenir à une photo d'avant le doublerait.
  void clear() {
    _onSource = null;
    final at = state.target;
    _apply(state.cleared().forgettingHistory());
    // Le seul moment où l'on peut encore oublier ce qui était gardé : après,
    // plus personne ne sait où il était.
    if (at != null) _forget(at);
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
  void continuePlan({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
  }) {
    final current = route;
    if (current == null) return;
    final (plan, edge) = _edgeOf(keptPlans, (planId: planId, edgeId: edgeId));
    if (plan == null || edge == null) return;
    adopt(plan.draftOf(edge, projector: projector, route: current));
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
  /// Parti d'une autre arête du même plan, le trait la rejoint ici : c'est un
  /// détour, qui remplace lui aussi le tracé entre ses deux bouts quand rien
  /// n'en part ([StoredSketch.withDetour]).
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
        (planId != null && planId != start.planId)) {
      return release();
    }
    if (spot.edgeId != edgeId) {
      return _detour(released, start.planId, spot.edgeId, edgeId, position);
    }
    final end = position.round().clamp(0, edge.pointCount - 1);
    if (end == spot.vertex) return release();
    _onSource = null;

    // Dessiné à rebours de l'arête : on retourne le trait, l'arête garde son
    // sens. Un seul geste, donc une seule mobilité et une seule provenance.
    final forward = spot.vertex < end;
    final points = [for (final p in drawn.points) projector.toLatLng(p)];
    final sources = [
      for (final s in drawn.sources) StoredSpan(s.startIndex, s.value),
    ];
    final mobilities = [
      for (final s in drawn.mobilities) StoredSpan(s.startIndex, s.value),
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
          mobilities: forward
              ? mobilities
              : [StoredSpan(0, mobilities.last.value)],
        ),
      ),
    );
  }

  /// Le trait parti de l'arête [fromEdge] s'est levé sur [toEdge], une autre
  /// arête du même plan : ce qu'il a dessiné depuis qu'il a quitté la
  /// première les relie.
  void _detour(
    PlanStore released,
    Id<StoredSketch> planId,
    Id<StoredEdge> fromEdge,
    Id<StoredEdge> toEdge,
    double position,
  ) {
    final on = _onSource;
    final drawn = released.draft!;
    if (on == null || !on.left || on.count >= drawn.points.length) {
      return release();
    }
    _onSource = null;
    final points = [
      for (final p in drawn.points.sublist(on.count)) projector.toLatLng(p),
    ];
    final mobility = drawn.mobilities.last.value;

    _apply(released.cleared());
    _after(
      () => _recording(() async {
        final plans = await plansRepo.load(tripId);
        final (plan, from) = _edgeOf(plans, (planId: planId, edgeId: fromEdge));
        final (_, to) = _edgeOf(plans, (planId: planId, edgeId: toEdge));
        if (plan == null || from == null || to == null) return;
        await plansRepo.save(
          tripId,
          plan.withDetour(
            from: from,
            fromVertex: on.position.round().clamp(0, from.pointCount - 1),
            to: to.id,
            toVertex: position.round().clamp(0, to.pointCount - 1),
            points: points,
            mobility: mobility,
          ),
        );
        plansChanged();
      }),
    );
  }

  // --- L'outil Lignes ------------------------------------------------------

  /// Tire une ligne droite, ou une multiligne : un calque neuf, qui part de
  /// [from] sur le calque [planId] et y tient, puis passe par les jointures
  /// [joints]. Avec [end], il s'arrête sur ce point d'un calque et y tient
  /// aussi ; sinon la dernière jointure est un bout libre. Le calque d'où il
  /// part ne change pas. Un pas de l'historique.
  void drawLine({
    required Id<StoredSketch> planId,
    required WorldOffset from,
    required List<WorldOffset> joints,
    ({Id<StoredSketch> planId, WorldOffset point})? end,
  }) {
    final mobility = state.mobility;
    final points = [
      for (final p in joints) projector.toLatLng(p),
      if (end != null) projector.toLatLng(end.point),
    ];
    if (points.isEmpty) return;
    final start = projector.toLatLng(from);
    _after(
      () => _recording(() async {
        await plansRepo.save(
          tripId,
          StoredSketch.singleEdge(
            id: await _freePlanId(),
            points: points,
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: [StoredSpan(0, mobility)],
            start: null,
            startOn: planId,
            startPoint: start,
            endOn: end?.planId,
            updatedAt: DateTime.now(),
          ),
        );
        plansChanged();
      }),
    );
  }

  /// Défait le dernier geste du crayon ou de la gomme. Après les écritures en
  /// cours : c'est sur ce qu'elles laissent qu'il revient.
  void undo() => _after(() => _travel(back: true));

  /// Refait le dernier geste défait.
  void redo() => _after(() => _travel(back: false));

  /// Oublie ce qu'on pouvait annuler. On quitte l'édition, ou les plans ont
  /// changé par un autre chemin.
  void forgetHistory() => _apply(state.forgettingHistory());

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
          : planAnchorAt(
              planId: at.planId,
              edgeId: at.edgeId,
              position: 1e9,
            );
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

  /// Le pin [pin] a été déplacé de [from] à [to] : un pas de l'historique,
  /// après les écritures en cours.
  void recordPinMove(PinId pin, {required LatLng from, required LatLng to}) {
    if (from == to) return;
    _after(() async {
      _apply(state.recorded(PinMoveStep(pin: pin, from: from, to: to)));
    });
  }

  /// Supprime l'arête désignée [edgeId] : celle qu'on a touchée sur la carte,
  /// pas forcément celle du tracé en cours. Un pas de l'historique.
  ///
  /// L'arête seule, et non tout son plan : une branche se supprime sans
  /// emporter son hôte (voir [StoredSketch.withoutEdge]).
  void dropEdge(Id<StoredSketch> planId, Id<StoredEdge> edgeId) {
    final at = (planId: planId, edgeId: edgeId);
    if (state.target == at) _apply(state.cleared());
    _after(
      () => _recording(() async {
        await _dropping(at);
        plansChanged();
      }),
    );
  }

  /// Supprime le calque [planId] en entier. Un pas de l'historique.
  void dropPlan(Id<StoredSketch> planId) {
    if (state.target?.planId == planId) _apply(state.cleared());
    _after(
      () => _recording(() async {
        await plansRepo.remove(tripId, planId);
        plansChanged();
      }),
    );
  }

  /// Fond le calque [planId] dans celui auquel il tient à ses deux bouts
  /// ([StoredSketch.mergesInto]) : il y remplace la portion entre ses deux
  /// points d'attache, puis disparaît. Un pas de l'historique.
  void mergeLayer(Id<StoredSketch> planId) {
    final current = route;
    if (current == null) return;
    final into = _planOf(keptPlans, planId)?.mergesInto;
    final target = state.target?.planId;
    if (target == planId || (target != null && target == into)) {
      _apply(state.cleared());
    }
    _after(
      () => _recording(() async {
        final plans = await plansRepo.load(tripId);
        final layer = _planOf(plans, planId);
        final hostId = layer?.mergesInto;
        final host = hostId == null ? null : _planOf(plans, hostId);
        if (layer == null || host == null) return;
        await plansRepo.save(
          tripId,
          host.mergedWith(layer, onRoute: (a) => routePointOf(a, current)),
        );
        await plansRepo.remove(tripId, planId);
        plansChanged();
      }),
    );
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
      await _replace(rub.shown);
      _apply(
        state
            .recorded(PlanStep(before: rub.before, after: rub.shown))
            .withSeams(seamsBetween(rub.before, rub.shown)),
      );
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
        final plans = {for (final p in await plansRepo.load(tripId)) p.id: p};
        final touched = <Id<StoredSketch>>{};
        for (final (seam, points) in todo) {
          final plan = plans[seam.planId];
          final edge = plan?.edges.where((e) => e.id == seam.edgeId).firstOrNull;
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
          await plansRepo.save(tripId, plans[id]!);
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
  /// Une branche se reprend comme les autres : son ancre désigne alors le
  /// nœud du plan où elle est accrochée.
  Future<SketchDraft?> loadSketch(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId,
  ) async {
    final current = route;
    if (current == null) return null;

    final (plan, edge) = _edgeOf(
      await plansRepo.load(tripId),
      (planId: planId, edgeId: edgeId),
    );
    if (plan == null || edge == null) return null;
    return plan.draftOf(edge, projector: projector, route: current);
  }

  /// Le sommet de l'arête [edgeId] le plus proche de [position] sur sa
  /// polyligne, prêt à ancrer une branche. Null si l'arête n'est plus là.
  ///
  /// Un sommet, et non le point exact du doigt : les deux pistes d'une arête
  /// sont indexés par sommet, et fourcher entre deux obligerait à les
  /// ré-interpoler. C'est la même règle que la frontière route / tracé.
  ///
  /// Lu dans le tour du geste, donc sur les plans déjà lus ([keptPlans]).
  PlanSketchAnchor? planAnchorAt({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) {
    final current = route;
    if (current == null) return null;

    final (plan, edge) = _edgeOf(keptPlans, (planId: planId, edgeId: edgeId));
    if (plan == null || edge == null) return null;

    final line = plan.lineOf(edge, onRoute: (a) => routePointOf(a, current));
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
    plansRepo.forget(tripId);
    _changedElsewhere();
  }

  // --- Poser l'état, puis écrire -------------------------------------------

  /// Une intention qui n'a rien changé rend l'état tel quel : il n'y a alors
  /// ni rendu à refaire, ni rien à écrire.
  void _apply(PlanStore next, {bool keeps = false}) {
    if (next == state) return;
    state = next;
    if (keeps) _keep();
  }

  /// Les écritures se suivent : deux gestes rapprochés ne doivent pas se
  /// croiser, sans quoi la géométrie la plus ancienne peut arriver la
  /// dernière.
  Future<void> _writes = Future.value();

  /// Les écritures en cours. L'édition ne les attend pas — c'est tout
  /// l'intérêt —, mais un test, lui, doit pouvoir.
  Future<void> get writes => _writes;

  void _keep() => _after(() => _recording(_write));

  /// Les plans ont changé hors du crayon et de la gomme : ce qui les lit doit
  /// les relire, et l'historique ne peut plus y revenir.
  void _changedElsewhere() {
    plansChanged();
    forgetHistory();
  }

  /// Fait [write], et en retient un pas de l'historique s'il a changé
  /// quelque chose sur l'appareil.
  Future<void> _recording(Future<void> Function() write) async {
    final before = await plansRepo.load(tripId);
    await write();
    final after = await plansRepo.load(tripId);
    if (_sameContent(before, after)) return;
    _apply(state.recorded(PlanStep(before: before, after: after)));
  }

  /// Remet [step] sur l'appareil (ou le défait), puis reprend le tracé en
  /// mémoire là où cette photo le laisse.
  Future<void> _travel({required bool back}) async {
    final history = state.history;
    final step = back ? history.toUndo : history.toRedo;
    if (step == null) return;
    final next = back ? history.undone() : history.redone();
    switch (step) {
      case PlanStep():
        final plans = back ? step.before : step.after;
        await _replace(plans);
        _apply(state.travelled(next, resumed: _resumedOn(plans)));
        plansChanged();
      case PinMoveStep(:final pin, :final from, :final to):
        await movePin(pin, back ? from : to);
        _apply(state.travelled(next, resumed: state.draft));
    }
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
    final current = route;
    final (plan, edge) = _edgeOf(plans, at);
    if (plan == null || edge == null || current == null) {
      return SketchDraft(
        startAnchor: draft.startAnchor,
        opensAtAnchor: draft.opensAtAnchor,
      ).targetedAt(at);
    }
    return plan.draftOf(edge, projector: projector, route: current);
  }

  /// L'appareil garde exactement [plans].
  Future<void> _replace(List<StoredSketch> plans) async {
    final ids = {for (final p in plans) p.id};
    for (final p in await plansRepo.load(tripId)) {
      if (!ids.contains(p.id)) await plansRepo.remove(tripId, p.id);
    }
    for (final p in plans) {
      await plansRepo.save(tripId, p);
    }
  }

  void _forget(SketchTarget at) => _after(() => _forgetting(at));

  void _after(Future<void> Function() work) {
    _writes = _writes.then((_) => work()).catchError((
      Object e,
      StackTrace stack,
    ) {
      // Garder un tracé est une commodité : l'échouer ne doit pas interrompre
      // l'édition.
      reportFailure('Tracé non gardé', e, stack);
    });
  }

  /// L'historique est oublié après coup aussi : un geste encore en cours
  /// d'écriture quand on a effacé y aurait laissé son pas.
  Future<void> _forgetting(SketchTarget at) async {
    await _dropping(at);
    _changedElsewhere();
  }

  /// Retire l'arête de son plan, et le plan s'il n'en reste rien.
  Future<void> _dropping(SketchTarget at) async {
    try {
      final (plan, edge) = _edgeOf(await plansRepo.load(tripId), at);
      if (plan == null || edge == null) return;
      final rest = plan.withoutEdge(edge);
      await (rest == null
          ? plansRepo.remove(tripId, plan.id)
          : plansRepo.save(tripId, rest));
    } on Object catch (e, stack) {
      reportFailure('Tracé non supprimé', e, stack);
    }
  }

  Future<void> _write() async {
    final draft = state.draft;
    // Un tracé sans segment n'est pas un plan : ce qui était gardé est oublié.
    if (draft == null || !draft.hasSegment) {
      final at = draft?.target;
      if (at != null) {
        await _dropping(at);
        plansChanged();
      }
      return;
    }

    // Le service décide seul entre plan neuf, fourche et réécriture de
    // l'arête : ici on ne fait que traduire ce que le tracé a en mémoire.
    final written = writeSketch(
      plans: await plansRepo.load(tripId),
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
        end: draft.endAnchor == null
            ? null
            : projector.toRouteAnchor(draft.endAnchor!),
        opensAtAnchor: draft.opensAtAnchor,
        target: draft.target,
      ),
    );

    await plansRepo.save(tripId, written.plan);
    plansChanged();

    // Le tracé retient l'arête que l'écriture a choisie : le geste suivant la
    // retrouve au lieu d'en créer une autre.
    _apply(state.targetedAt(written.at));
  }

  /// Remplace, dans l'arête telle que le disque la garde, la portion qui va
  /// du sommet [from] au sommet [to] par [points].
  Future<void> _splicing(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId, {
    required int from,
    required int to,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
  }) async {
    final (plan, edge) = _edgeOf(await plansRepo.load(tripId), (
      planId: planId,
      edgeId: edgeId,
    ));
    if (plan == null || edge == null) return;
    await plansRepo.save(
      tripId,
      plan.withSplicedEdge(
        edge,
        from: from,
        to: to,
        points: points,
        sources: sources,
        mobilities: mobilities,
      ),
    );
    plansChanged();
  }

  /// L'ancre du tracé telle que le modèle la comprend.
  SketchOrigin _originOf(SketchAnchor anchor) {
    final point = projector.toLatLng(anchor.point);
    return switch (anchor) {
      // Une ancre de route en a toujours une : c'est la branche qui n'en a
      // pas, et elle passe par l'autre branche de ce switch.
      RouteSketchAnchor() => RouteOrigin(
        projector.toRouteAnchor(anchor)!,
        point: point,
      ),
      PlanSketchAnchor(:final planId, :final spot) => switch (spot) {
        PlanVertexSpot(:final edgeId, :final vertex) => ForkOrigin(
          planId: planId,
          edgeId: edgeId,
          vertex: vertex,
          point: point,
        ),
        PlanNodeSpot(:final nodeId) => NodeOrigin(
          planId: planId,
          nodeId: nodeId,
          point: point,
        ),
      },
    };
  }

  /// Un id qu'aucun plan gardé n'occupe.
  ///
  /// Le premier tracé d'un voyage prend le nom simple ; les suivants se
  /// distinguent par l'instant de leur création, sans compteur à tenir.
  Future<Id<StoredSketch>> _freePlanId() async {
    final base = 'sketch-${tripId.value}';
    final taken = {for (final p in await plansRepo.load(tripId)) p.id.value};
    return Id<StoredSketch>(
      taken.contains(base)
          ? '$base-${DateTime.now().microsecondsSinceEpoch}'
          : base,
    );
  }

  /// Les mêmes plans, au moment de leur écriture près.
  bool _sameContent(List<StoredSketch> a, List<StoredSketch> b) {
    String text(List<StoredSketch> plans) => jsonEncode([
      for (final p in plans) {...p.toJson()}..remove('updatedAt'),
    ]);
    return text(a) == text(b);
  }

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
