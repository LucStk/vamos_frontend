import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/waypoint/domain/waypoint_kind.dart';

/// L'aménité OpenStreetMap (camping, point d'eau...) sur laquelle un pin est
/// posé : [id] est "node/123" ou "way/456", [category] une clé du serveur
/// (`geosearch/poi_categories.py`).
typedef PinPoi = ({String id, String category, String? name});

/// Où est un pin : sur une aménité ([poi]), ou nulle part en particulier.
typedef PinPlace = ({LatLng position, PinPoi? poi});

/// Épingle flottante : un marqueur posé librement sur la carte, non ancré
/// à la route.
sealed class PinFields implements HasId {
  @override
  PinId get id;
  String get title;
  String get description;

  /// La nature du lieu, comme celle d'un waypoint. Facultative.
  WaypointKind? get kind;
  LatLng get position;

  /// Le calque sur lequel le pin est posé (son id), null s'il est libre :
  /// quand la route l'atteint, il devient une étape.
  String? get layer;

  /// L'aménité sur laquelle le pin est posé, null s'il n'est sur aucune. Le
  /// glisser ailleurs l'en détache.
  PinPoi? get poi;
}

typedef PinId = Id<PinFields>;

/// Pin confirmé par le serveur.
final class PinRemoteModel implements PinFields {
  const PinRemoteModel({
    required this.id,
    required this.position,
    this.title = '',
    this.description = '',
    this.kind,
    this.layer,
    this.poi,
  });

  @override
  final PinId id;
  @override
  final String title;
  @override
  final String description;
  @override
  final WaypointKind? kind;
  @override
  final LatLng position;
  @override
  final String? layer;
  @override
  final PinPoi? poi;

  PinRemoteModel copyWith({
    PinId? id,
    String? title,
    String? description,
    WaypointKind? Function()? kind,
    LatLng? position,
    PinPoi? Function()? poi,
  }) => PinRemoteModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    kind: kind == null ? this.kind : kind(),
    position: position ?? this.position,
    layer: layer,
    poi: poi == null ? this.poi : poi(),
  );
}

/// Pin en cours de modification optimiste.
final class PinPatchModel implements Patch<PinRemoteModel>, PinFields {
  const PinPatchModel({
    required this.id,
    required this.position,
    this.title = '',
    this.description = '',
    this.kind,
    this.layer,
    this.poi,
    this.recomputing = false,
    this.error,
  });

  factory PinPatchModel.fromFields(
    PinFields fields, {
    bool recomputing = false,
    Object? error,
  }) => PinPatchModel(
    id: fields.id,
    title: fields.title,
    description: fields.description,
    kind: fields.kind,
    position: fields.position,
    layer: fields.layer,
    poi: fields.poi,
    recomputing: recomputing,
    error: error,
  );

  @override
  final PinId id;
  @override
  final String title;
  @override
  final String description;
  @override
  final WaypointKind? kind;
  @override
  final LatLng position;
  @override
  final String? layer;
  @override
  final PinPoi? poi;
  @override
  final bool recomputing;
  @override
  final Object? error;

  PinPatchModel copyWith({
    PinId? id,
    String? title,
    String? description,
    WaypointKind? Function()? kind,
    LatLng? position,
    PinPoi? Function()? poi,
    bool? recomputing,
    Object? error,
  }) => PinPatchModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    kind: kind == null ? this.kind : kind(),
    position: position ?? this.position,
    layer: layer,
    poi: poi == null ? this.poi : poi(),
    recomputing: recomputing ?? this.recomputing,
    error: error ?? this.error,
  );
}
