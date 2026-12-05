import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_remote_datasource.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_repository_impl.dart';

part 'atlas_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AtlasRepository atlasRepository(Ref ref) {
  return AtlasRepositoryImpl(AtlasRemoteDatasource(ref.watch(clientProvider)));
}
