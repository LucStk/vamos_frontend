import 'package:domain_core/domain_core.dart';
import 'package:stored_file_application/stored_file_application.dart';

import '../graphql/graphql.dart';

extension GStoredFileX on GStoredFile {
  StoredFileRemoteModel toDomain() {
    return StoredFileRemoteModel(
      id: StoredFileId(id),
      filename: filename,
      url: url,
    );
  }
}
