// packages/trip_application/lib/src/waypoint/domain/stay_model.dart
import 'package:domain_core/domain_core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'stay_model.freezed.dart';

typedef StayId = Id<StayInfo>;
typedef DayNoteId = Id<DayNote>;

/// Une journée du calendrier : son titre, et l'identité de son contenu.
///
/// Son contenu — photos et notes mêlées — est demandé à part, par son
/// contenant (voir `domain_features/content`).
///
/// Identifiée par `(stayId, offset)`, comme côté serveur :
/// - offset 0       : le jour d'étape qui arrive à la halte ;
/// - offset 1..n-1  : les jours passés sur place ;
/// - stayId null    : la dernière journée (celle qui finit à l'arrivée).
@freezed
abstract class DayNote with _$DayNote {
  const DayNote._();

  const factory DayNote({
    /// Null tant que le serveur ne l'a pas créée (mise à jour optimiste).
    DayNoteId? id,
    StayId? stayId,
    required int offset,
    @Default('') String title,
  }) = _DayNote;

  /// Sans titre, la journée n'existe côté serveur que si elle porte du
  /// contenu : c'est elle qui lui donne son identité.
  bool get isEmpty => title.trim().isEmpty;
}

/// Halte de nuit portée par un waypoint : on y dort [nights] nuits.
@freezed
abstract class StayInfo with _$StayInfo {
  const StayInfo._();

  const factory StayInfo({
    /// Null pendant la création optimiste, avant la réponse du serveur.
    StayId? id,
    @Default(1) int nights,
    @Default(<DayNote>[]) List<DayNote> dayNotes,
  }) = _StayInfo;

  DayNote? noteAt(int offset) {
    for (final n in dayNotes) {
      if (n.offset == offset) return n;
    }
    return null;
  }

  /// Change le nombre de nuits. Comme le serveur, oublie les journées qui
  /// disparaissent.
  StayInfo withNights(int value) => copyWith(
    nights: value,
    dayNotes: [
      for (final n in dayNotes)
        if (n.offset < value) n,
    ],
  );

  /// Remplace (ou ajoute) la journée de son offset. Sans titre, elle est
  /// retirée de la vue locale : il n'y a plus rien à en afficher.
  StayInfo withNote(DayNote note) {
    final others = [
      for (final n in dayNotes)
        if (n.offset != note.offset) n,
    ];
    final next = note.isEmpty ? others : [...others, note];
    next.sort((a, b) => a.offset.compareTo(b.offset));
    return copyWith(dayNotes: next);
  }
}
