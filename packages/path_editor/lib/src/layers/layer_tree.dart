import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/layers/layer_arrangement.dart';
import 'package:path_editor/src/model/geometry_source.dart';
import 'package:path_editor/src/model/stored_composition.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// Une ligne de l'arbre des calques : un dossier ([LayerFolder]), un
/// assemblage ([StoredComposition]) ou un calque ([StoredSketch]), à sa
/// profondeur. [key] : son chemin depuis le haut, unique même pour un calque
/// montré sous deux assemblages. [parent] : le dossier ou l'assemblage où il
/// est directement, null en haut.
typedef LayerRow = ({Object item, int depth, String key, Object? parent});

extension LayerRowKind on LayerRow {
  /// Un dossier ou un assemblage : il se déplie.
  bool get isBranch => item is LayerFolder || item is StoredComposition;
}

/// L'id brut d'un calque : tracé ou assemblage.
String layerIdOf(Object layer) => switch (layer) {
  StoredSketch p => p.id.value,
  StoredComposition c => c.id.value,
  _ => throw ArgumentError(layer),
};

/// Une trace GPS : un calque d'une ligne, enregistré par la géolocalisation.
bool isGpsTrace(StoredSketch sketch) =>
    sketch.edges.length == 1 &&
    sketch.edges.single.sources.any(
      (s) => s.value == GeometrySource.gpsRecorded,
    );

/// Le numéro d'un calque parmi [all] : il suit sa naissance (l'ordre de son
/// id), pas sa place, et ne change donc pas quand on le range.
int numberByBirth(String id, Iterable<String> all) =>
    all.where((other) => other.compareTo(id) < 0).length + 1;

/// L'arbre des calques, tout déplié : les dossiers (à la place de leur
/// premier calque ; vides, en tête), les assemblages, les calques. Sous un
/// dossier, ses calques ; sous un assemblage, les calques qu'il met à la
/// suite, qui ne sont montrés que là.
final class LayerTree {
  /// [layers] : tracés et assemblages, dans l'ordre de la barre (voir
  /// `orderedLayers`).
  factory LayerTree.build(
    List<Object> layers,
    List<LayerFolder> folders,
    List<StoredComposition> compositions,
  ) {
    final byId = {for (final l in layers) layerIdOf(l): l};
    final composed = {
      for (final c in compositions)
        for (final p in c.pieces) p.layer.value,
    };
    bool shownAtTop(Object l) =>
        !(l is StoredSketch && composed.contains(l.id.value));
    final folderOf = {
      for (final f in folders)
        for (final id in f.layers)
          if (byId[id] case final l? when shownAtTop(l)) id: f,
    };
    final rows = <LayerRow>[];
    void add(Object item, int depth, String parent, Object? within) {
      final key = '$parent/${item is LayerFolder ? item.id : layerIdOf(item)}';
      rows.add((item: item, depth: depth, key: key, parent: within));
      if (item is LayerFolder) {
        for (final l in layers) {
          if (folderOf[layerIdOf(l)]?.id == item.id) {
            add(l, depth + 1, key, item);
          }
        }
      } else if (item is StoredComposition) {
        for (final p in item.pieces) {
          if (byId[p.layer.value] case final l?) add(l, depth + 1, key, item);
        }
      }
    }

    for (final f in folders) {
      if (!folderOf.values.contains(f)) add(f, 0, '', null);
    }
    final shown = <String>{};
    for (final l in layers) {
      if (!shownAtTop(l)) continue;
      if (folderOf[layerIdOf(l)] case final f?) {
        if (shown.add(f.id)) add(f, 0, '', null);
      } else {
        add(l, 0, '', null);
      }
    }
    return LayerTree._(rows);
  }

  const LayerTree._(this.rows);

  /// Toutes les lignes, dans l'ordre de la barre.
  final List<LayerRow> rows;

  /// La ligne de clé [key], null si elle n'y est plus.
  LayerRow? byKey(String? key) => rows.where((r) => r.key == key).firstOrNull;

  /// Les lignes montrées : rien sous ce qui est replié. [isOpen] : la
  /// branche de cette clé montre ses calques.
  List<LayerRow> shown(bool Function(String key) isOpen) {
    final out = <LayerRow>[];
    int? folded;
    for (final row in rows) {
      if (folded != null && row.depth > folded) continue;
      folded = null;
      out.add(row);
      if (row.isBranch && !isOpen(row.key)) folded = row.depth;
    }
    return out;
  }

  /// Ce qui est sous [row], lui compris.
  List<LayerRow> subtree(LayerRow row) {
    final start = rows.indexOf(row);
    var end = start + 1;
    while (end < rows.length && rows[end].depth > row.depth) {
      end++;
    }
    return rows.sublist(start, end);
  }

