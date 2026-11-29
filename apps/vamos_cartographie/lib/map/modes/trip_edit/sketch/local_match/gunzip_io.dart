import 'dart:io';
import 'dart:typed_data';

/// Décompresse une tuile restée en gzip (serveur qui la sert telle quelle,
/// sans `Content-Encoding`).
Uint8List gunzip(Uint8List bytes) => Uint8List.fromList(gzip.decode(bytes));
