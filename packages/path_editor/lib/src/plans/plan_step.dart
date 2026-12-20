import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';
import 'package:path_editor/src/layers/layer_editor.dart';

/// Un geste sur les plans gardés : les seuls plans qu'il a touchés, avant
/// et après.
///
/// Des photos plutôt que des actions à rejouer : le crayon et la gomme
/// touchent le même graphe de façons très différentes, et revenir en arrière
/// n'a alors qu'à remettre une photo sur l'appareil.
final class PlanStep {
  const PlanStep(this.changes, {this.layers});

  /// Les plans qui diffèrent entre [before] et [after], tous les plans du
  /// voyage de part et d'autre. Vide si le geste n'a rien changé.
  factory PlanStep.between(
    List<StoredSketch> before,
    List<StoredSketch> after,
  ) {
    final was = {for (final p in before) p.id: p};
    final now = {for (final p in after) p.id: p};
    return PlanStep([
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
  PlanStep along(LayerChange? layers) =>
      layers == null ? this : PlanStep(changes, layers: layers);
}

/// Même tracé, à la date de modification près.
bool _sameContent(StoredSketch? a, StoredSketch? b) {
  if (a == null || b == null) return a == b;
  String text(StoredSketch p) =>
      jsonEncode({...p.toJson()}..remove('updatedAt'));
  return text(a) == text(b);
}

/// L'historique où `PlanEditor` range ses pas, et la file où passent ses
/// écritures. Celui qui monte l'éditeur le fournit (pour l'app, l'historique
/// du voyage), et lui seul sait rejouer un pas : il rend la main à
/// `PlanEditor.replayPlan`.
abstract interface class PlanRecorder {
  /// Fait [work] après tout ce qui est déjà en file.
  void after(Future<void> Function() work);

  /// Retient [step], tout de suite.
  void recordPlans(PlanStep step);

  /// Oublie ce qu'on pouvait annuler et rétablir.
  void forget();

  /// Ce qui est en file.
  Future<void> get settled;
}
