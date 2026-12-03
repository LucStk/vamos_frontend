import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/trip_edit/route/commands/route_command.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_draft.dart';
import 'package:trip_application/trip_application.dart';

sealed class SketchCommand<R extends Object> extends Command<R> {
  const SketchCommand();
}

final class EditRoute extends SketchCommand<Either<Failure, EditRoutePayload>> {
  const EditRoute({
    required this.tripId,
    required this.mobilityType,
    required this.sketch,
    this.autoRoute = true,
  });
  final TripId tripId;
  final MobilityType mobilityType;
  /// Le tracé à écrire. Sa provenance par portion ([SketchDraft.sources])
  /// n'est pas envoyée : `EditRouteInput` n'a pas de champ pour elle, donc le
  /// serveur attribue DRAWN à tout le tracé et le recalage local reste
  /// indicatif. Ses modalités, elles, survivent : la première part avec la
  /// géométrie, les autres sont reposées ensuite.
  final SketchDraft sketch;

  /// `false` : le tracé à main levée est gardé tel quel, sans routeur.
  final bool autoRoute;

  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) async {
    final trip = h.forTrip(tripId);
    final runs = [for (final s in sketch.mobilities) (s.startIndex, s.value)];

    // Les portions ne sont reposables que si l'on sait où les points envoyés
    // atterrissent, donc seulement quand la route est simplement prolongée :
    // sans routeur (elle gagne exactement ces points), par son bout, et sans
    // se refermer sur elle-même (auquel cas elle peut raccourcir).
    final endAnchor = sketch.endAnchor?.toRouteAnchor(h.camera);
    final startAnchor = sketch.startAnchor.toRouteAnchor(h.camera);

    // Une branche part d'un tracé qui n'est pas encore une route : le serveur
    // n'a rien où l'accrocher. Il faut d'abord ajouter au voyage ce dont elle
    // part. Le panneau le dit avant d'en arriver là ; ceci est le garde-fou.
    if (startAnchor == null) {
      return Left(
        UnexpectedFailure(
          message:
              'Cette branche part d\'un tracé qui n\'est pas encore une '
              'route : ajoutez-le d\'abord au voyage.',
        ),
      );
    }

    final chains =
        !autoRoute &&
        runs.isNotEmpty &&
        endAnchor == null &&
        (sketch.opensAtAnchor || startAnchor is EndRouteAnchor);

    // La modalité de la première portion l'emporte alors sur celle du crayon :
    // c'est dans celle-là que le début du tracé a été dessiné, et les
    // suivantes sont reposées après. Sinon le crayon décide pour tout.
    final written = chains ? runs.first.$2 : mobilityType;

    // Un tracé qui ouvre la route (son ancre comprise) la remplit depuis 0 ;
    // sinon il la prolonge après son dernier sommet.
    final offset = sketch.opensAtAnchor
        ? 0
        : (trip.route?.geometry.length ?? 0);

    final result = await trip.routeEditor.editRoute(
      geometry: sketch.points.toLatLngList(h.camera),
      mobilityType: written,
      startAnchor: startAnchor,
      endAnchor: endAnchor,
      autoRoute: autoRoute,
    );
    if (!chains || result.isLeft()) return result;

    // Un échec ici laisse la route juste et ses couleurs incomplètes : la
    // géométrie est écrite, on ne la défait pas pour ça. `run()` a déjà tracé
    // l'erreur côté store.
    await applyExtraMobilities(
      trip.routeEditor,
      runs: runs,
      written: written,
      lastIndex: sketch.points.length - 1,
      positionOf: (i) => (offset + i).toDouble(),
    );
    return result;
  }
}

