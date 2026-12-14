import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/spans/route_span.dart';

part 'mobility_span.freezed.dart';

/// Piste modalité : ce que l'utilisateur appelle une section. Couvre toute la
/// route. Elle vient des calques dont la route est faite.
sealed class MobilitySpanFields implements RouteSpanFields {
  MobilityType get mobilityType;

  /// Plus précis que `SpanId` : c'est la clé de la collection de la piste.
  /// Reste utilisable partout où un `SpanId` est attendu (ancres), car
  /// `Id<MobilitySpanFields>` est un sous-type de `Id<RouteSpanFields>`.
  @override
  MobilitySpanId get id;
}

typedef MobilitySpanId = Id<MobilitySpanFields>;

@freezed
abstract class MobilitySpanRemoteModel
    with _$MobilitySpanRemoteModel
    implements MobilitySpanFields {
  const factory MobilitySpanRemoteModel({
    required MobilitySpanId id,
    required int startIndex,
    // Pas de valeur par défaut : la piste est totale, le serveur envoie
    // toujours une modalité. Un défaut masquerait un mapping oublié.
    required MobilityType mobilityType,
    double? lengthM,
  }) = _MobilitySpanRemoteModel;

  const MobilitySpanRemoteModel._();

  factory MobilitySpanRemoteModel.fromFields(MobilitySpanFields fields) {
    return MobilitySpanRemoteModel(
      id: fields.id,
      startIndex: fields.startIndex,
      mobilityType: fields.mobilityType,
      lengthM: fields.lengthM,
    );
  }
}

/// Modification optimiste d'un span de modalité : la route suit ses calques
/// avant le serveur (`derivedFromLayers`).
///
/// Le serveur renvoie ensuite ses spans avec de NOUVEAUX ids. Réconcilier par
/// `startIndex`, pas par id.
@freezed
abstract class MobilitySpanPatchModel
    with _$MobilitySpanPatchModel
    implements Patch<MobilitySpanRemoteModel>, MobilitySpanFields {
  @Implements<Patch<MobilitySpanRemoteModel>>()
  const factory MobilitySpanPatchModel.internal({
    required MobilitySpanId id,
    required int startIndex,
    required MobilityType mobilityType,
    double? lengthM,
    @Default(false) bool recomputing,
    Object? error,
  }) = _MobilitySpanPatchModel;

  const MobilitySpanPatchModel._();

  factory MobilitySpanPatchModel.fromFields(
    MobilitySpanFields fields, {
    bool recomputing = false,
    Object? error,
  }) {
    return MobilitySpanPatchModel.internal(
      id: fields.id,
      startIndex: fields.startIndex,
      mobilityType: fields.mobilityType,
      lengthM: fields.lengthM,
      recomputing: recomputing,
      error: error,
    );
  }

  factory MobilitySpanPatchModel({
    MobilitySpanId? id,
    required int startIndex,
    required MobilityType mobilityType,
    double? lengthM,
    bool recomputing = false,
    Object? error,
  }) {
    return MobilitySpanPatchModel.internal(
      id: id ?? Id.generate(),
      startIndex: startIndex,
      mobilityType: mobilityType,
      lengthM: lengthM,
      recomputing: recomputing,
      error: error,
    );
  }
}
