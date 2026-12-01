import 'package:stored_file_application/stored_file_application.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';

class TripBundle {
  TripBundle({
    required this.tripSummary,
    required this.route,
    required this.mobilitySpans,
    required this.editSpans,
    required this.user,
    required this.waypoints,
    this.pins = const [],
  });

  final UserProfile user;
  final TripSummary tripSummary;
  final RouteRemoteModel? route;
  final Iterable<MobilitySpanRemoteModel> mobilitySpans;
  final Iterable<EditSpan> editSpans;
  final Iterable<WaypointPayload> waypoints;
  final Iterable<PinRemoteModel> pins;
}

class TripSummary {
  TripSummary({required this.trip, required this.storedFiles});
  final Trip trip;

  /// L'image qui présente le voyage, au plus une : la couverture choisie par
  /// l'auteur, ou à défaut l'instantané fabriqué par le serveur. Le reste de
  /// son contenu se demande par son contenant.
  final List<StoredFileFields> storedFiles;
}
