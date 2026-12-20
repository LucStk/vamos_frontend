import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/trip/presentation/mobility_type_display.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:path_editor/path_editor.dart';

/// La barre d'outils de l'édition du voyage, en bas de l'écran :
///
/// - **←** revient à la lecture du voyage, telle qu'on l'avait quittée ;
/// - **le crayon** se pose au bout de la route (sur le départ s'il n'y en a
///   pas encore). Sa boîte s'ouvre à sa droite : la mobilité en cours (la
///   toucher ouvre le choix des mobilités) et la baguette, qui recale la
///   dernière portion du tracé sur les voies. Le reprendre le repose et
///   referme sa boîte ;
/// - **les lignes**, à côté du crayon, posent une ligne point par point,
///   n'importe où. Leur boîte porte, comme celle du crayon, la mobilité des
///   lignes à venir. Les reprendre les repose ;
/// - **la gomme** efface les tracés gardés là où l'on frotte. La reprendre la
///   repose ;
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

  /// Le choix des mobilités, sous le crayon ou sous les lignes : un par
  /// outil, chacun n'étant attaché qu'à la boîte de son outil.
  final _pencilBox = OverlayPortalController();
  final _linesBox = OverlayPortalController();

  /// Un appui dans la boîte ou sur la mobilité n'est pas un appui « ailleurs ».
  final _boxGroup = Object();

  Timer? _boxTimer;

  TripId get _tripId => widget.mode.tripId;

  /// Le choix des mobilités de l'outil en main.
  OverlayPortalController get _box =>
      widget.mode is SketchLining ? _linesBox : _pencilBox;

  /// Le crayon ou les lignes reposés, d'ici ou d'ailleurs : leur boîte se
  /// referme, et le choix des mobilités avec elle.
  @override
  void didUpdateWidget(TripEditToolbar old) {
    super.didUpdateWidget(old);
    if ((_pencilBox.isShowing && widget.mode is! SketchToolMode) ||
        (_linesBox.isShowing && widget.mode is! SketchLining)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _closeBox());
    }
  }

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
    if (!mounted) return;
    for (final box in [_pencilBox, _linesBox]) {
      if (box.isShowing) box.hide();
    }
  }

  /// Retour : vers la lecture, en abandonnant l'outil ouvert. Sans outil,
  /// `back` refermerait d'abord le panneau ; la flèche, elle, sort.
  Transition get _leave => switch (widget.mode) {
    final TripEditMode m => m.exit,
    final m => m.closeTool,
  };

  /// Le crayon : pris, il se pose au bout de la route, ou sur le départ ;
  /// déjà en main, il est reposé. Un calcul en cours est alors abandonné.
  void _pencil() {
    _closeBox();
    final mode = widget.mode;
    if (mode is! SketchToolMode) {
      ref.applyTransition(_takePencil());
    } else if (ref.read(modeBusyProvider)) {
      ref.applyTransition(mode.closeTool);
    } else {
      ref.applyTransition(Transition.to(TripEditMode(_tripId)));
    }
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

  /// L'outil Lignes : pris, ou reposé s'il est déjà en main.
  void _lines() {
    _closeBox();
    ref.applyTransition(
      widget.mode is SketchLining
          ? Transition.to(TripEditMode(_tripId))
          : Transition.to(SketchLining(_tripId)),
    );
  }

  void _chooseMobility(MobilityType type) {
    ref.applyTransition(editingPlan(_tripId, (s) => s.chooseMobility(type)));
    _closeBox();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(tripHistoryProvider(_tripId));
    final pencilInHand = widget.mode is SketchToolMode;
    // Lu ici et non dans la boîte : elle est construite hors de ce build.
    final mobility = ref.watch(sketchMobilityTypeProvider);
    final scheme = Theme.of(context).colorScheme;

    Widget tool({
      IconData? icon,
      Widget? glyph,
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
      icon: glyph ?? Icon(icon),
    );

    // La mobilité en cours ; le choix des mobilités flotte au-dessus d'elle,
    // et un appui sur l'un ou l'autre ne compte pas comme « ailleurs ».
    Widget mobilityButton(OverlayPortalController box) => TapRegion(
      groupId: _boxGroup,
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: box,
        overlayChildBuilder: (_, info) => _MobilityBox(
          pencil: info,
          group: _boxGroup,
          selected: mobility,
          onChosen: _chooseMobility,
          onTapOutside: _closeBox,
        ),
        child: tool(
          glyph: Icon(
            MobilityTypeStyle.from(mobility).icon,
            color: MobilityTypeStyle.from(mobility).color,
          ),
          tooltip: context.l10n.mobility,
          onPressed: () => box.isShowing ? _closeBox() : _openBox(),
        ),
      ),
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
              tooltip: context.l10n.backToTripTooltip,
              onPressed: () => ref.applyTransition(_leave),
            ),
            const SizedBox(height: 32, child: VerticalDivider()),
            // Le crayon et sa boîte, qui s'ouvre à sa droite tant qu'il est
            // en main.
            _ToolBox(
              open: pencilInHand,
              tool: tool(
                icon: Icons.edit,
                tooltip: context.l10n.toolPencil,
                active: pencilInHand,
                onPressed: _pencil,
              ),
              extras: [mobilityButton(_pencilBox)],
            ),
            // Les lignes, à côté du crayon, et comme lui leur mobilité.
            _ToolBox(
              open: widget.mode is SketchLining,
              tool: tool(
                icon: Icons.polyline,
                tooltip: context.l10n.toolLines,
                active: widget.mode is SketchLining,
                onPressed: _lines,
              ),
              extras: [mobilityButton(_linesBox)],
            ),
            _ToolBox(
              open: widget.mode is SketchErasing,
              tool: tool(
                // Les icônes Material n'ont pas de gomme.
                glyph: const _EraserIcon(),
                tooltip: context.l10n.toolEraser,
                active: widget.mode is SketchErasing,
                onPressed: _eraser,
              ),
              extras: const [],
            ),
            const Spacer(),
            tool(
              icon: Icons.undo,
              tooltip: context.l10n.undo,
              onPressed: history.canUndo
                  ? ref.read(tripHistoryProvider(_tripId).notifier).undo
                  : null,
            ),
            tool(
              icon: Icons.redo,
              tooltip: context.l10n.redo,
              onPressed: history.canRedo
                  ? ref.read(tripHistoryProvider(_tripId).notifier).redo
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// La boîte d'un outil : l'outil, et à sa droite, tant qu'il est en main,
/// ce qui va avec lui. Elle s'ouvre en s'étirant depuis l'outil, et se
/// referme de même.
class _ToolBox extends StatelessWidget {
  const _ToolBox({
    required this.open,
    required this.tool,
    required this.extras,
  });

  final bool open;
  final Widget tool;
  final List<Widget> extras;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: _duration,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: open
            ? scheme.secondaryContainer.withValues(alpha: 0.45)
            : scheme.secondaryContainer.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(24),
      ),
      child: AnimatedSize(
        duration: _duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [tool, if (open) ...extras],
        ),
      ),
    );
  }
}

