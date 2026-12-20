/// Comment une ligne a été faite.
enum GeometrySource {
  computed,
  drawn,
  matched,
  gpsRecorded,

  /// Posé point par point avec l'outil ligne : des segments droits.
  lined,
}
