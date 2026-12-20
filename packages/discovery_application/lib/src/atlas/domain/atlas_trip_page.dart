import 'package:discovery_application/src/discovery/domain/discovered_trip.dart';

/// Une page de la bibliothèque d'une sélection, du plus pertinent au moins.
final class AtlasTripPage {
  const AtlasTripPage({
    required this.trips,
    required this.totalCount,
    required this.hasMore,
  });

  static const empty = AtlasTripPage(
    trips: [],
    totalCount: 0,
    hasMore: false,
  );

  final List<DiscoveredTrip> trips;

  /// Voyages classés pour la sélection entière, pas seulement pour la page.
  /// Plafonné côté serveur : c'est un « au moins tant ».
  final int totalCount;

  final bool hasMore;
}
