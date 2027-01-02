import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/draft/sketch_anchor.dart';
import 'package:path_editor/src/editor/sketch_editor_state.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// Dans quel calque le trait du crayon ira, tel que le doigt est maintenant.
sealed class PencilAim {
  const PencilAim();

  /// Ce que fera le crayon de [state], parmi les tracés gardés [sketches].
  /// Null : il n'est posé nulle part, il part d'où on le tirera.
  static PencilAim? of(SketchEditorState state, List<StoredSketch> sketches) {
    final draft = state.draft;
    if (draft == null) return null;
    StoredSketch? kept(Id<StoredSketch>? id) =>
        sketches.where((s) => s.id == id).firstOrNull;

    // Une cible qui n'est plus gardée (son premier trait annulé) : le trait
    // suivant refera un calque.
    if (kept(draft.target?.sketchId) case final sketch?) {
      return AimContinue(sketch.id);
    }
    final anchor = draft.startAnchor;
    final host = anchor is StoredSketchAnchor ? kept(anchor.sketchId) : null;
    if (anchor is! StoredSketchAnchor || host == null) return const AimNew();
    if (state.trail?.on ?? false) return AimRedraw(host.id);

    final spot = anchor.spot;
    final edge = spot is SketchVertexSpot
        ? host.edges.where((e) => e.id == spot.edgeId).firstOrNull
        : null;
    final atEnd =
        edge != null &&
        spot is SketchVertexSpot &&
        spot.vertex == edge.pointCount - 1;
    // Posé au bout sans avoir rien dessiné, dans la même mobilité : c'est ce
    // bout qu'on saisit, et le trait le prolonge.
    if (atEnd &&
        state.trail == null &&
        draft.points.isEmpty &&
        state.mobility == host.mobility) {
      return AimContinue(host.id);
    }
    return AimNew(from: host.id, atEnd: atEnd);
  }
}

/// Le trait prolonge le calque [sketchId].
final class AimContinue extends PencilAim {
  const AimContinue(this.sketchId);
  final Id<StoredSketch> sketchId;

  @override
  bool operator ==(Object other) =>
      other is AimContinue && other.sketchId == sketchId;

  @override
  int get hashCode => Object.hash(AimContinue, sketchId);
}

/// Le trait redessine une portion du calque [sketchId].
final class AimRedraw extends PencilAim {
  const AimRedraw(this.sketchId);
  final Id<StoredSketch> sketchId;

  @override
  bool operator ==(Object other) =>
      other is AimRedraw && other.sketchId == sketchId;

  @override
  int get hashCode => Object.hash(AimRedraw, sketchId);
}

/// Le trait fait un calque neuf. Il part du calque [from], s'il y en a un : à
/// son bout ([atEnd]), ou d'un point de sa ligne.
final class AimNew extends PencilAim {
  const AimNew({this.from, this.atEnd = false});
  final Id<StoredSketch>? from;
  final bool atEnd;

  @override
  bool operator ==(Object other) =>
      other is AimNew && other.from == from && other.atEnd == atEnd;

  @override
  int get hashCode => Object.hash(AimNew, from, atEnd);
}
