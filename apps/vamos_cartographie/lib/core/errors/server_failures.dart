import 'package:domain_core/domain_core.dart';

final class ServerFailure extends Failure {
  final int? statusCode;

  /// Le code stable du serveur (`errors[].extensions.code`), qui choisit le
  /// texte traduit. Le message, lui, reste un diagnostic en français.
  final String? code;

  /// Les paramètres posés à côté du code dans `extensions` (`min`, `max`…).
  final Map<String, Object?> details;

  ServerFailure(
    super.message, {
    this.statusCode,
    this.code,
    this.details = const {},
    super.timestamp,
  });

  @override
  List<Object?> get props => [...super.props, statusCode, code, details];
}

final class ConnectionFailure extends Failure {
  ConnectionFailure({String? message, super.timestamp})
    : super(message != null ? 'Erreur réseau : $message' : 'Erreur réseau');
}

final class InvalidServerResponseFailure extends Failure {
  InvalidServerResponseFailure({String? message, super.timestamp})
    : super(message ?? 'Réponse invalide du serveur');
}
