import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/layers/layer_editor.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// Un geste sur les tracés gardés : les seuls tracés qu'il a touchés, avant
/// et après.
///
/// Des photos plutôt que des actions à rejouer : le crayon et la gomme
/// touchent le même graphe de façons très différentes, et revenir en arrière
/// n'a alors qu'à remettre une photo sur l'appareil.
final class SketchStep {
  const SketchStep(this.changes, {this.layers});

  /// Les tracés qui diffèrent entre [before] et [after], tous les tracés du
  /// voyage de part et d'autre. Vide si le geste n'a rien changé.
  factory SketchStep.between(
    List<StoredSketch> before,
    List<StoredSketch> after,
  ) {
    final was = {for (final p in before) p.id: p};
    final now = {for (final p in after) p.id: p};
    return SketchStep([
      for (final id in {...was.keys, ...now.keys})
        if (!_sameContent(was[id], now[id])) Change(was[id], now[id]),
    ]);
  }

  final List<Change<StoredSketch>> changes;

  /// Les calques (rangement, compositions, dossiers) qui ont changé dans le
  /// même geste : une branche défaite avec ses calques. Null s'ils n'ont pas
  /// bougé.
  final LayerChange? layers;

  bool get isEmpty => changes.isEmpty && layers == null;

  /// Le même pas, avec [layers] en plus.
  SketchStep along(LayerChange? layers) =>
      layers == null ? this : SketchStep(changes, layers: layers);
}

/// Même tracé, à la date de modification près.
bool _sameContent(StoredSketch? a, StoredSketch? b) {
  if (a == null || b == null) return a == b;
  String text(StoredSketch p) =>
      jsonEncode({...p.toJson()}..remove('updatedAt'));
  return text(a) == text(b);
}

/// L'historique où `SketchEditor` range ses pas, et la file où passent ses
/// écritures. Celui qui monte l'éditeur le fournit (pour l'app, l'historique
/// du voyage), et lui seul sait rejouer un pas : il rend la main à
/// `SketchEditor.replaySketch`.
abstract interface class SketchRecorder {
  /// Fait [work] après tout ce qui est déjà en file.
  void after(Future<void> Function() work);

  /// Retient [step], tout de suite.
  void recordSketches(SketchStep step);

  /// Oublie ce qu'on pouvait annuler et rétablir.
  void forget();

  /// Ce qui est en file.
  Future<void> get settled;
}
