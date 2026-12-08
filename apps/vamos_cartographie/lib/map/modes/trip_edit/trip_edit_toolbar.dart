import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/mobility_type_display.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/ui/chrome/sheets/sheet_metrics.dart';

/// La barre d'outils de l'édition du voyage, en bas de l'écran :
///
/// - **←** revient à la lecture du voyage, telle qu'on l'avait quittée ;
/// - **le crayon** se pose au bout de la route (sur le départ s'il n'y en a
///   pas encore) et ouvre le choix de la mobilité ;
/// - **la gomme** efface les tracés gardés là où l'on frotte ; la reprendre
///   la repose ;
/// - **Annuler / Rétablir**, sur ce qu'ont fait le crayon et la gomme.
class TripEditToolbar extends ConsumerStatefulWidget {
  const TripEditToolbar(this.mode, {super.key});

  final TripMode mode;

  @override
  ConsumerState<TripEditToolbar> createState() => _TripEditToolbarState();
}

class _TripEditToolbarState extends ConsumerState<TripEditToolbar> {
  /// La boîte de mobilité se referme seule au bout de ce temps.
  static const _boxLifetime = Duration(seconds: 3);

  final _box = OverlayPortalController();

  /// Un appui dans la boîte ou sur le crayon n'est pas un appui « ailleurs ».
  final _boxGroup = Object();

  Timer? _boxTimer;

  TripId get _tripId => widget.mode.tripId;

  @override
  void dispose() {
    _boxTimer?.cancel();
    super.dispose();
  }

  void _openBox() {
    _box.show();
    _boxTimer?.cancel();
    _boxTimer = Timer(_boxLifetime, _closeBox);
  }

  void _closeBox() {
    _boxTimer?.cancel();
    if (mounted && _box.isShowing) _box.hide();
  }

  /// Retour : vers la lecture, en abandonnant l'outil ouvert. Sans outil,
  /// `back` refermerait d'abord le panneau ; la flèche, elle, sort.
  Transition get _leave => switch (widget.mode) {
    final TripEditMode m => m.exit,
    final m => m.closeTool,
  };

  /// Le crayon : déjà en main, on rouvre seulement le choix de la mobilité ;
  /// sinon il se pose au bout de la route, ou sur le départ.
  void _pencil() {
    if (widget.mode is! SketchToolMode) {
      ref.applyTransition(_takePencil());
    }
    _openBox();
  }

  Transition _takePencil() {
    final route = ref.read(routeStoreProvider(_tripId)).route?.current;
    // Rien de chargé : l'outil s'ouvre, on tire depuis la route à la main.
    if (route == null) return Transition.to(SketchEdition(_tripId));

    final camera = ref.read(mapCameraProvider);
    final hasRoute = route.geometry.isNotEmpty;
    final at = hasRoute ? route.geometry.last : route.startPoint;
    return SketchEdition.startFromCursor(
      _tripId,
      HitObject<RouteElements>(
        object: hasRoute ? MapTripEnd(_tripId) : MapTripStart(_tripId),
        point: camera.latLngToWorldOffset(at),
      ),
      originOnly: !hasRoute,
    );
  }

  /// La gomme : prise, ou reposée si elle est déjà en main.
  void _eraser() {
    _closeBox();
    ref.applyTransition(
      widget.mode is SketchErasing
          ? Transition.to(TripEditMode(_tripId))
          : Transition.to(SketchErasing(_tripId)),
    );
  }

  void _chooseMobility(MobilityType type) {
    ref.applyTransition(editingPlan(_tripId, (s) => s.chooseMobility(type)));
    _closeBox();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(currentPlanProvider.select((s) => s.history));
    // Pendant un aperçu, la route proposée vient du tracé tel qu'il est :
    // revenir en arrière la laisserait parler d'autre chose.
    final travels = widget.mode is! SketchPreviewing;
    final pencilInHand = widget.mode is SketchToolMode;
    // Lu ici et non dans la boîte : elle est construite hors de ce build.
    final mobility = ref.watch(sketchMobilityTypeProvider);
    final scheme = Theme.of(context).colorScheme;

    Widget tool({
      required IconData icon,
      required String tooltip,
      required VoidCallback? onPressed,
      bool active = false,
    }) => IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      isSelected: active,
      style: IconButton.styleFrom(
        backgroundColor: active ? scheme.secondaryContainer : null,
        foregroundColor: active ? scheme.onSecondaryContainer : null,
      ),
      icon: Icon(icon),
    );

