import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/application/sketch_projector.dart';
import 'package:trip_application/src/route/application/stored_sketches_repository.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/route.dart';
import 'package:trip_application/src/route/domain/route_points.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/sketch/plan_restore.dart';
import 'package:trip_application/src/route/sketch/plan_store.dart';
import 'package:trip_application/src/route/sketch/sketch_action.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_draft.dart';
import 'package:trip_application/src/route/sketch/sketch_write.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';
import 'package:trip_application/src/trip/domain/trip.dart';

/// L'édition des plans d'un voyage : le tracé en cours, et ceux qui sont
/// gardés sur l'appareil.
///
/// Comme [RouteEditor] et `WaypointEditor` : un mixin qui fait avancer un état
/// ([PlanStore]) et écrit à côté, que l'application monte sur un provider en
/// lui fournissant ses dépendances. Il ne passe pas par la file de mutations :
/// rien ici ne va au serveur, les plans sont une commodité locale.
///
/// Les gestes lui parlent par intentions — `release`, `erase`, `undo` — et non
/// en lui passant un tracé : lui seul sait ce qu'il tient, et lui seul décide
/// ce qui mérite le disque. C'est aussi pourquoi ses intentions sont
/// synchrones et ne rendent rien : un trait doit suivre le doigt pendant qu'un
/// itinéraire se calcule.
mixin PlanEditor implements StateWriter<PlanStore> {
  TripId get tripId;

  /// Les plans gardés sur l'appareil.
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

  // --- Ce que les gestes veulent dire -------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant.
  void start(SketchAnchor anchor, {bool opensAtAnchor = false}) =>
      _apply(state.startedAt(anchor, opensAtAnchor: opensAtAnchor));

  /// Le tracé devient [draft] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  void adopt(SketchDraft draft) => _apply(state.adopted(draft));

  /// Ouvre le redessin de la portion qui va de [from] à [to] sur la polyligne
  /// de l'arête : le crayon se pose sur la première borne, et ce qu'on
  /// dessinera remplacera ce qui est entre les deux.
  ///
  /// Les bornes sont ramenées aux sommets, comme pour une fourche : les
  /// calques de l'arête y sont indexés. Rien ne se passe si l'arête n'est
  /// plus là, ou si les deux bornes tombent sur le même sommet.
  void startRedraw({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double from,
    required double to,
  }) {
    final current = route;
    if (current == null) return;

    final (plan, edge) = _edgeOf(keptPlans, (planId: planId, edgeId: edgeId));
    if (plan == null || edge == null) return;

    final last = edge.pointCount - 1;
    final a = from.round().clamp(0, last);
    final b = to.round().clamp(0, last);
    if (a >= b) return;

    final line = plan.lineOf(edge, onRoute: (x) => routePointOf(x, current));
    _apply(
      state.redrawing(
        Redraw(planId: planId, edge: edge, from: a, to: b),
        at: projector.toWorld(line[a]),
      ),
    );
  }

  /// Oublie le tracé, sur l'appareil comme en mémoire.
  ///
  /// Pendant un redessin, c'est lui qu'on oublie : l'arête redevient ce
  /// qu'elle était avant qu'il commence, y compris ce qu'il avait déjà écrit.
  /// Quitter l'outil, au contraire, garde ce qui l'est — c'est ce que le
  /// panneau annonce.
  void clear() {
    final splice = state.redraw;
    final at = state.target;
    _apply(state.cleared());
    if (splice != null) {
      _after(() => _restoring(splice));
      return;
    }
    // Le seul moment où l'on peut encore oublier ce qui était gardé : après,
    // plus personne ne sait où il était.
    if (at != null) _forget(at);
  }

  /// Le doigt se lève : le geste devient une action annulable, et ce qui est
  /// tracé mérite le disque.
  void release() => _apply(state.released(), keeps: true);

  /// Retient où le pointeur a saisi le crayon.
  void grab(WorldOffset pointer) => _apply(state.grabbedAt(pointer));

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  void extend(WorldOffset pointer, {SketchAnchor? endingAt}) =>
      _apply(state.extended(pointer, endingAt: endingAt));

  void erase(int count) => _apply(state.erased(count), keeps: true);

  void undo() => _apply(state.undone(), keeps: true);

  void redo() => _apply(state.redone(), keeps: true);

  /// Remplace la portion en cours par le tracé recalé sur les voies.
  void snap(List<SketchSection> sections) =>
      _apply(state.snapped(sections), keeps: true);

  /// Dit où le tracé est désormais gardé. Vient de l'écriture elle-même.
  void targetedAt(SketchTarget at) => _apply(state.targetedAt(at));

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  void fail(Failure failure) => _apply(state.failing(failure));

  /// Choisit la mobilité des gestes à venir.
  void chooseMobility(MobilityType type) => _apply(state.choosing(type));

  /// Sème [type] comme mobilité du crayon, à défaut de choix déjà fait.
  void seedMobility(MobilityType? type) => _apply(state.seeded(type));

  /// Laisse le tracé sur l'appareil et le retire de la mémoire : on quitte
  /// l'outil, la carte le reprendra de là.
  void forgetInMemory() {
    if (state.draft != null) state = state.cleared();
  }

  // --- Les plans gardés ----------------------------------------------------

  /// Oublie l'arête [edgeId] : celle qu'on a désignée sur la carte, qui n'est
  /// pas forcément celle du tracé en cours.
  ///
  /// L'arête seule, et non tout son plan : une branche se supprime sans
  /// emporter son hôte. Ce qui ne tenait à la route que par elle s'en va avec
  /// (voir [StoredSketch.withoutEdge]).
  Future<void> dropEdge(Id<StoredSketch> planId, Id<StoredEdge> edgeId) async {
    await _dropping((planId: planId, edgeId: edgeId));
    plansChanged();
  }

  /// Renomme le plan [planId]. Un titre vide lui retire son nom.
  Future<void> renamePlan(Id<StoredSketch> planId, String? title) async {
    try {
      final plan = _planOf(await plansRepo.load(tripId), planId);
      if (plan == null) return;
      await plansRepo.save(
        tripId,
        plan.renamed(title == null || title.isEmpty ? null : title),
      );
    } on Object catch (e, stack) {
      reportFailure('Plan non renommé', e, stack);
    }
    plansChanged();
  }

  /// Donne [mobilityType] à la portion de l'arête [edgeId] comprise entre les
  /// positions continues [from] et [to] de sa polyligne.
  Future<void> setPlanMobility({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double from,
    required double to,
    required MobilityType mobilityType,
  }) async {
    try {
      final (plan, edge) = _edgeOf(
        await plansRepo.load(tripId),
        (planId: planId, edgeId: edgeId),
      );
      if (plan == null || edge == null) return;

      // Du continu aux sommets : la portion visée s'élargit jusqu'à ceux qui
      // l'encadrent, plutôt que de laisser un bout de segment sans mobilité.
      final a = from.floor().clamp(0, edge.pointCount - 1);
      final b = to.ceil().clamp(0, edge.pointCount - 1);
      if (a >= b) return;

      await plansRepo.save(
        tripId,
        plan.withMobility(edge, from: a, to: b, mobility: mobilityType),
      );
    } on Object catch (e, stack) {
      reportFailure('Mobilité du tracé non posée', e, stack);
    }
    plansChanged();
  }

  /// Efface la portion qui va de [from] à [to] sur la polyligne de l'arête :
  /// son début est recousu à sa fin.
  ///
  /// Les bornes sont ramenées au sommet le plus proche, comme pour un
  /// redessin : c'est la même portion qu'on désigne du doigt. Rien ne se
  /// passe si elles tombent sur le même sommet.
  ///
  /// L'arête reste, même réduite à ses deux nœuds : supprimer un tracé est un
  /// autre geste ([dropEdge]).
  Future<void> erasePortion({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double from,
    required double to,
  }) async {
    try {
      final (plan, edge) = _edgeOf(
        await plansRepo.load(tripId),
        (planId: planId, edgeId: edgeId),
      );
      if (plan == null || edge == null) return;

      final last = edge.pointCount - 1;
      final a = from.round().clamp(0, last);
      final b = to.round().clamp(0, last);
      if (a >= b) return;

      await plansRepo.save(
        tripId,
        plan.withSplicedEdge(
          edge,
          from: a,
          to: b,
          points: const [],
          sources: const [],
          mobilities: const [],
        ),
      );
    } on Object catch (e, stack) {
      reportFailure('Portion non effacée', e, stack);
    }
    plansChanged();
  }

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
  /// Un sommet, et non le point exact du doigt : les deux calques d'une arête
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

  /// Retire du plan ce que la route vient d'absorber. Le plan qui n'a plus
  /// rien à garder est oublié.
  Future<void> cutPlan(SketchTarget at, int upTo) async {
    try {
      final (plan, edge) = _edgeOf(await plansRepo.load(tripId), at);
      if (plan == null || edge == null) return;
      final rest = plan.withoutPrefix(edge, upTo);
      await (rest == null
          ? plansRepo.remove(tripId, plan.id)
          : plansRepo.save(tripId, rest));
    } on Object catch (e, stack) {
      // La route a bien avancé : échouer ici laisse le plan tel quel, donc
      // dessiné par-dessus elle. Mieux que de perdre ce que l'utilisateur
      // avait prévu après la coupe.
      reportFailure('Plan non recoupé', e, stack);
    }
    plansChanged();
  }

  /// Garde la portion que la route vient d'abandonner : elle prolonge le plan
  /// gardé en [at] s'il y en a un, sinon elle en fait un.
  Future<void> keepReturned({
    required SketchTarget? at,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
    required List<StoredSpan<MobilityType>> mobilities,
  }) async {
    try {
      final (plan, edge) = at == null
          ? (null, null)
          : _edgeOf(await plansRepo.load(tripId), at);
      await plansRepo.save(
        tripId,
        plan == null || edge == null
            // Rien ne prolongeait la route : la portion rendue fait le plan.
            ? StoredSketch.fromRoutePortion(
                id: await _freePlanId(),
                points: points,
                sources: sources,
                mobilities: mobilities,
                updatedAt: DateTime.now(),
              )
            : plan.withPrefix(
                edge,
                points: points,
                sources: sources,
                mobilities: mobilities,
              ),
      );
    } on Object catch (e, stack) {
      // La route a bien reculé : échouer ici perd la portion rendue, alors
      // qu'elle n'est plus de la route. C'est le seul endroit où la frontière
      // peut faire disparaître quelque chose.
      reportFailure('Portion rendue non gardée', e, stack);
    }
    plansChanged();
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

  void _keep() => _after(_write);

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

  Future<void> _forgetting(SketchTarget at) async {
    await _dropping(at);
    plansChanged();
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
    final splice = state.redraw;
    if (splice != null) return _writeRedraw(splice);

    final draft = state.draft;
    // Un tracé sans segment n'est pas un plan : ce qui était gardé est oublié.
    if (draft == null || !draft.hasSegment) {
      final at = draft?.target;
      if (at != null) await _forgetting(at);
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

  /// Recoud le trait neuf dans l'arête telle qu'elle était.
  ///
  /// Rien de dessiné, rien d'écrit : l'arête reste comme elle est. Effacer
  /// une portion est un autre geste, même si le modèle saurait le faire.
  Future<void> _writeRedraw(Redraw splice) async {
    final draft = state.draft;
    if (draft == null || !draft.hasSegment) return;

    final plan = _planOf(await plansRepo.load(tripId), splice.planId);
    if (plan == null) return;

    await plansRepo.save(
      tripId,
      plan.withSplicedEdge(
        splice.edge,
        from: splice.from,
        to: splice.to,
        points: [for (final p in draft.points) projector.toLatLng(p)],
        sources: [
          for (final s in draft.sources) StoredSpan(s.startIndex, s.value),
        ],
        mobilities: [
          for (final s in draft.mobilities) StoredSpan(s.startIndex, s.value),
        ],
      ),
    );
    plansChanged();
  }

  /// Rend à l'arête la géométrie qu'elle avait avant le redessin.
  Future<void> _restoring(Redraw splice) async {
    final plan = _planOf(await plansRepo.load(tripId), splice.planId);
    if (plan == null) return;
    await plansRepo.save(tripId, plan.withEdge(splice.edge));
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
