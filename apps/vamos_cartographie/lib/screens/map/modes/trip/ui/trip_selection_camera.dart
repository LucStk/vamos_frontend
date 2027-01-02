import 'dart:math';

import 'package:domain_core/domain_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/day/providers/day_providers.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/data/trip/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/screens/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/helpers/section_slice.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog.dart';

/// Marge laissée autour de ce qu'on cadre, en pixels. Large : une route
/// cadrée au ras du bord se lit mal, et son tracé passe souvent juste à côté
/// de ce que les bornes mesurent.
const _margin = 40.0;

/// Marge latérale, un peu plus large encore : c'est là que les boutons de la
/// carte et les bords arrondis des fiches mordent.
const _sideMargin = 56.0;

/// Étendue minimale d'un cadrage, en degrés (environ 400 m) : un jour presque
/// droit ne zoome pas à l'infini.
const _minSpan = 0.004;

/// Hauteur de carte toujours gardée entre les marges, en pixels : sur un écran
/// bas, la barre du haut et une fiche ne laisseraient rien où cadrer.
const _minVisible = 80.0;

/// Les marges de cadrage quand le bas de l'écran est couvert sur [covered] px
/// (une fiche posée, le bouton de la fiche repliée) et le haut sur
/// [coveredTop] px (la barre du voyage) : la carte n'est visible qu'entre les
/// deux, c'est là qu'on cadre. Par défaut, une fiche à sa hauteur d'ouverture
/// et la seule zone sûre en haut.
MapEdgeInsets selectionFramePadding(
  BuildContext context, {
  double? covered,
  double? coveredTop,
}) {
  final media = MediaQuery.of(context);
  final height = media.size.height;
  // Même calcul que [InfoDialog] : la place qui reste entre la zone sûre et
  // ses marges.
  final available = height - media.padding.vertical - 2 * kInfoDialogMargin;
  covered ??=
      media.padding.bottom +
      kInfoDialogMargin +
      available * kPartialDialogHeightFactor;
  final bottom = min(covered + _margin, height * 0.7);
  return MapEdgeInsets.only(
    left: _sideMargin,
    right: _sideMargin,
    top: min(
      (coveredTop ?? media.padding.top) + _margin,
      max(0, height - bottom - _minVisible),
    ),
    bottom: bottom,
  );
}

/// La dernière sélection dont le cadrage a choisi le zoom.
///
/// Écrit à la main (pas de génération) : un simple porteur, que personne
/// n'observe. Il survit aux changements de mode, là où l'état des widgets de
/// l'interface est refait.
class _ZoomedOn {
  MapObject? value;
}

final _zoomedOnProvider = Provider<_ZoomedOn>((ref) => _ZoomedOn());

/// Note [selected] comme cadrée, et dit si son zoom avait déjà été choisi.
///
/// Seul le premier cadrage d'une sélection choisit le zoom, celui qui suit le
/// choix de l'utilisateur. Les suivants n'en font plus que du panoramique :
/// redimensionner la fiche, ou passer par un outil et revenir, ne doit pas
/// défaire le zoom que l'utilisateur a pu régler entre-temps.
bool zoomAlreadyChosenFor(WidgetRef ref, MapObject? selected) {
  final zoomed = ref.read(_zoomedOnProvider);
  if (zoomed.value == selected) return true;
  zoomed.value = selected;
  return false;
}

/// Cadre la caméra sur [selected] : tout le voyage (sa fiche ouverte), la
/// portion de route d'un jour ou d'un morceau ; pour un waypoint, elle le
/// centre. Sans effet pour le reste.
///
/// Avec [keepZoom], le zoom n'est pas touché : la caméra ne fait que se
/// déplacer pour amener ce qu'on cadre au milieu de la carte restée visible.
/// C'est ce qu'il faut dès que le cadrage ne suit pas un choix de l'objet à
/// voir — fiche redimensionnée, retour d'un outil — car le niveau de zoom est
/// alors celui que l'utilisateur a réglé lui-même. Un waypoint ne change
/// jamais le zoom, de toute façon.
void frameSelection(
  WidgetRef ref,
  TripId tripId,
  MapObject? selected, {
  required MapEdgeInsets padding,
  bool keepZoom = false,
}) {
  final bounds = switch (selected) {
    MapTrip() => ref.read(routeStoreProvider(tripId)).route?.current.bounds,
    MapDaySegment(:final endsAt) => _dayBounds(ref, tripId, endsAt),
    MapDayRun(:final endsAt, :final spanId) => _runBounds(
      ref,
      tripId,
      endsAt,
      spanId,
    ),
    _ => null,
  };

  final CameraTarget? target;
  if (selected is MapWaypoint) {
    final position = ref.read(waypointProvider(tripId, selected.id)).position;
    target = _panTo(ref, position, padding);
  } else if (bounds == null) {
    target = null;
  } else {
    target = keepZoom
        ? _panTo(ref, bounds.center, padding)
        : FitBounds(bounds, padding: padding);
  }
  if (target == null) return;

  ref
      .read(cameraDirectorProvider)
      // Un choix de l'utilisateur : passe même après qu'il a bougé la carte.
      .submit(CameraRequest(target, priority: CameraPriority.explicit));
}

