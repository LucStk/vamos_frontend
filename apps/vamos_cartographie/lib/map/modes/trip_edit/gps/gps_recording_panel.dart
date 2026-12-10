import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/modes/shared/mobility_type_menu.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/gps/gps_confrontation_dialog.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/gps/gps_location_feed.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau de l'enregistrement GPSt
///
/// Affiche le nombre de points enregistrés, le sélecteur de mobilité, et les
/// boutons Valider / Annuler.
@Dependencies([modeSelection, ModeMachine])
class GpsRecordingPanel extends ConsumerWidget {
  const GpsRecordingPanel(this.mode, {super.key});

  final GpsRecordingMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trace = ref.watch(modeSlotProvider(gpsTraceSlot));
    final mobilityType = ref.watch(sketchMobilityTypeProvider);

    // Active le flux GPS → chaque position est ajoutée à la trace.
    ref.watch(gpsLocationFeedProvider);

    // La trace est en route vers le serveur : plus rien à toucher d'ici sa
    // réponse. Le flux reste branché au-dessus : la localisation n'a pas à
    // s'arrêter et repartir pour un envoi.
    if (ref.watch(modeBusyProvider)) {
      return const WaitingPanel('Enregistrement de la trace…');
    }

    final pointCount = trace?.length ?? 0;
    final canCommit = trace != null && trace.hasSegment;

    // Route existante : on proposera la réconciliation au lieu du commit direct.
    final geometry = ref.watch(
      routeStoreProvider(mode.tripId)
          .select((s) => s.route?.current.geometry),
    );
    final hasRoute = geometry != null && geometry.length >= 2;

    return ToolPanel(
      error: mode.failure?.message,
      hint: pointCount == 0
          ? 'Enregistrement GPS en cours…'
          : '$pointCount points enregistrés',
      settings: [
        MobilityTypeMenu(
          selected: mobilityType,
          onChanged: (type) => ref.applyTransition(
            editingPlan(mode.tripId, (s) => s.chooseMobility(type)),
          ),
        ),
      ],
      trailing: [
        ToolAction(
          icon: Icons.delete_outline,
          label: 'Annuler',
          destructive: true,
          onPressed: () => ref.applyTransition(mode.discard()),
          confirmation: pointCount > 0
              ? const ToolConfirmation(
                  title: "Annuler l'enregistrement ?",
                  message: 'La trace GPS sera perdue.',
                  confirmLabel: "Annuler l'enregistrement",
                )
              : null,
        ),
      ],
      // La trace en calque : la route ne change pas, la trace se confronte à
      // l'itinéraire suivi.
      secondary: ToolAction(
        icon: Icons.layers_outlined,
        label: 'En calque',
        onPressed: canCommit
            ? () async {
                final kept = await recordGpsLayer(
                  ref,
                  context,
                  mode.tripId,
                  trace.points,
                );
                if (kept) ref.applyTransition(mode.discard());
              }
            : null,
      ),
      primary: ToolAction(
        icon: Icons.check,
        label: 'Enregistrer',
        onPressed: canCommit
            ? () {
                if (hasRoute) {
                  _enterReconciliation(ref, trace, mobilityType, geometry);
                } else {
                  ref.applyTransition(mode.commit(mobilityType));
                }
              }
            : null,
      ),
    );
  }

  /// Projette les extrémités de la trace GPS sur la route existante et entre
  /// en mode réconciliation.
  ///
  /// Si la trace est trop loin de la route (> 500 m aux deux bouts), on
  /// reste sur le commit direct (ajout à la fin).
  void _enterReconciliation(
    WidgetRef ref,
    GpsTrace trace,
    MobilityType mobilityType,
    List<LatLng> geometry,
  ) {
    const maxSnapDistanceM = 500.0;

    final startProj = closestPointOnPolyline(trace.points.first, geometry);
    final endProj = closestPointOnPolyline(trace.points.last, geometry);

    // Trop loin aux deux extrémités : commit direct.
    if (startProj.distanceMeters > maxSnapDistanceM &&
        endProj.distanceMeters > maxSnapDistanceM) {
      ref.applyTransition(mode.commit(mobilityType));
      return;
    }

    // Positions continues sur la polyline (même repère que RouteSelection).
    final startPos = _continuousPosition(startProj, geometry);
    final endPos = _continuousPosition(endProj, geometry);

    // Résout les ancres dans les spans de mobilité.
    final spans = ref.read(mobilitySpansProvider(mode.tripId));
    final anchors = portionAnchors(
      geometry: geometry,
      mobilitySpans: spans,
      from: startPos,
      to: endPos,
    );

    if (anchors == null) {
      // Pas de spans : commit direct.
      ref.applyTransition(mode.commit(mobilityType));
      return;
    }

    ref.applyTransition(
      Transition.to(
        GpsReconciliationMode(
          mode.tripId,
          mobilityType: mobilityType,
          startAnchor: anchors.start,
          endAnchor: anchors.end,
        ),
      ),
    );
  }
}

/// Position continue (même repère que [RouteSelection]) d'un point projeté
/// sur la polyline de la route.
double _continuousPosition(
  ClosestPointResult proj,
  List<LatLng> geometry,
) {
  final a = geometry[proj.segmentIndex];
  final b = geometry[proj.segmentIndex + 1];
  final t = projectScalarOnSegment(
    px: proj.point.longitude,
    py: proj.point.latitude,
    ax: a.longitude,
    ay: a.latitude,
    bx: b.longitude,
    by: b.latitude,
  );
  return proj.segmentIndex + t;
}