/// Calcule l'itinéraire du tracé sans rien ajouter à la route.
final class PreviewSketch
    extends SketchCommand<Either<Failure, PreviewRoutePayload>> {
  const PreviewSketch({
    required this.tripId,
    required this.mobilityType,
    required this.sketch,
    this.directRoute = false,
  });
  final TripId tripId;
  final MobilityType mobilityType;
  final SketchDraft sketch;

  /// `true` : les points du tracé sont des passages d'un vrai calcul
  /// d'itinéraire (route générée vers un point) ; `false` : un tracé dessiné,
  /// collé au réseau.
  final bool directRoute;

  /// Le tracé d'une route sans point commence par l'origine du voyage, que le
  /// serveur ajoute lui-même : en calcul direct on ne la double pas (deux
  /// passages confondus).
  List<WorldOffset> get _points => directRoute && sketch.opensAtAnchor
      ? sketch.points.sublist(1)
      : sketch.points;

  @override
  Future<Either<Failure, PreviewRoutePayload>> handle(
    AppCommandScope h,
  ) async => h
      .forTrip(tripId)
      .routeEditor
      .previewRouteEdit(
        geometry: _points.toLatLngList(h.camera),
        mobilityType: mobilityType,
        // Null pour une branche : le serveur ne sait pas d'où elle part. Elle
        // ne s'aperçoit donc pas plus qu'elle ne se valide (voir `EditRoute`).
        startAnchor: sketch.startAnchor.toRouteAnchor(h.camera),
        endAnchor: sketch.endAnchor?.toRouteAnchor(h.camera),
        directRoute: directRoute,
      );
}

/// Intègre à la route la proposition affichée.
final class CommitSketchPreview
    extends SketchCommand<Either<Failure, EditRoutePayload>> {
  const CommitSketchPreview({required this.tripId, required this.proposalId});
  final TripId tripId;
  final Id proposalId;

  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) async =>
      h.forTrip(tripId).routeEditor.commitRouteEdit(proposalId: proposalId);
}

/// Enregistre une trace GPS brute sur la route.
final class RecordGpsTrace
    extends SketchCommand<Either<Failure, EditRoutePayload>> {
  const RecordGpsTrace({
    required this.tripId,
    required this.mobilityType,
    required this.geometry,
    this.startAnchor,
    this.endAnchor,
  });
  final TripId tripId;
  final MobilityType mobilityType;
  final List<LatLng> geometry;
  final RouteAnchor? startAnchor;
  final RouteAnchor? endAnchor;

  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) async =>
      h.forTrip(tripId).routeEditor.recordGpsTrace(
            geometry: geometry,
            mobilityType: mobilityType,
            startAnchor: startAnchor,
            endAnchor: endAnchor,
          );
}

/// Garde le tracé en cours sur l'appareil : il n'est pas validé, mais il n'est
/// pas perdu.
final class SaveSketch extends SketchCommand<Done> {
  const SaveSketch({required this.tripId, required this.draft});
  final TripId tripId;
  final SketchDraft draft;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    await h.forTrip(tripId).saveSketch(draft);
    return const Done();
  }
}

/// Rend le tracé d'une arête gardée, pour le reprendre dans l'outil.
///
/// Un résultat nul n'enchaîne rien : l'arête n'était pas éditable telle
/// quelle, et l'utilisateur reste où il est.
final class ResumeSketch extends SketchCommand<SketchDraft> {
  const ResumeSketch({
    required this.tripId,
    required this.planId,
    required this.edgeId,
  });
  final TripId tripId;
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  @override
  Future<SketchDraft?> handle(AppCommandScope h) =>
      h.forTrip(tripId).loadSketch(planId, edgeId);
}

/// Annonce qu'un nouveau tracé commence : ce qui sera gardé ne doit pas
/// remplacer le plan du tracé précédent.
///
/// Sans ça, repartir de la route après avoir reprit un plan l'écraserait à la
/// première portion dessinée : les deux tracés se partageraient un même
/// enregistrement.
final class StartNewSketch extends SketchCommand<Done> {
  const StartNewSketch({required this.tripId});
  final TripId tripId;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    h.forTrip(tripId).startNewSketch();
    return const Done();
  }
}

/// Oublie le tracé gardé : l'utilisateur l'a effacé, ou il est devenu de la
/// route.
final class DropSketch extends SketchCommand<Done> {
  const DropSketch({required this.tripId});
  final TripId tripId;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    await h.forTrip(tripId).dropSketch();
    return const Done();
  }
}

/// Abandonne la proposition affichée (retour au tracé).
final class DiscardSketchPreview extends SketchCommand<Done> {
  const DiscardSketchPreview({required this.tripId});
  final TripId tripId;

  @override
  Future<Done?> handle(AppCommandScope h) =>
      done(() => h.forTrip(tripId).routeEditor.discardRouteProposal());
}
