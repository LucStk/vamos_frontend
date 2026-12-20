import 'package:stored_file_application/stored_file_application.dart';

import 'package:vamos_cartographie/data/shared/stored_file/data/graphql/graphql.dart';

extension GStoredFileX on GStoredFile {
  StoredFileRemoteModel toDomain() {
    return StoredFileRemoteModel(
      id: StoredFileId(id),
      filename: filename,
      url: url,
    );
  }
}
