import 'package:vamos_cartographie/domain_features/atlas/data/territory_cache.dart';

/// Sur le web : rien sur disque, le cache HTTP du navigateur s'en charge.
final class PlatformTerritoryCache implements TerritoryCache {
  @override
  Future<CachedTerritories?> read() async => null;

  @override
  Future<void> write(CachedTerritories file) async {}
}
