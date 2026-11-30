import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/explore/explore_mode.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:trip_application/trip_application.dart';

/// Mode intermédiaire affiché pendant le chargement des données d'un voyage.
///
/// Les gestes sont inertes : l'utilisateur voit une animation de chargement
/// sur la route et ne peut rien toucher. En cas d'échec, l'UI propose de
/// retourner à l'explorateur ou de réessayer.
final class TripLoadingMode extends TripMode {
  const TripLoadingMode(super.tripId, {this.failed = false});

  /// `true` quand le chargement a échoué : l'UI affiche un bouton d'erreur.
  final bool failed;

  @override
  Transition onTap(TapGesture g) => Transition.stay();

  @override
  Transition get back => Transition.to(ExploreMode());

  /// Relance le chargement.
  Transition get retry => TripMode.open(tripId, showInfo: true);

  /// Retour à l'explorateur.
  Transition get toExplore => Transition.to(ExploreMode());
}