  /// Les calques (tracés) que touchent [of] : eux-mêmes, ceux de leurs
  /// dossiers et de leurs assemblages.
  List<StoredSketch> sketchesUnder(Iterable<LayerRow> of) {
    final out = <String, StoredSketch>{};
    for (final row in of) {
      for (final r in subtree(row)) {
        if (r.item case final StoredSketch p) out[p.id.value] = p;
      }
    }
    return out.values.toList();
  }

  /// Ce que fait [moved] lâché dans l'espace qui précède [before] (null : au
  /// bout), avec tout ce qui est sous lui. L'espace est dans [into] (un
  /// dossier ou un assemblage ouvert) ou en haut (null) : un calque d'un
  /// dossier en sort, un calque du haut entre dans le dossier.
  LayerMove dropBefore(LayerRow moved, LayerRow? before, Object? into) {
    final block = subtree(moved);
    // Posé parmi ce qu'il emmène : il ne bouge pas.
    if (before != null && block.contains(before)) return const NoMove();
    if (into is StoredComposition) {
      return canDropInto(moved, into) ? dropInto(moved, into) : const NoMove();
    }
    final others = [...rows]..removeWhere(block.contains);
    final at = before == null ? others.length : others.indexOf(before);
    others.insertAll(at < 0 ? others.length : at, block);
    final ids = <String>{
      for (final row in others)
        if (row.item is! LayerFolder) layerIdOf(row.item),
    }.toList();
    final folder = into is LayerFolder ? into.id : null;
    final current = switch (moved.parent) {
      LayerFolder f => f.id,
      _ => null,
    };
    final refiles =
        moved.item is! LayerFolder &&
        moved.parent is! StoredComposition &&
        folder != current;
    return refiles ? Place(ids, layerIdOf(moved.item), folder) : Reorder(ids);
  }
}

/// Où va ce qu'on lâche dans l'espace avant la ligne [gap] de [shown]
/// ([gap] == shown.length : au bout) : la ligne qu'il précédera, et la
/// branche où il entre. Dans une branche ouverte : juste après elle, ou entre
/// deux de ses calques.
({LayerRow? before, Object? into}) dropSiteAt(
  List<LayerRow> shown,
  int gap,
  bool Function(String key) isOpen,
) {
  final previous = gap > 0 ? shown[gap - 1] : null;
  final next = gap < shown.length ? shown[gap] : null;
  final Object? into = switch (previous) {
    final p? when p.isBranch && isOpen(p.key) => p.item,
    final p? when p.depth > 0 && next?.parent == p.parent => p.parent,
    _ => null,
  };
  return (before: next, into: into);
}

/// [moved] peut-il être déposé dans [into], dossier ou assemblage ?
bool canDropInto(LayerRow moved, Object into) => switch (into) {
  LayerFolder f =>
    moved.item is! LayerFolder &&
        !f.layers.contains(layerIdOf(moved.item)) &&
        moved.parent is! StoredComposition,
  StoredComposition c => switch (moved.item) {
    StoredSketch p => !c.uses(p.id),
    _ => false,
  },
  _ => false,
};

/// Ce que fait [moved] déposé dans [into], dossier ou assemblage, sans
/// changer l'ordre.
LayerMove dropInto(LayerRow moved, Object into) => switch ((into, moved.item)) {
  (LayerFolder f, final item) => FileInto(layerIdOf(item), f.id),
  (StoredComposition c, StoredSketch p) => JoinComposition(c.id, p.id),
  _ => const NoMove(),
};

/// Ce qu'un glisser change au rangement. `LayerEditor.apply` le fait.
sealed class LayerMove {
  const LayerMove();
}

/// Rien ne bouge.
final class NoMove extends LayerMove {
  const NoMove();
}

/// Les calques prennent l'ordre [ids], du dessus au dessous.
final class Reorder extends LayerMove {
  const Reorder(this.ids);

  final List<String> ids;
}

/// Les calques prennent l'ordre [ids], et [layer] passe dans [folder] (null :
/// hors de tout dossier). Un seul pas.
final class Place extends LayerMove {
  const Place(this.ids, this.layer, this.folder);

  final List<String> ids;
  final String layer;
  final String? folder;
}

/// [layer] entre dans le dossier [folder].
final class FileInto extends LayerMove {
  const FileInto(this.layer, this.folder);

  final String layer;
  final String folder;
}

/// [sketch] s'ajoute à l'assemblage [composition], s'il le touche.
final class JoinComposition extends LayerMove {
  const JoinComposition(this.composition, this.sketch);

  final Id<StoredComposition> composition;
  final Id<StoredSketch> sketch;
}
