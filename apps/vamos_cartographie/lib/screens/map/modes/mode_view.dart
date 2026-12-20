// map/modes/mode_view.dart
import 'package:flutter/widgets.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/explore_view.dart';
import 'package:vamos_cartographie/screens/map/modes/place_origin/place_origin_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/trip_loading_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/trip_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/annotation/annotation_panel.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/annotation/annotation_scene.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/sketch_panel.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/sketch_scene.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_panel.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/waypoint/waypoint_scene.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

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
/// mettre à jour.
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
    tripEditScene(m.tripId, handles: true),
    panel: (slots) => tripEditPanel(m, slots),
    // Un résultat de recherche pose le curseur et abandonne l'étape
    // sélectionnée.
    onSearchPicked: m.placeCursorAt,
  ),
  // Outils. Dans « Tracer », le point cherché devient le curseur, d'où l'on
  // génère une route.
  // Le crayon n'a de panneau que pendant un calcul.
  SketchEdition m => tripEditView(
    m,
    sketchScene(m.tripId),
    panel: (slots) =>
        slots.busy ? (key: 'sketch', panel: SketchEditionPanel(m)) : null,
    onSearchPicked: CursorActions.place,
  ),
  // La gomme : la carte de l'édition, sans panneau.
  SketchErasing m => tripEditView(m, erasingScene(m.tripId)),
  // Les lignes : la carte de l'édition et la ligne en cours, sans panneau.
  SketchLining m => tripEditView(m, liningScene(m.tripId)),
  // Annotation de terrain.
  AnnotationMode m => tripEditView(
    m,
    annotationScene(m.tripId),
    panel: (_) => (key: 'annotation', panel: AnnotationPanel(m)),
  ),

  _ => ModeView.empty,
};
