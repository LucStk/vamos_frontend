import 'package:domain_core/domain_core.dart';
import 'package:gql_exec/gql_exec.dart';
import 'package:trip_application/trip_application.dart';

import 'package:vamos_cartographie/core/errors/server_failures.dart';

typedef GraphQLErrorsMapper = Failure? Function(List<GraphQLError> errors);

Failure graphqlExceptionsMappers(List<GraphQLError> errors) {
  final error = errors.first;

  return switch (error.extensions?['code']) {
    'NOT_FOUND' => NotFoundFailure(),
    // Le serveur ne donne que le titre d'un voyage supprimé.
    'TRIP_DELETED' => TripDeletedFailure(
      title: error.extensions?['title'] as String? ?? '',
    ),
    final code => ServerFailure(
      error.message,
      code: code is String ? code : null,
      details: error.extensions ?? const {},
    ),
  };
}
