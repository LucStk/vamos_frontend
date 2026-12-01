import 'package:dartz/dartz.dart';

import 'package:domain_core/domain_core.dart';
import 'package:stored_file_application/domain/upload_config_model.dart';

abstract class StoredFileRepository {
  Future<Either<Failure, UploadConfigModel>> getSignedURL(
    String fileName,
    String mimeType,
    int size,
  );
}
