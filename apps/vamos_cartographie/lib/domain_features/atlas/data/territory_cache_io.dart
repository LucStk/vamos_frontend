import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/territory_cache.dart';

/// Deux fichiers dans le dossier support de l'app : le corps reçu, et à côté
/// ses validateurs (`ETag`, `Last-Modified`). Le corps est écrit d'abord et
/// renommé d'un coup : une app tuée en pleine écriture garde l'ancien.
final class PlatformTerritoryCache implements TerritoryCache {
  Future<Directory> _dir() async {
    final dir = Directory(
      p.join((await getApplicationSupportDirectory()).path, 'atlas'),
    );
    await dir.create(recursive: true);
    return dir;
  }

  @override
  Future<CachedTerritories?> read() async {
    try {
      final dir = await _dir();
      final body = File(p.join(dir.path, 'territories.json'));
      if (!await body.exists()) return null;
      final meta = File(p.join(dir.path, 'territories.meta.json'));
      final validators = await meta.exists()
          ? jsonDecode(await meta.readAsString()) as Map<String, dynamic>
          : const <String, dynamic>{};
      return CachedTerritories(
        await body.readAsBytes(),
        etag: validators['etag'] as String?,
        lastModified: validators['lastModified'] as String?,
      );
    } catch (_) {
      // Illisible : comme s'il n'y en avait pas, on retélécharge.
      return null;
    }
  }

  @override
  Future<void> write(CachedTerritories file) async {
    final dir = await _dir();
    final meta = File(p.join(dir.path, 'territories.meta.json'));
    // Les validateurs d'abord effacés : un corps neuf ne doit jamais passer
    // pour l'ancien, ce qui ferait répondre 304 sur un fichier périmé.
    if (await meta.exists()) await meta.delete();
    final tmp = File(p.join(dir.path, 'territories.json.tmp'));
    await tmp.writeAsBytes(file.bytes, flush: true);
    await tmp.rename(p.join(dir.path, 'territories.json'));
    await meta.writeAsString(
      jsonEncode({'etag': file.etag, 'lastModified': file.lastModified}),
    );
  }
}
