import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/route.dart';
import 'package:trip_application/src/trip/trip.dart';

abstract class RouteRepository {
  /// Élévation et nature des voies de la route ; null si jamais calculées.
  Future<Either<Failure, RouteInsights?>> fetchRouteInsights(TripId tripId);

  /// Relance leur calcul (propriétaire seul) ; null si le trip n'a pas de route.
  Future<Either<Failure, RouteInsights?>> recomputeRouteInsights(TripId tripId);

  /// Élévation de la portion que [proposalId] (un aperçu) ajouterait à la
  /// route ; null s'il n'y en a pas (modalité non analysée, proposition
  /// remplacée, pas d'altitude).
  Future<Either<Failure, ElevationProfile?>> fetchProposalElevation({
    required TripId tripId,
    required Id proposalId,
  });

  /// Nature des voies de la portion que [proposalId] (un aperçu) ajouterait à
  /// la route ; null s'il n'y en a pas (hors vélo, proposition remplacée, tracé
  /// à main levée).
  Future<Either<Failure, List<WaySpan>?>> fetchProposalWays({
    required TripId tripId,
    required Id proposalId,
  });

  Future<Either<Failure, EditRoutePayload>> setTripOrigin({
    required TripId tripId,
    required LatLng position,
  });

  Future<Either<Failure, EditRoutePayload>> editRoute({
    required Id<Trip> tripId,
    required List<LatLng> geometry,
    MobilityType? mobilityType,
    RouteAnchor? startAnchor,
    RouteAnchor? endAnchor,

    /// `false` : le tracé à main levée est gardé tel quel (sections DRAWN).
    bool autoRoute = true,
  });
  Future<Either<Failure, EditRoutePayload>> refineSection({
    required TripId tripId,
    required SpanId sectionId,
  });
  Future<Either<Failure, EditRoutePayload>> setSectionMobility({
    required TripId tripId,
    required SpanId sectionId,
    required MobilityType mobilityType,
  });
  /// Donne [mobilityType] à la portion entre [start] et [end], sans toucher
  /// à la géométrie. Le serveur fusionne avec les spans voisins de même
  /// modalité.
  Future<Either<Failure, EditRoutePayload>> setRangeMobility({
    required TripId tripId,
    required SectionAnchor start,
    required SectionAnchor end,
    required MobilityType mobilityType,
  });
  Future<Either<Failure, EditRoutePayload>> deleteRoute(TripId tripId);

  /// Retire [lengthM] mètres de la route, depuis son départ ou son arrivée.
  Future<Either<Failure, EditRoutePayload>> trimRoute({
    required TripId tripId,
    required EndpointAnchor end,
    required double lengthM,
  });

  /// La route avance sur l'arête [edgeId] du plan [sketchId], qui part de son
  /// arrivée, jusqu'au sommet [upTo] de la polyligne de l'arête. Le plan perd
  /// ce que la route gagne, dans la même écriture.
  Future<Either<Failure, EditRoutePayload>> promoteSketch({
    required TripId tripId,
    required String sketchId,
    required String edgeId,
    required int upTo,
  });

  /// La route avance sur l'itinéraire suivi, de son arrivée jusqu'au plus
  /// près de [target]. Les calques ne changent pas : leur géométrie est
  /// copiée.
  Future<Either<Failure, EditRoutePayload>> advanceRoute({
    required TripId tripId,
    required LatLng target,
  });

  /// La route recule jusqu'à son sommet le plus proche de [target]. Rien
  /// n'est rendu aux calques : ils ont toujours la géométrie.
  Future<Either<Failure, EditRoutePayload>> retreatRoute({
    required TripId tripId,
    required LatLng target,
  });

  /// La route recule jusqu'à son sommet [cut]. Ce qu'elle abandonne rejoint
  /// le plan [sketchId] qui la prolonge, ou en fait un neuf.
  Future<Either<Failure, EditRoutePayload>> demoteRoute({
    required TripId tripId,
    required int cut,
    String? sketchId,
  });
  Future<Either<Failure, PreviewRoutePayload>> previewRouteEdit({
    required Id<Trip> tripId,
    required List<LatLng> geometry,
    MobilityType? mobilityType,
    RouteAnchor? startAnchor,
    RouteAnchor? endAnchor,

    /// `true` : le serveur calcule le meilleur itinéraire entre les points
    /// (passages) au lieu de coller au réseau un tracé dessiné.
    bool directRoute = false,
  });
  Future<Either<Failure, EditRoutePayload>> commitRouteEdit({
    required Id<Trip> tripId,
    required Id proposalId,
  });

  Future<Failure?> discardRouteProposal({required Id<Trip> tripId});

  /// Enregistre une trace GPS brute sur la route (source = GPS_RECORDED).
  Future<Either<Failure, EditRoutePayload>> recordGpsTrace({
    required Id<Trip> tripId,
    required List<LatLng> geometry,
    required MobilityType mobilityType,
    RouteAnchor? startAnchor,
    RouteAnchor? endAnchor,
  });
}
