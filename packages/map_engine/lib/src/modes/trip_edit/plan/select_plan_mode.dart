import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/trip_edit/plan/commands/plan_command.dart';
import 'package:map_engine/src/modes/trip_edit/plan/slots/plan_selection_slot.dart';
import 'package:map_engine/src/modes/trip_edit/route/route_tool_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_edition_mode.dart';
import 'package:map_engine/src/modes/trip_edit/route/slots/route_selection_slot.dart';
import 'package:trip_application/trip_application.dart';

/// Sélection d'une portion de tracé gardé, ouverte par un glissement dessus
/// depuis l'édition du voyage : [TripEditMode.onDragStart]. Le glissement qui
/// l'a ouverte continue ici : la poignée `b` suit le doigt.
///
/// Le même geste dit plusieurs choses, selon ce qu'il désigne. Une portion
/// reçoit une mobilité ([setMobility]), se redessine ([redrawPortion]) ou
/// s'efface ([erasePortion]) ; relâcher sans étendre la sélection la laisse
/// fermée sur un point, et c'est de là qu'une branche part ([branchHere]).
///
/// Le tracé n'est pas de la route — rien à re-router, rien à supprimer côté
/// serveur. C'est pourquoi, contrairement à `SelectRouteMode`, ce mode n'a pas
/// à retenir une sélection pour la rendre après un refus.
class SelectPlanMode extends RouteToolMode {
  const SelectPlanMode(
    super.tripId, {
    required this.planId,
    required this.edgeId,
    required this.initialPosition,
  });

  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  /// Où le doigt s'est posé sur la polyligne de l'arête.
  final double initialPosition;

  static Transition start(MapPlanEdge edge, double position) => Transition.to(
    SelectPlanMode(
      edge.tripId,
      planId: edge.planId,
      edgeId: edge.edgeId,
      initialPosition: position,
    ),
  );

  @override
  Iterable<SlotChange> get initialSlots => [
    (planSelectionSlot, RouteSelection.collapsedAt(initialPosition)),
  ];

  /// Donne [mobilityType] à la portion sélectionnée, puis revient à la
  /// lecture. Rien à faire si la sélection est vide.
  Transition setMobility(MobilityType mobilityType) =>
      Transition.withSlot<RouteSelection>(planSelectionSlot, (s) {
        if (s.isCollapsed) return Transition.stay();
        return exit.running(
          SetPlanMobility(
            tripId: tripId,
            planId: planId,
            edgeId: edgeId,
            from: s.start,
            to: s.end,
            mobilityType: mobilityType,
          ),
        );
      });

  /// Efface la portion visée : le début de l'arête est recousu à sa fin, et
  /// l'on revient à la lecture.
  ///
  /// L'arête reste, même réduite à ses deux nœuds : la supprimer entièrement
  /// se fait en la désignant d'un toucher.
  Transition erasePortion() =>
      Transition.withSlot<RouteSelection>(planSelectionSlot, (s) {
        if (s.isCollapsed) return Transition.stay();
        return exit.running(
          ErasePlanPortion(
            tripId: tripId,
            planId: planId,
            edgeId: edgeId,
            from: s.start,
            to: s.end,
          ),
        );
      });

  /// Ouvre l'outil de tracé sur la portion visée : ce qu'on y dessinera
  /// remplacera ce qui est entre ses deux bornes, et le reste de l'arête se
  /// recoudra autour.
  ///
  /// Rien à faire si la sélection est fermée : c'est une portion qu'un
  /// redessin demande.
  Transition redrawPortion() =>
      Transition.withSlot<RouteSelection>(planSelectionSlot, (s) {
        if (s.isCollapsed) return Transition.stay();
        return SketchEdition.startRedraw(
          tripId,
          planId: planId,
          edgeId: edgeId,
          from: s.start,
          to: s.end,
        );
      });

  /// Ouvre l'outil de tracé sur le sommet visé : ce qu'on y dessinera fera
  /// une branche de ce tracé.
  ///
  /// Rien à faire si la sélection tient une portion : c'est un point qu'une
  /// branche demande, et l'utilisateur en vise un autre.
  Transition branchHere() =>
      Transition.withSlot<RouteSelection>(planSelectionSlot, (s) {
        if (!s.isCollapsed) return Transition.stay();
        return Transition.withScope((scope) {
          final anchor = scope.forTrip(tripId).planEditor.planAnchorAt(
            planId: planId,
            edgeId: edgeId,
            position: s.start,
          );
          // L'arête a disparu entre le geste et le geste suivant : on reste
          // où l'on est plutôt que d'ouvrir le crayon dans le vide.
          return anchor == null
              ? null
              : SketchEdition.startFromPlan(tripId, anchor);
        });
      });

  @override
  Transition get closeTool => exit;

  @override
  Transition get back => closeTool;

  /// Toucher la carte (ou la position de l'utilisateur) revient à la lecture.
  /// Le reste ne fait rien : on est en train de viser une portion.
  @override
  Transition onTap(TapGesture g) => switch (g.element) {
    MapLocalization() || null => closeTool,
    _ => Transition.stay(),
  };

  /// Nouveau glissement sur un tracé : on repart d'une sélection fermée, sur
  /// l'arête visée — qui peut être une autre.
  @override
  Transition onDragStart(DragStartGesture g) => switch (g.source) {
    HitObject(
      object: final MapPlanEdge edge,
      detail: RouteHitDetail(:final position),
    ) =>
      edge.edgeId == edgeId
          ? Transition.set(
              planSelectionSlot,
              RouteSelection.collapsedAt(position),
            )
          : start(edge, position),
    _ => Transition.stay(),
  };

  @override
  Transition onDragging(DragUpdateGesture g) =>
      switch ((g.source.object, g.detail)) {
        // Le glissement qui a ouvert la sélection, y compris celui commencé en
        // édition : `b` suit le doigt.
        (MapPlanEdge(), RouteDragDetail(:final position)) => Transition.update(
          planSelectionSlot,
          (s) => s.withHandleAt(HandleId.b, position),
        ),
        (SelectionHandle(:final id), RouteDragDetail(:final position)) =>
          Transition.update(
            planSelectionSlot,
            (s) => s.withHandleAt(id, position),
          ),
        _ => Transition.stay(),
      };
}
