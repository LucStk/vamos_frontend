import 'package:trip_application/trip_application.dart';

/// Quel objet du voyage porte une liste de blocs.
enum ContentContainerKind { trip, waypoint, day, run }

/// Le contenant, par sa clé naturelle — même forme que l'entrée GraphQL.
///
/// Un enregistrement, donc comparable par valeur : utilisable tel quel comme
/// clé de famille d'un provider.
///
/// [stayId] nul sur une journée ou un morceau désigne la dernière journée,
/// celle qui finit à l'arrivée : c'est une valeur, pas une absence. Une
/// journée et un morceau n'existent côté serveur qu'à partir du moment où on y
/// écrit ; avant cela leur liste est simplement vide.
typedef ContentContainer = ({
  ContentContainerKind kind,
  TripId tripId,
  WaypointId? waypointId,
  StayId? stayId,
  int dayOffset,
  SpanId? spanId,
});

ContentContainer tripContainer(TripId tripId) => (
  kind: ContentContainerKind.trip,
  tripId: tripId,
  waypointId: null,
  stayId: null,
  dayOffset: 0,
  spanId: null,
);

ContentContainer waypointContainer(TripId tripId, WaypointId waypointId) => (
  kind: ContentContainerKind.waypoint,
  tripId: tripId,
  waypointId: waypointId,
  stayId: null,
  dayOffset: 0,
  spanId: null,
);

/// La journée qui finit à la halte [stayId] (null : la dernière), et son rang
/// sur place ([dayOffset] : 0 le jour d'arrivée).
ContentContainer dayContainer(
  TripId tripId, {
  required StayId? stayId,
  int dayOffset = 0,
}) => (
  kind: ContentContainerKind.day,
  tripId: tripId,
  waypointId: null,
  stayId: stayId,
  dayOffset: dayOffset,
  spanId: null,
);

/// Le morceau : cette journée parcourue dans le span [spanId].
ContentContainer runContainer(
  TripId tripId, {
  required StayId? stayId,
  required SpanId spanId,
}) => (
  kind: ContentContainerKind.run,
  tripId: tripId,
  waypointId: null,
  stayId: stayId,
  dayOffset: 0,
  spanId: spanId,
);