/// Ce que la barre d'outils de l'édition et le rail des calques couvrent du
/// bas de l'écran, zone sûre non comprise.
const _editChromeHeight = 140.0;

/// Cadre la caméra sur toute l'emprise du voyage, tracés compris
/// ([tripExtent]), en entrant dans l'édition : la carte au-dessus de la
/// barre d'outils.
///
/// Les tracés sont attendus, ils ne sont pas lus avant l'édition ; s'ils ne
/// viennent pas, la route seule est cadrée.
Future<void> frameTripForEditing(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
) async {
  // Tout se lit avant d'attendre : l'interface qui appelle est remplacée
  // par celle de l'édition, et son `ref` avec elle.
  final padding = selectionFramePadding(
    context,
    covered: MediaQuery.paddingOf(context).bottom + _editChromeHeight,
  );
  final director = ref.read(cameraDirectorProvider);
  final route = ref.read(routeStoreProvider(tripId)).route?.current;
  final loading = ref.read(storedSketchesProvider(tripId).future);
  List<StoredSketch> sketches;
  try {
    sketches = await loading;
  } on Object catch (e) {
    debugPrint('Tracés illisibles, cadrage sur la route seule : $e');
    sketches = const [];
  }
  final bounds = _withMinSpan(tripExtent(route, sketches));
  if (bounds == null) return;
  director.submit(
    CameraRequest(
      FitBounds(bounds, padding: padding),
      priority: CameraPriority.explicit,
    ),
  );
}

/// Amène [position] au milieu de la partie de la carte que la fiche laisse
/// libre (et non au milieu de l'écran, qu'elle recouvre en partie), sans
/// toucher au zoom.
CameraTarget _panTo(WidgetRef ref, LatLng position, MapEdgeInsets padding) {
  final camera = ref.read(mapCameraProvider);

  // Le point doit finir à `dy` pixels au-dessus du centre de l'écran. Ce
  // décalage, vu depuis la carte (rotation comprise), est le vecteur monde
  // entre le centre de l'écran et le point `dy` plus bas ; on l'ajoute au
  // point pour obtenir le centre à viser.
  final dy = (padding.bottom - padding.top) / 2;
  final center = camera.screenCenter;
  final shift =
      camera.screenToWorld(ScreenOffset(center.value + Offset(0, dy))) -
      camera.screenToWorld(center);
  final target = camera.worldOffsetToLatLng(
    camera.latLngToWorldOffset(position) + shift,
  );
  return PanTo(target);
}

List<LatLng>? _geometry(WidgetRef ref, TripId tripId) =>
    ref.read(routeStoreProvider(tripId)).route?.current.geometry;

MapLatLngBounds? _dayBounds(WidgetRef ref, TripId tripId, WaypointId? endsAt) {
  final day = ref.read(routeDayProvider(tripId, endsAt));
  final geometry = _geometry(ref, tripId);
  if (day == null || geometry == null) return null;
  return _boundsOf(sliceBetweenPositions(geometry, day.from, day.to));
}

MapLatLngBounds? _runBounds(
  WidgetRef ref,
  TripId tripId,
  WaypointId? endsAt,
  SpanId spanId,
) {
  final geometry = _geometry(ref, tripId);
  final run = ref
      .read(dayRunsProvider(tripId, endsAt))
      ?.runs
      .where((r) => r.mobilityId == spanId)
      .firstOrNull;
  if (run == null || geometry == null) return null;
  return _boundsOf(
    sliceBetweenPositions(geometry, run.range.from, run.range.to),
  );
}

MapLatLngBounds? _boundsOf(List<LatLng>? points) {
  if (points == null || points.isEmpty) return null;
  return _withMinSpan(MapLatLngBounds.fromPoints(points));
}

MapLatLngBounds? _withMinSpan(MapLatLngBounds? b) {
  if (b == null) return null;
  // Étendue minimale, centrée sur les points.
  final lat = max(b.north - b.south, _minSpan);
  final lng = max(b.east - b.west, _minSpan);
  final center = b.center;
  return MapLatLngBounds(
    north: center.latitude + lat / 2,
    south: center.latitude - lat / 2,
    east: center.longitude + lng / 2,
    west: center.longitude - lng / 2,
  );
}
