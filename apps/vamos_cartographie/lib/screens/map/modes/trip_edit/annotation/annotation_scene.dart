import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/annotation_point_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

/// Scène du mode annotation : la route en fond, le curseur de placement
/// et la position de l'utilisateur.
SceneSpec annotationScene(TripId tripId) => SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(annotationPointItemProvider(cam))],
    (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
    (ref, cam) => ref.watch(allSegmentItemProvider(tripId, cam)),
  ],
);