    return Material(
      elevation: kSheetElevation,
      color: scheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            tool(
              icon: Icons.adaptive.arrow_back,
              tooltip: 'Retour au voyage',
              onPressed: () => ref.applyTransition(_leave),
            ),
            const SizedBox(height: 32, child: VerticalDivider()),
            // Le crayon et sa boîte : la boîte flotte au-dessus de lui, et un
            // appui sur l'un ou l'autre ne compte pas comme « ailleurs ».
            TapRegion(
              groupId: _boxGroup,
              child: OverlayPortal.overlayChildLayoutBuilder(
                controller: _box,
                overlayChildBuilder: (_, info) => _MobilityBox(
                  pencil: info,
                  group: _boxGroup,
                  selected: mobility,
                  onChosen: _chooseMobility,
                  onTapOutside: _closeBox,
                ),
                child: tool(
                  icon: Icons.edit,
                  tooltip: 'Crayon',
                  active: pencilInHand,
                  onPressed: _pencil,
                ),
              ),
            ),
            tool(
              icon: Icons.auto_fix_normal,
              tooltip: 'Gomme',
              active: widget.mode is SketchErasing,
              onPressed: _eraser,
            ),
            const Spacer(),
            tool(
              icon: Icons.undo,
              tooltip: 'Annuler',
              onPressed: travels && history.canUndo
                  ? () => ref.applyTransition(
                      editingPlan(_tripId, (s) => s.undo()),
                    )
                  : null,
            ),
            tool(
              icon: Icons.redo,
              tooltip: 'Rétablir',
              onPressed: travels && history.canRedo
                  ? () => ref.applyTransition(
                      editingPlan(_tripId, (s) => s.redo()),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Le choix de la mobilité du crayon, au-dessus de lui. Un appui ailleurs le
/// referme, sans être retenu : on peut aussitôt tracer sur la carte.
class _MobilityBox extends StatelessWidget {
  const _MobilityBox({
    required this.pencil,
    required this.group,
    required this.selected,
    required this.onChosen,
    required this.onTapOutside,
  });

  /// Où se trouve le crayon dans l'overlay.
  final OverlayChildLayoutInfo pencil;
  final Object group;
  final MobilityType selected;
  final ValueChanged<MobilityType> onChosen;
  final VoidCallback onTapOutside;

  /// Écart entre la boîte et le crayon, et avec le bord de l'écran.
  static const _gap = 12.0;
  static const _margin = 8.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final corner = MatrixUtils.transformPoint(
      pencil.childPaintTransform,
      Offset.zero,
    );

    // Une pile vide par ailleurs : seule la boîte reçoit les appuis.
    return Stack(
      children: [
        Positioned(
          left: math.max(_margin, corner.dx - _margin),
          bottom: pencil.overlaySize.height - corner.dy + _gap,
          child: _box(scheme),
        ),
      ],
    );
  }

  Widget _box(ColorScheme scheme) => TapRegion(
    groupId: group,
    onTapOutside: (_) => onTapOutside(),
    child: Material(
      elevation: 6,
      color: scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final style in MobilityTypeStyle.values)
              IconButton(
                tooltip: style.label,
                onPressed: () => onChosen(style.type),
                isSelected: style.type == selected,
                style: IconButton.styleFrom(
                  backgroundColor: style.type == selected
                      ? style.color.withValues(alpha: 0.18)
                      : null,
                ),
                icon: Icon(style.icon, color: style.color),
              ),
          ],
        ),
      ),
    ),
  );
}
