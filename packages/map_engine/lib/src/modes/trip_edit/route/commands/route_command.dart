import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';

import 'package:map_engine/src/domain/domain.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/src/geometry/polyline_dist.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/trip_edit/route/slots/route_selection_slot.dart';
import 'package:trip_application/trip_application.dart';

extension ListWorldOffsetToListLatLng on List<WorldOffset> {
  List<LatLng> toLatLngList(MapCameraReader camera) =>
      map(camera.worldOffsetToLatLng).toList();
}

sealed class RouteCommand<R extends Object> extends Command<R> {
  const RouteCommand();
}

/// Raccourcit la route depuis l'extrémité [end] jusqu'à la position [at]
/// (repère de `RouteHitDetail.position`). Le serveur attend une longueur en
/// mètres : elle est calculée ici, sur la géométrie que le client affiche.
final class TrimRoute
    extends RouteCommand<Either<Failure, EditRoutePayload>> {
  const TrimRoute({required this.tripId, required this.end, required this.at});
  final TripId tripId;
  final RouteEnd end;
  final double at;

  /// L'échec est affiché dans le panneau de la sélection.
  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) {
    final trip = h.forTrip(tripId);
    // Une sélection n'existe que sur une route.
    final geometry = trip.route!.geometry;
    final (anchor, endPosition) = switch (end) {
      RouteEnd.start => (const StartRouteAnchor(), 0.0),
      RouteEnd.end => (const EndRouteAnchor(), geometry.length - 1.0),
    };
    return failuresShownInPlace(
      () => trip.routeEditor.trimRoute(
        end: anchor,
        lengthM: lengthBetweenPositionsM(geometry, endPosition, at),
      ),
    );
  }
}

/// Avance la frontière entre la route et le tracé non validé jusqu'à [to]
/// (repère de [FrontierDragDetail.position]) : la route absorbe le début du
/// tracé, qui ne garde que le reste.
///
/// L'application fait le travail : c'est elle qui tient le tracé gardé, et la
/// caméra qui traduit ses points en coordonnées.
final class MoveRouteFrontier
    extends RouteCommand<Either<Failure, EditRoutePayload>> {
  const MoveRouteFrontier({required this.tripId, required this.to});
  final TripId tripId;
  final double to;

  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) =>
      h.forTrip(tripId).moveRouteFrontier(to);
}

/// Re-route la portion entre les positions [from] et [to] de la sélection
/// avec [mobilityType], sans toucher à la route.
final class PreviewPortion
    extends RouteCommand<Either<Failure, PreviewRoutePayload>> {
  const PreviewPortion({
    required this.tripId,
    required this.from,
    required this.to,
    required this.mobilityType,
  });
  final TripId tripId;
  final double from;
  final double to;
  final MobilityType mobilityType;

  /// L'échec est affiché dans le panneau de la sélection.
  @override
  Future<Either<Failure, PreviewRoutePayload>> handle(AppCommandScope h) =>
      failuresShownInPlace(
        () => h
            .forTrip(tripId)
            .routeEditor
            .previewPortion(from: from, to: to, mobilityType: mobilityType),
      );
}

/// Donne [mobilityType] à la portion entre [from] et [to], tracé inchangé.
final class SetPortionMobility
    extends RouteCommand<Either<Failure, EditRoutePayload>> {
  const SetPortionMobility({
    required this.tripId,
    required this.from,
    required this.to,
    required this.mobilityType,
  });
  final TripId tripId;
  final double from;
  final double to;
  final MobilityType mobilityType;

  /// L'échec est affiché dans le panneau de la sélection.
  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) =>
      failuresShownInPlace(
        () => h
            .forTrip(tripId)
            .routeEditor
            .setPortionMobility(from: from, to: to, mobilityType: mobilityType),
      );
}

/// Intègre à la route la proposition affichée.
final class CommitPortionPreview
    extends RouteCommand<Either<Failure, EditRoutePayload>> {
  const CommitPortionPreview({required this.tripId, required this.proposalId});
  final TripId tripId;
  final Id proposalId;

  /// L'échec est affiché dans le panneau de la sélection.
  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) =>
      failuresShownInPlace(
        () => h
            .forTrip(tripId)
            .routeEditor
            .commitRouteEdit(proposalId: proposalId),
      );
}

/// Abandonne la proposition affichée (retour à la sélection).
final class DiscardPortionPreview extends RouteCommand<Done> {
  const DiscardPortionPreview({required this.tripId});
  final TripId tripId;

  @override
  Future<Done?> handle(AppCommandScope h) =>
      done(() => h.forTrip(tripId).routeEditor.discardRouteProposal());
}
