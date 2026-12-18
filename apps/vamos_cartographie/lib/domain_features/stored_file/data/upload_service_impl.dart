import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:domain_core/domain_core.dart';
import 'package:stored_file_application/stored_file_application.dart';

import 'package:mime/mime.dart'; // Packge utile pour le mimeType
import 'package:path/path.dart' as p;
import 'package:vamos_cartographie/core/errors/exceptions_mappers/exceptions_mappers.dart';
import 'package:vamos_cartographie/core/errors/server_failures.dart';

class UploadServiceImpl implements UploadService {
  final StoredFileRepository storedFileRepo;

  final Dio dio;

  UploadServiceImpl({required this.storedFileRepo, required this.dio});

  @override
  Future<Either<Failure, UploadConfigModel>> requestSignedUrl(File file) async {
    final size = await file.length();
    final fileName = p.basename(file.path);
    final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
    return storedFileRepo.getSignedURL(fileName, mimeType, size);
  }

  @override
  Future<Failure?> putFile(
    File file,
    UploadConfigModel config, {
    void Function(int sent, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final size = await file.length();
    try {
      final response = await dio.put(
        config.uploadUrl,
        data: file.openRead(),
        options: Options(
          // `x-amz-acl` est signé dans l'URL par le backend : sans lui le S3
          // refuse l'envoi, et avec lui l'image est lisible par l'app.
          headers: {
            'Content-Type': config.contentType,
            'Content-Length': size,
            'x-amz-acl': 'public-read',
          },
        ),
        cancelToken: cancelToken,
        onSendProgress: onProgress,
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        return ServerFailure(
          'Échec de l\'upload vers SeaweedFS : ${response.statusMessage}',
        );
      }
    } catch (e) {
      return ExceptionMapper.fromException(e);
    }

    return null;
  }

  @override
  Future<Either<Failure, StoredFileId>> upload(
    File file, {
    void Function(int sent, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final configResult = await requestSignedUrl(file);

    return configResult.fold(Left.new, (config) async {
      final failure = await putFile(
        file,
        config,
        onProgress: onProgress,
        cancelToken: cancelToken,
      );

      if (failure != null) {
        return Left(failure);
      }

      return Right(config.file.id);
    });
  }
}
