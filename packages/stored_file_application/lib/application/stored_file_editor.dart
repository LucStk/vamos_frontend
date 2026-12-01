import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:stored_file_application/application/stored_file_store.dart';
import 'package:stored_file_application/application/upload_service.dart';
import 'package:stored_file_application/domain/domain.dart';

mixin StoredFileEditor on OptimisticRunner<StoredFileStore> {
  StoredFileRepository get storedFileRepo;
  UploadService get uploadService;

  /// Envoie [file] et rend son identifiant, sans l'attacher à quoi que ce
  /// soit.
  ///
  /// Pour les contenus ordonnés du voyage, où c'est un bloc qui porte l'image
  /// et son rang : l'attacher ici en plus créerait une pièce jointe que
  /// personne ne lit, et que supprimer le bloc ne retirerait pas.
  ///
  /// Le fichier n'entre pas dans le store : rien ne le possède, et sa vignette
  /// se lit depuis l'URL que le bloc porte.
  Future<Either<Failure, StoredFileId>> uploadUnattached(File file) async {
    final uploadConf = await uploadService.requestSignedUrl(file);

    // Les deux branches rendent un Future : la droite est asynchrone, et fold
    // exige un même type des deux côtés.
    return uploadConf.fold((f) async => Left(f), (config) async {
      final putRes = await uploadService.putFile(file, config);
      if (putRes != null) {
        errorLogger?.logError(putRes);
        return Left(putRes);
      }
      return Right(config.file.id);
    });
  }
}
