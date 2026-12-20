import 'package:trip_application/trip_application.dart';

import 'package:vamos_cartographie/core/graphql/graphql.dart';

extension GTripStatusMapper on GTripStatus {
  /// Une valeur que le client ne connaît pas (serveur plus récent) vaut
  /// « rien dit » : mieux qu'une exception dans la lecture d'un voyage.
  TripStatus? toDomain() => switch (this) {
    GTripStatus.PLANNED => TripStatus.planned,
    GTripStatus.ONGOING => TripStatus.ongoing,
    GTripStatus.FINISHED => TripStatus.finished,
    _ => null,
  };
}

extension TripStatusMapper on TripStatus {
  GTripStatus toGQL() => switch (this) {
    TripStatus.planned => GTripStatus.PLANNED,
    TripStatus.ongoing => GTripStatus.ONGOING,
    TripStatus.finished => GTripStatus.FINISHED,
  };
}
