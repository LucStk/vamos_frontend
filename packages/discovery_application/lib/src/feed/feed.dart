import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:discovery_application/src/discovery/domain/discovered_trip.dart';

/// Les onglets de la page Découverte : une grille de voyages sans carte.
enum TripFeedTab {
  /// Les tendances, poussées par les auteurs suivis et les mobilités de
  /// l'utilisateur ; sans ses voyages ni ses favoris.
  forYou,

  /// Les plus sauvegardés des sept derniers jours.
  trending,

  /// Les nouveaux voyages des comptes suivis. Vide pour un visiteur.
  following,

  /// Les derniers voyages publiés.
  latest,
}

/// Une page d'un onglet, dans l'ordre du serveur.
final class TripFeedPage {
  const TripFeedPage({required this.trips, required this.hasMore});

  /// Le tracé (`preview`) est vide : la grille ne dessine pas de carte.
  final List<DiscoveredTrip> trips;
  final bool hasMore;
}

abstract class TripFeedRepository {
  Future<Either<Failure, TripFeedPage>> tripFeed(
    TripFeedTab tab, {
    int offset,
    int limit,
  });
}
