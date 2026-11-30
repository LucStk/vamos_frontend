import 'package:flutter/foundation.dart';
import 'package:trip_application/trip_application.dart';

/// Un morceau de journée : la partie d'une journée parcourue dans un span de
/// mobilité. Porte son titre ; son contenu est demandé à part, par son
/// contenant (voir `domain_features/content`).
///
/// Identifié par la halte qui termine la journée ([stayId], null pour la
/// dernière journée) et le span ([spanId]), comme côté serveur.
@immutable
class RunNote {
  const RunNote({
    required this.stayId,
    required this.spanId,
    this.title = '',
  });

  final StayId? stayId;
  final SpanId spanId;
  final String title;

  /// Sans titre, le morceau n'existe côté serveur que s'il porte du contenu.
  bool get isEmpty => title.trim().isEmpty;

  @override
  bool operator ==(Object other) =>
      other is RunNote &&
      other.stayId == stayId &&
      other.spanId == spanId &&
      other.title == title;

  @override
  int get hashCode => Object.hash(stayId, spanId, title);
}
