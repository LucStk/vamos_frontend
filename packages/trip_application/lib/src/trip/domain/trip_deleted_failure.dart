import 'package:domain_core/domain_core.dart';

/// Le voyage cherché a été supprimé par son auteur. Le serveur n'en dit que
/// le titre, pour qu'on puisse l'annoncer : rien de son contenu.
final class TripDeletedFailure extends Failure {
  TripDeletedFailure({this.title = ''}) : super('Ce voyage a été supprimé');

  /// Vide si le voyage n'avait pas de titre.
  final String title;

  @override
  List<Object?> get props => [...super.props, title];
}
