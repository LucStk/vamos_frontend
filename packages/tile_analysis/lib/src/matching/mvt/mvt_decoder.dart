import 'dart:typed_data';

import 'package:tile_analysis/src/matching/mvt/protobuf_reader.dart';

/// Types de géométrie d'une tuile vectorielle.
enum MvtGeomType { unknown, point, lineString, polygon }

/// Une entité d'une couche : ses attributs et sa géométrie, en coordonnées
/// internes de la tuile (de 0 à [MvtLayer.extent], y vers le bas).
class MvtFeature {
  const MvtFeature({
    required this.type,
    required this.properties,
    required this.geometry,
  });

  final MvtGeomType type;

  /// Valeurs : `String`, `int`, `double` ou `bool`.
  final Map<String, Object> properties;

  /// Pour une ligne : ses parties, chacune une suite x0, y0, x1, y1…
  final List<Int32List> geometry;
}

class MvtLayer {
  const MvtLayer({
    required this.name,
    required this.extent,
    required this.features,
  });

  final String name;
  final int extent;
  final List<MvtFeature> features;
}

/// Décode une tuile vectorielle (Mapbox Vector Tile 2.x), déjà décompressée.
///
/// [layers] : les seules couches à décoder (les autres sont sautées sans être
/// lues) ; null : toutes. [geomTypes] : les seuls types de géométrie gardés.
List<MvtLayer> decodeMvt(
  Uint8List bytes, {
  Set<String>? layers,
  Set<MvtGeomType>? geomTypes,
}) {
  final reader = ProtobufReader(bytes);
  final out = <MvtLayer>[];
  while (reader.hasMore) {
    final tag = reader.readTag();
    if (tag.field == 3 && tag.wireType == WireType.lengthDelimited) {
      final layer = _decodeLayer(reader.readMessage(), layers, geomTypes);
      if (layer != null) out.add(layer);
    } else {
      reader.skip(tag.wireType);
    }
  }
  return out;
}

/// Une couche brute : on lit d'abord tout (les clés et valeurs peuvent venir
/// après les entités), puis on décode les entités gardées.
MvtLayer? _decodeLayer(
  ProtobufReader r,
  Set<String>? wanted,
  Set<MvtGeomType>? geomTypes,
) {
  String? name;
  var extent = 4096;
  final keys = <String>[];
  final values = <Object>[];
  final rawFeatures = <ProtobufReader>[];
  while (r.hasMore) {
    final tag = r.readTag();
    switch (tag.field) {
      case 1:
        name = r.readString();
        // Couche non voulue : inutile de lire la suite.
        if (wanted != null && !wanted.contains(name)) return null;
      case 2:
        rawFeatures.add(r.readMessage());
      case 3:
        keys.add(r.readString());
      case 4:
        values.add(_decodeValue(r.readMessage()));
      case 5:
        extent = r.readVarint();
      default:
        r.skip(tag.wireType);
    }
  }
  if (name == null) return null;
  if (wanted != null && !wanted.contains(name)) return null;

  final features = <MvtFeature>[];
  for (final f in rawFeatures) {
    final feature = _decodeFeature(f, keys, values, geomTypes);
    if (feature != null) features.add(feature);
  }
  return MvtLayer(name: name, extent: extent, features: features);
}

Object _decodeValue(ProtobufReader r) {
  Object value = '';
  while (r.hasMore) {
    final tag = r.readTag();
    switch (tag.field) {
      case 1:
        value = r.readString();
      case 2:
        value = r.readFloat32();
      case 3:
        value = r.readFloat64();
      case 4:
        value = r.readInt64();
      case 5:
        value = r.readVarint();
      case 6:
        value = r.readSVarint();
      case 7:
        value = r.readVarint() != 0;
      default:
        r.skip(tag.wireType);
    }
  }
  return value;
}

MvtFeature? _decodeFeature(
  ProtobufReader r,
  List<String> keys,
  List<Object> values,
  Set<MvtGeomType>? geomTypes,
) {
  var type = MvtGeomType.unknown;
  var tags = const <int>[];
  var commands = const <int>[];
  while (r.hasMore) {
    final tag = r.readTag();
    switch (tag.field) {
      case 2:
        tags = r.readPackedVarints(tag.wireType);
      case 3:
        final t = r.readVarint();
        type = t >= 0 && t < MvtGeomType.values.length
            ? MvtGeomType.values[t]
            : MvtGeomType.unknown;
      case 4:
        commands = r.readPackedVarints(tag.wireType);
      default:
        r.skip(tag.wireType);
    }
  }
  if (geomTypes != null && !geomTypes.contains(type)) return null;

  final properties = <String, Object>{};
  for (var i = 0; i + 1 < tags.length; i += 2) {
    final k = tags[i];
    final v = tags[i + 1];
    if (k < keys.length && v < values.length) properties[keys[k]] = values[v];
  }
  return MvtFeature(
    type: type,
    properties: properties,
    geometry: decodeGeometry(commands),
  );
}

/// Décode les commandes de géométrie (MoveTo, LineTo, ClosePath) en parties :
/// chaque MoveTo commence une nouvelle partie. Les coordonnées sont des
/// deltas zigzag, cumulés d'une commande à l'autre.
List<Int32List> decodeGeometry(List<int> commands) {
  final parts = <Int32List>[];
  var current = <int>[];
  var x = 0;
  var y = 0;
  var i = 0;
  while (i < commands.length) {
    final command = commands[i++];
    final id = command & 0x7;
    final count = command >> 3;
    switch (id) {
      case 1: // MoveTo
      case 2: // LineTo
        for (var k = 0; k < count && i + 1 < commands.length; k++) {
          x += zigZagDecode(commands[i++]);
          y += zigZagDecode(commands[i++]);
          if (id == 1) {
            if (current.length >= 4) parts.add(Int32List.fromList(current));
            current = <int>[];
          }
          current
            ..add(x)
            ..add(y);
        }
      case 7: // ClosePath : referme sur le premier point de la partie.
        if (current.length >= 2) {
          current
            ..add(current[0])
            ..add(current[1]);
        }
      default:
        // Commande inconnue : géométrie illisible, on garde ce qu'on a.
        i = commands.length;
    }
  }
  if (current.length >= 4) parts.add(Int32List.fromList(current));
  return parts;
}
