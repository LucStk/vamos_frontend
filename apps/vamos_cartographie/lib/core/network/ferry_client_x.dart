// core/network/ferry_client_x.dart
import 'package:ferry/ferry.dart';
import 'graphql_request_exception.dart';

extension FerryClientX on Client {
  /// [timeout] vaut quinze secondes, ce qui convient à toute requête qui
  /// répond d'un écran. Un téléchargement en gros — l'arbre des territoires —
  /// en demande davantage, et c'est à l'appelant de le dire.
  Future<TData> execute<TData, TVars>(
    OperationRequest<TData, TVars> request, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final response = await this
        .request(request)
        .firstWhere((r) => !r.loading || r.hasErrors || r.linkException != null)
        .timeout(timeout);

    if (response.linkException != null || response.hasErrors) {
      throw GraphQLRequestException(
        linkException: response.linkException,
        graphqlErrors: response.graphqlErrors ?? [],
      );
    }
    return response.data as TData;
  }
}
