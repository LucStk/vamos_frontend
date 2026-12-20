import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/core/network/territories_config.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_remote_datasource.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_repository_impl.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/territory_file_datasource.dart';
import 'package:discovery_application/discovery_application.dart';

part 'atlas_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AtlasRepository atlasRepository(Ref ref) {
  return AtlasRepositoryImpl(
    AtlasRemoteDatasource(ref.watch(clientProvider)),
    TerritoryFileDatasource(TerritoriesConfig.url),
  );
}
