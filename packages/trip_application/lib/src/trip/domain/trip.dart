import 'package:domain_core/domain_core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
part 'trip.freezed.dart';

/// Où en est le voyage. Absent (null sur [Trip.status]) tant que son auteur
/// ne l'a pas dit : un voyage ancien ne se voit pas attribuer un état deviné,
/// et la fiche n'affiche alors rien.
enum TripStatus {
  planned('Prévu'),
  ongoing('En cours'),
  finished('Terminé');

  const TripStatus(this.label);

  final String label;
}

@freezed
abstract class Trip with _$Trip implements HasId {
  const Trip._();
  const factory Trip({
    required TripId id,
    required UserId ownerId,
    @Default('') String title,
    @Default('') String description,

    /// Combien de photos le voyage contient. Un résumé ne porte que la
    /// couverture : ce compte dit qu'il y en a d'autres sans les demander.
    @Default(0) int imageCount,
    TripStatus? status,
    DateTime? date,
  }) = _Trip;
}

typedef TripId = Id<Trip>;