/// Le choix de la mobilité du crayon ou des lignes, au-dessus de la mobilité
/// en cours. Un appui ailleurs le
/// referme, sans être retenu : on peut aussitôt tracer sur la carte.
class _MobilityBox extends StatelessWidget {
  const _MobilityBox({
    required this.pencil,
    required this.group,
    required this.selected,
    required this.onChosen,
    required this.onTapOutside,
  });

  /// Où se trouve le bouton de la mobilité dans l'overlay.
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
          child: _box(context, scheme),
        ),
      ],
    );
  }

  Widget _box(BuildContext context, ColorScheme scheme) => TapRegion(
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
                tooltip: style.label(context.l10n),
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

/// Une gomme, à la place d'une icône : les icônes Material n'en ont pas.
/// Couleur et taille du thème d'icône, comme une [Icon].
class _EraserIcon extends StatelessWidget {
  const _EraserIcon();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SizedBox.square(
      dimension: theme.size ?? 24,
      child: CustomPaint(
        painter: _EraserPainter(theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

/// Une gomme penchée, sa semelle pleine en bas à gauche, et le trait qu'elle
/// laisse derrière elle. Dessinée sur une grille de 24.
class _EraserPainter extends CustomPainter {
  const _EraserPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 24;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * u
      ..strokeCap = StrokeCap.round;
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 17 * u, height: 8 * u),
      Radius.circular(2 * u),
    );

    canvas
      ..save()
      ..translate(12.5 * u, 10.5 * u)
      ..rotate(-math.pi / 4)
      ..drawRRect(body, stroke)
      ..clipRRect(body)
      ..drawRect(
        Rect.fromLTRB(-8.5 * u, -4 * u, -2.5 * u, 4 * u),
        Paint()..color = color,
      )
      ..restore()
      ..drawLine(Offset(11 * u, 21.5 * u), Offset(21 * u, 21.5 * u), stroke);
  }

  @override
  bool shouldRepaint(_EraserPainter old) => old.color != color;
}
