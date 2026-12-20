import 'dart:typed_data';

/// Sur le web, le navigateur décompresse déjà les réponses `Content-Encoding:
/// gzip` ; une tuile restée compressée est rendue telle quelle (elle sera
/// illisible, et comptée comme un trou du réseau).
Uint8List gunzip(Uint8List bytes) => bytes;
