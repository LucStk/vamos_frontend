import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch_trace/sketch_segment_item.dart';
import 'package:path_editor/path_editor.dart';

/// Une arête d'un tracé gardé, dessinée en croquis : le style hachuré dit que
/// ce n'est pas encore de la route.
///
/// Un peu plus fine que le tracé en cours, qui est la version vivante de la
/// même chose. Désignée, elle s'épaissit.
///
/// [muted] : en lecture du voyage, ce n'est qu'un fond. Grise et
/// transparente, sans la couleur de sa mobilité, et le doigt ne la voit pas :
/// on ne la touche que dans l'édition.
final class StoredSketchItem extends LineItem {
  StoredSketchItem({
    required this.object,
    required this.worldSegments,
    required this.mobility,
    required this.source,
    required this.polyline,
    this.focused = false,
    this.muted = false,
  });

  @override
  final MapSketchEdge object;

  @override
  final List<WorldSegment> worldSegments;

  /// La mobilité de cette portion : une arête peut en changer en route.
  final MobilityType mobility;

  /// D'où vient la géométrie de cette portion : le motif de tirets le dit,
  /// comme pour le tracé en cours.
  final GeometrySource source;

  /// L'arête entière, pas seulement cette portion : les positions que le doigt
  /// vise doivent être celles qu'indexent les pistes.
  final RoutePolyline polyline;

  /// Désignée depuis la barre des calques : épaissie comme si on l'avait
  /// touchée.
  final bool focused;

  /// Voir la documentation de la classe.
  final bool muted;

  @override
  bool isHitAt(WorldOffset p, double zoomScale) =>
      !muted && super.isHitAt(p, zoomScale);

  @override
  HitDetail? hitDetail(WorldOffset p) => RouteHitDetail(polyline.project(p));

  @override
  DragDetail? dragDetail(WorldOffset p) => RouteDragDetail(polyline.project(p));

  @override
  ScreenLength get visualRadius => 2.5.px;

  /// Large : on la désigne au doigt, et elle est fine.
  @override
  ScreenLength get hitRadius => 16.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => SketchSegmentStyle.build(
    path,
    // Le moteur a déjà lissé le poids : il n'y a qu'à composer.
    radius: muted
        ? 2.5.px
        : (2.5 +
                  2 *
                      (focused
                          ? 1.0
                          : context.weights[VisualTrait.selected]))
              .px,
    time: context.time,
    // Sans teinte, le style rend son gris transparent.
    tint: muted ? null : MobilityAppearances.of(mobility).color,
    source: source,
  );
}
