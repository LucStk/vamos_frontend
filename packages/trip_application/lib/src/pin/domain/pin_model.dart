import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

/// Épingle flottante : un marqueur posé librement sur la carte, non ancré
/// à la route.
sealed class PinFields implements HasId {
  @override
  PinId get id;
  String get title;
  String get description;
  LatLng get position;
}

typedef PinId = Id<PinFields>;

/// Pin confirmé par le serveur.
final class PinRemoteModel implements PinFields {
  const PinRemoteModel({
    required this.id,
    required this.position,
    this.title = '',
    this.description = '',
  });

  @override
  final PinId id;
  @override
  final String title;
  @override
  final String description;
  @override
  final LatLng position;

  PinRemoteModel copyWith({
    PinId? id,
    String? title,
    String? description,
    LatLng? position,
  }) => PinRemoteModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    position: position ?? this.position,
  );
}

/// Pin en cours de modification optimiste.
final class PinPatchModel implements Patch<PinRemoteModel>, PinFields {
  const PinPatchModel({
    required this.id,
    required this.position,
    this.title = '',
    this.description = '',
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
    position: fields.position,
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
  final LatLng position;
  @override
  final bool recomputing;
  @override
  final Object? error;

  PinPatchModel copyWith({
    PinId? id,
    String? title,
    String? description,
    LatLng? position,
    bool? recomputing,
    Object? error,
  }) => PinPatchModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    position: position ?? this.position,
    recomputing: recomputing ?? this.recomputing,
    error: error ?? this.error,
  );
}
