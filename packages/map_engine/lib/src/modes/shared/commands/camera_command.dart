import 'package:domain_core/domain_core.dart';

import 'package:map_engine/src/domain/camera/camera_request.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:trip_application/trip_application.dart';

abstract class CameraCommand extends Command<Done> {
  const CameraCommand();
}

final class ZoomIn extends CameraCommand {
  const ZoomIn(this.position);
  final ScreenOffset position;
  @override
  Future<Done> handle(AppCommandScope scope) async {
    scope.director.submit(
      CameraRequest(ZoomAt(position), priority: CameraPriority.explicit),
    );
    return const Done();
  }
}

final class CameraBack extends CameraCommand {
  const CameraBack();
  @override
  Future<Done> handle(AppCommandScope scope) async {
    scope.director.back();
    return const Done();
  }
}

final class RequestCamera extends CameraCommand {
  const RequestCamera(this.request);
  final CameraRequest request;
  @override
  Future<Done> handle(AppCommandScope scope) async {
    scope.director.submit(request);
    return const Done();
  }
}

/// Cadre la caméra sur l'ensemble d'un voyage, ou sur son départ tant qu'il
/// n'a pas de route.
///
/// Commande partagée : c'est le cadrage de « j'ouvre ce voyage », d'où qu'il
/// vienne (clic sur la carte, voyage choisi dans un profil…). Elle est posée
/// par [TripMode.open] avec `focus: true`, qui l'enchaîne après le
/// chargement du voyage — avant, ses limites ne sont pas encore connues.
final class FocusTrip extends CameraCommand {
  const FocusTrip(this.tripId);
  final TripId tripId;

  /// Zoom minimal sur un voyage qui n'a que son départ : l'échelle d'un
  /// quartier, comme le bouton de la position.
  static const _originZoom = 13.0;

  @override
  Future<Done> handle(AppCommandScope scope) async {
    final route = scope.forTrip(tripId).route;
    if (route == null) return const Done();
    final bounds = route.bounds;
    scope.director.submit(
      CameraRequest(
        // Un voyage qui n'a que son départ n'a pas d'emprise : on centre sur
        // le départ. Sinon tout le tracé, padding choisi par le director.
        route.geometry.isEmpty || bounds == null
            ? FocusPoint(route.startPoint, minZoom: _originZoom)
            : FitBounds(bounds),
        // Un choix de l'utilisateur : passe même s'il a bougé la carte.
        priority: CameraPriority.explicit,
      ),
    );
    return const Done();
  }
}
