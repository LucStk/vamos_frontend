// objects/segment/badge/mobility_badge.dart

// Pastille de modalité posée au milieu d'une section, cliquable.
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

///
/// Objet distinct de [MapSection] : sans ça, le hit-test ne permettrait pas
/// de savoir si le tap visait la ligne ou la pastille.
final class MobilityBadge extends MapObject {
  const MobilityBadge({required this.sectionId, required this.mobility});
  @override
  bool get isHitTestable => false;

  @override
  bool get isDraggable => true;

  @override
  bool get isMovedByDrag => false; // le badge ne suit pas le doigt

  /// La section dont ce badge porte la modalité. C'est lui qui permet au
  /// menu de savoir quoi modifier.
  final MobilitySpanId sectionId;

  /// Évite un aller-retour au store pour présélectionner la valeur
  /// courante dans le picker.
  final MobilityType mobility;

  @override
  bool operator ==(Object other) =>
      other is MobilityBadge &&
      other.sectionId == sectionId &&
      other.mobility == mobility;

  @override
  int get hashCode => Object.hash(sectionId, mobility);
}
