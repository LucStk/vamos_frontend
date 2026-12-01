import 'package:ferry/ferry.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/core/network/network.dart';
import 'package:vamos_cartographie/domain_features/stored_file/data/data.dart';

/// L'envoi de fichiers, côté serveur : il n'y a plus que l'URL signée à
/// demander, le reste appartient aux blocs de contenu.
class StoredFileRemoteDatasource {
  final Client ferryClient;

  StoredFileRemoteDatasource(this.ferryClient);

  Future<GUploadConfigFields> getSignedURL(
    String filename,
    String mimeType,
    int size,
  ) async {
    // 1. Demander l'URL signée au backend
    final data = await ferryClient.execute(
      GGenerateImageUploadUrlReq(
        vars: GGenerateImageUploadUrlVars(
          input: GImageUploadRequest(
            filename: filename,
            mimeType: mimeType,
            size: size,
          ),
        ),
      ),
    );

    return data.generateImageUploadUrl;
  }
}
