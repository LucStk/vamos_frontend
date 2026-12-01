import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';

import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:trip_application/trip_application.dart';

sealed class AnnotationCommand<R extends Object> extends Command<R> {
  const AnnotationCommand();
}

/// Crée une annotation de terrain sur la carte.
final class CreateAnnotation
    extends AnnotationCommand<Either<Failure, MapAnnotation>> {
  const CreateAnnotation({
    required this.tripId,
    required this.annotationType,
    required this.point,
    this.description = '',
  });
  final TripId tripId;
  final AnnotationType annotationType;
  final WorldOffset point;
  final String description;

  @override
  Future<Either<Failure, MapAnnotation>> handle(AppCommandScope h) async {
    final latLng = h.camera.worldOffsetToLatLng(point);
    final geometry = PointAnnotation(latLng);

    // TODO(codegen): câbler le datasource annotation après build_runner.
    // Pour l'instant, le handler retourne une erreur claire.
    return Left(UnexpectedFailure(
      message: 'Annotation non câblée (en attente de codegen)',
    ));

    // Quand le datasource sera prêt :
    // return h.forTrip(tripId).annotationEditor.create(
    //   annotationType: annotationType,
    //   geometry: geometry,
    //   description: description,
    // );
  }
}
