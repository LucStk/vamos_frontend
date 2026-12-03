// map/modes/mode_view.dart
import 'package:flutter/widgets.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/map/modes/explore/explore_view.dart';
import 'package:vamos_cartographie/map/modes/place_origin/place_origin_view.dart';
import 'package:vamos_cartographie/map/modes/trip/trip_loading_view.dart';
import 'package:vamos_cartographie/map/modes/trip/trip_view.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/annotation/annotation_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/annotation/annotation_scene.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/plan/select_plan_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/plan/select_plan_scene.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/route/edit_span_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/route/edit_span_scene.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/route/portion_preview_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/route/select_route_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/route/select_route_scene.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/sketch_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/sketch_scene.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/trip_edit_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/trip_edit_view.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/waypoint/waypoint_scene.dart';
import 'package:vamos_cartographie/map/scene/scene_spec.dart';

final class ModeView {
  const ModeView({required this.scene, required this.ui});
  final SceneSpec scene;
  final Widget Function() ui;

  /// Aucune couche propre au mode, aucune UI.
  static const empty = ModeView(
    scene: SceneSpec(layers: []),
    ui: _none,
  );
  static Widget _none() => const SizedBox.shrink();
}

/// Un seul endroit pour savoir ce qu'affiche chaque mode : sa scène, son
/// panneau, et ce que fait le choix d'un résultat de recherche.
///
/// Famille « édition du trip » : tous ses modes passent par [tripEditView],
/// qui garde la même UI (la boîte à outils) ; le reste change avec le mode.
///
/// La clé du panneau dit au dock s'il faut l'échanger en fondu ou seulement le
/// mettre à jour : les trois états de l'outil « Tracer » partagent donc la
/// leur.
ModeView viewFor(AppMode mode) => switch (mode) {
  ExploreMode m => exploreView(m),

  PlaceNewTripOrigin m => placeNewTripOriginView(m),
  PlaceExistingTripOrigin m => placeExistingTripOriginView(m),

  TripLoadingMode m => tripLoadingView(m),
  TripReadyMode m => tripReadyView(m),

  // --- Édition du trip -----------------------------------------------------
  // Aucun outil actif : on voit la route et les étapes, on peut les toucher.
  // Seul panneau de la famille à dépendre des slots, et non du mode.
  TripEditMode m => tripEditView(
    m,
    tripEditScene(m.tripId),
    panel: (slots) => tripEditPanel(m, slots),
    // Un résultat de recherche pose le curseur et abandonne l'étape
    // sélectionnée.
    onSearchPicked: m.placeCursorAt,
  ),
  // Outils. Dans « Tracer », le point cherché devient le curseur, d'où l'on
  // génère une route.
  SketchEdition m => tripEditView(
    m,
    sketchScene(m.tripId),
    panel: (_) => (key: 'sketch', panel: SketchEditionPanel(m)),
    onSearchPicked: CursorActions.place,
  ),
  SketchGenerating m => tripEditView(
    m,
    sketchGeneratingScene(m.tripId),
    panel: (_) => (key: 'sketch', panel: SketchGeneratingPanel(m)),
  ),
  SketchPreviewing m => tripEditView(
    m,
    sketchPreviewScene(m),
    panel: (_) => (key: 'sketch', panel: SketchPreviewPanel(m)),
    onSearchPicked: CursorActions.place,
  ),
  // Viser une portion d'un tracé gardé, pour lui donner sa mobilité.
  SelectPlanMode m => tripEditView(
    m,
    selectPlanScene(m),
    panel: (_) => (key: 'select-plan', panel: SelectPlanPanel(m)),
  ),
  // Actions contextuelles (gestes sur la route).
  SelectRouteMode m => tripEditView(
    m,
    selectRouteScene(m.tripId),
    panel: (_) => (key: 'select-route', panel: SelectRoutePanel(m)),
  ),
  PortionPreviewMode m => tripEditView(
    m,
    portionPreviewScene(m),
    panel: (_) => (key: 'portion', panel: PortionPreviewPanel(m)),
  ),
  EditSpanMode m => tripEditView(
    m,
    editSpanScene(m),
    panel: (_) => (key: 'span', panel: EditSpanPanel(m)),
  ),
  // Annotation de terrain.
  AnnotationMode m => tripEditView(
    m,
    annotationScene(m.tripId),
    panel: (_) => (key: 'annotation', panel: AnnotationPanel(m)),
  ),

  _ => ModeView.empty,
};
