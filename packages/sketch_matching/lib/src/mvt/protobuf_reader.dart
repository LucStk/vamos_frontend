import 'dart:typed_data';

/// Les types de fil (wire types) du protobuf.
abstract final class WireType {
  static const varint = 0;
  static const fixed64 = 1;
  static const lengthDelimited = 2;
  static const fixed32 = 5;
}

/// Lecteur protobuf minimal : juste ce qu'il faut pour une tuile vectorielle.
///
/// Écrit sans opérations bit à bit au-delà de 32 bits : sur le web, les
/// entiers sont des nombres JavaScript et `<<`, `|` y tronquent à 32 bits.
class ProtobufReader {
  ProtobufReader(this._bytes, [int start = 0, int? end])
    : _pos = start,
      _end = end ?? _bytes.length,
      _data = ByteData.sublistView(_bytes);

  final Uint8List _bytes;
  final ByteData _data;
  int _pos;
  final int _end;

  bool get hasMore => _pos < _end;

  /// Le prochain champ : son numéro et son type de fil.
  ({int field, int wireType}) readTag() {
    final key = readVarint();
    return (field: key ~/ 8, wireType: key % 8);
  }

  /// Bits gardés d'un varint : 7 groupes de 7, soit 49 bits, exacts aussi
  /// sur le web (où les entiers s'arrêtent à 2^53). Assez pour tout ce qu'on
  /// lit d'une tuile (géométrie, longueurs, index, identifiants OSM).
  static const _keptGroups = 7;
  static const _keptRange = 562949953421312; // 2^49

  /// Un varint : sa valeur (49 bits de poids faible) et sa longueur en
  /// octets.
  ({int value, int length}) _readRawVarint() {
    var result = 0;
    var scale = 1;
    var length = 0;
    while (true) {
      if (_pos >= _end) throw const FormatException('Varint tronqué');
      final b = _bytes[_pos++];
      if (length < _keptGroups) {
        result += (b & 0x7f) * scale;
        scale *= 128;
      }
      length++;
      if (b < 0x80) return (value: result, length: length);
      if (length >= 10) throw const FormatException('Varint trop long');
    }
  }

  /// Un varint non signé (uint32, uint64, longueurs, géométrie).
  int readVarint() => _readRawVarint().value;

  /// Un int64 en complément à deux : un négatif s'étale sur 10 octets, dont
  /// les bits hauts sont tous à 1 (exact jusqu'à -2^48).
  int readInt64() {
    final v = _readRawVarint();
    return v.length == 10 ? v.value - _keptRange : v.value;
  }

  /// Un varint encodé en zigzag (sint32, sint64).
  int readSVarint() => zigZagDecode(readVarint());

  double readFloat32() {
    final v = _data.getFloat32(_pos, Endian.little);
    _pos += 4;
    return v;
  }

  double readFloat64() {
    final v = _data.getFloat64(_pos, Endian.little);
    _pos += 8;
    return v;
  }

  /// Un champ délimité : un sous-lecteur sur ses octets.
  ProtobufReader readMessage() {
    final length = readVarint();
    final start = _pos;
    _pos += length;
    if (_pos > _end) throw const FormatException('Message tronqué');
    return ProtobufReader(_bytes, start, _pos);
  }

  String readString() {
    final length = readVarint();
    final start = _pos;
    _pos += length;
    if (_pos > _end) throw const FormatException('Chaîne tronquée');
    return _utf8(_bytes, start, _pos);
  }

  /// Une liste de varints empaquetée (packed), ou un seul s'il ne l'est pas.
  List<int> readPackedVarints(int wireType) {
    if (wireType == WireType.varint) return [readVarint()];
    final sub = readMessage();
    final out = <int>[];
    while (sub.hasMore) {
      out.add(sub.readVarint());
    }
    return out;
  }

  /// Saute un champ dont on n'a pas besoin.
  void skip(int wireType) {
    switch (wireType) {
      case WireType.varint:
        readVarint();
      case WireType.fixed64:
        _pos += 8;
      case WireType.lengthDelimited:
        _pos += readVarint();
      case WireType.fixed32:
        _pos += 4;
      default:
        throw FormatException('Type de fil inconnu : $wireType');
    }
  }
}

/// Décodage zigzag, sans opérations bit à bit (sûr sur le web).
int zigZagDecode(int n) => n.isOdd ? -((n + 1) ~/ 2) : n ~/ 2;

/// Décodage UTF-8 sans `dart:convert` lourd : les noms de couches et de
/// champs sont presque toujours en ASCII.
String _utf8(Uint8List bytes, int start, int end) {
  var ascii = true;
  for (var i = start; i < end; i++) {
    if (bytes[i] >= 0x80) {
      ascii = false;
      break;
    }
  }
  if (ascii) return String.fromCharCodes(bytes, start, end);
  return _Utf8.decode(bytes, start, end);
}

abstract final class _Utf8 {
  static String decode(Uint8List b, int start, int end) {
    final codes = <int>[];
    var i = start;
    while (i < end) {
      final c = b[i];
      if (c < 0x80) {
        codes.add(c);
        i += 1;
      } else if (c >= 0xf0 && i + 3 < end) {
        codes.add(
          ((c & 0x07) << 18) |
              ((b[i + 1] & 0x3f) << 12) |
              ((b[i + 2] & 0x3f) << 6) |
              (b[i + 3] & 0x3f),
        );
        i += 4;
      } else if (c >= 0xe0 && i + 2 < end) {
        codes.add(
          ((c & 0x0f) << 12) | ((b[i + 1] & 0x3f) << 6) | (b[i + 2] & 0x3f),
        );
        i += 3;
      } else if (c >= 0xc0 && i + 1 < end) {
        codes.add(((c & 0x1f) << 6) | (b[i + 1] & 0x3f));
        i += 2;
      } else {
        codes.add(0xfffd);
        i += 1;
      }
    }
    return String.fromCharCodes(codes);
  }
}
