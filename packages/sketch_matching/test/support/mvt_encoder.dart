import 'dart:typed_data';

/// Encodeur Mapbox Vector Tile minimal, pour fabriquer des tuiles de test.
/// Valeurs : String, int (≥ 0 : uint ; < 0 : sint), double, bool.
class TestFeature {
  const TestFeature({
    required this.type,
    required this.parts,
    this.properties = const {},
    this.closed = false,
  });

  /// 1 point, 2 ligne, 3 polygone.
  final int type;

  /// Chaque partie : x0, y0, x1, y1… en coordonnées de tuile.
  final List<List<int>> parts;
  final Map<String, Object> properties;

  /// Polygones : chaque partie se referme (ClosePath).
  final bool closed;
}

class TestLayer {
  const TestLayer(this.name, this.features, {this.extent = 4096});

  final String name;
  final List<TestFeature> features;
  final int extent;
}

Uint8List encodeTile(List<TestLayer> layers) {
  final out = _Writer();
  for (final layer in layers) {
    out.message(3, _encodeLayer(layer));
  }
  return out.bytes;
}

List<int> _encodeLayer(TestLayer layer) {
  final keys = <String>[];
  final values = <Object>[];
  final w = _Writer()
    ..varintField(15, 2)
    ..string(1, layer.name);
  for (final f in layer.features) {
    final tags = <int>[];
    f.properties.forEach((k, v) {
      var ki = keys.indexOf(k);
      if (ki < 0) {
        keys.add(k);
        ki = keys.length - 1;
      }
      var vi = values.indexOf(v);
      if (vi < 0) {
        values.add(v);
        vi = values.length - 1;
      }
      tags.addAll([ki, vi]);
    });
    final fw = _Writer()
      ..packed(2, tags)
      ..varintField(3, f.type)
      ..packed(4, encodeGeometry(f.parts, closed: f.closed));
    w.message(2, fw.bytes);
  }
  for (final k in keys) {
    w.string(3, k);
  }
  for (final v in values) {
    final vw = _Writer();
    switch (v) {
      case final String s:
        vw.string(1, s);
      case final bool b:
        vw.varintField(7, b ? 1 : 0);
      case final int i when i >= 0:
        vw.varintField(5, i);
      case final int i:
        vw.varintField(6, -2 * i - 1); // zigzag d'un négatif
      case final double d:
        vw.double64(3, d);
    }
    w.message(4, vw.bytes);
  }
  w.varintField(5, layer.extent);
  return w.bytes;
}

/// Commandes de géométrie (MoveTo, LineTo, ClosePath), deltas en zigzag.
List<int> encodeGeometry(List<List<int>> parts, {bool closed = false}) {
  final out = <int>[];
  var x = 0;
  var y = 0;
  int zz(int n) => n >= 0 ? n * 2 : -n * 2 - 1;
  for (final part in parts) {
    final n = part.length ~/ 2;
    out
      ..add((1 & 0x7) | (1 << 3))
      ..add(zz(part[0] - x))
      ..add(zz(part[1] - y));
    x = part[0];
    y = part[1];
    final lineTo = n - 1;
    if (lineTo > 0) {
      out.add((2 & 0x7) | (lineTo << 3));
      for (var i = 1; i < n; i++) {
        out
          ..add(zz(part[i * 2] - x))
          ..add(zz(part[i * 2 + 1] - y));
        x = part[i * 2];
        y = part[i * 2 + 1];
      }
    }
    if (closed) out.add((7 & 0x7) | (1 << 3));
  }
  return out;
}

class _Writer {
  final _b = BytesBuilder();

  Uint8List get bytes => _b.toBytes();

  void _varint(int v) {
    var n = v;
    while (n >= 0x80) {
      _b.addByte((n & 0x7f) | 0x80);
      n = n ~/ 128;
    }
    _b.addByte(n);
  }

  void _tag(int field, int wire) => _varint(field * 8 + wire);

  void varintField(int field, int v) {
    _tag(field, 0);
    _varint(v);
  }

  void string(int field, String s) {
    final units = s.codeUnits;
    _tag(field, 2);
    _varint(units.length);
    _b.add(units);
  }

  void message(int field, List<int> bytes) {
    _tag(field, 2);
    _varint(bytes.length);
    _b.add(bytes);
  }

  void packed(int field, List<int> values) {
    final inner = _Writer();
    for (final v in values) {
      inner._varint(v);
    }
    message(field, inner.bytes);
  }

  void double64(int field, double d) {
    _tag(field, 1);
    final data = ByteData(8)..setFloat64(0, d, Endian.little);
    _b.add(data.buffer.asUint8List());
  }
}

/// Un varint brut, pour tester le lecteur.
List<int> encodeVarint(int v) {
  final w = _Writer().._varint(v);
  return w.bytes;
}
