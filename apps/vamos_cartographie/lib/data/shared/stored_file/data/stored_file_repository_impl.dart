import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import "package:stored_file_application/stored_file_application.dart";
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'mappers/upload_config_mappers.dart';
import 'stored_file_remote_datasource.dart';

class StoredFileRepositoryImpl extends StoredFileRepository {
  final StoredFileRemoteDatasource remote;
  StoredFileRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, UploadConfigModel>> getSignedURL(
    String fileName,
    String mimeType,
    int size,
  ) async {
    return guard(() async {
      final uploadConfig = await remote.getSignedURL(fileName, mimeType, size);
      return uploadConfig.toModel();
    });
  }
}
