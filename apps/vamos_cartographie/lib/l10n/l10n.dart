import 'package:domain_core/domain_core.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/errors/mapping_failure.dart';
import 'package:vamos_cartographie/core/errors/server_failures.dart';
import 'package:vamos_cartographie/core/errors/session_failures.dart';
import 'package:vamos_cartographie/domain_features/auth/data/sign_in_failures.dart';
import 'package:vamos_cartographie/domain_features/route/data/route_failures.dart';
import 'package:vamos_cartographie/domain_features/user_profile/data/user_profile_failures.dart';
import 'package:vamos_cartographie/l10n/app_localizations.dart';
import 'package:path_editor/path_editor.dart';

export 'package:vamos_cartographie/l10n/app_localizations.dart';

/// Les textes de l'interface, dans la langue de l'app :
/// `context.l10n.loginTitle`.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Distances, altitudes et dates mises en forme selon la langue : virgule ou
/// point décimal, ordre du jour et du mois.
extension AppFormats on AppLocalizations {
  /// 850 m, 1 250 m. Arrondi au mètre.
  String meters(num meters) =>
      '${NumberFormat.decimalPattern(localeName).format(meters.round())} m';

  /// 4,2 km (en français), 4.2 km (en anglais).
  String kilometers(num km, {int fractionDigits = 1}) {
    final format = NumberFormat.decimalPatternDigits(
      locale: localeName,
      decimalDigits: fractionDigits,
    );
    return '${format.format(km)} km';
  }

  /// 19 déc. 2026, Dec 19, 2026.
  String shortDate(DateTime date) => DateFormat.yMMMd(localeName).format(date);

  /// 19 décembre 2026, December 19, 2026.
  String longDate(DateTime date) => DateFormat.yMMMMd(localeName).format(date);

  /// Prévu, En cours, Terminé.
  String tripStatus(TripStatus status) => switch (status) {
    TripStatus.planned => tripStatusPlanned,
    TripStatus.ongoing => tripStatusOngoing,
    TripStatus.finished => tripStatusFinished,
  };

  /// Le texte à montrer pour un échec. Les échecs du domaine gardent un
  /// message en français, pour les journaux ; c'est leur type (ou leur code
  /// serveur) qui choisit le texte traduit.
  String failure(Failure failure) => switch (failure) {
    InvalidCredentials() => errorInvalidCredentials,
    EmailNotConfirmed() => errorEmailNotConfirmed,
    EmailAlreadyRegistered() => errorEmailAlreadyRegistered,
    WeakPassword() => errorWeakPassword,
    AuthRateLimited() => errorAuthRateLimited,
    AuthResponseParseFailed() => errorAuthResponse,
    AuthUnknownFailure() => errorAuthUnknown,
    StaleRouteFailure() => errorStaleRoute,
    InvalidRouteAnchorFailure() => errorInvalidRouteAnchor,
    InvalidRouteEditFailure() => errorInvalidRouteEdit,
    RouteTripNotFoundFailure() => errorTripNotFound,
    UnknownRouteEditFailure() => errorRouteEdit,
    UsernameAlreadyTakenFailure() => errorUsernameTaken,
    InvalidUsernameFailure() => errorUsernameInvalid,
    ProfileCreationFailed() => errorProfileCreation,
    ProfileUpdateFailed() => errorProfileUpdate,
    SessionFailure() => errorAuthRequired,
    MappingFailure() => errorUnreadableResponse,
    ConnectionFailure() => errorNetwork,
    InvalidServerResponseFailure() => errorInvalidServerResponse,
    NotFoundFailure() => errorNotFound,
    TripDeletedFailure() => errorTripDeleted,
    RoutingFailure(:final reason) => switch (reason) {
      RoutingFailureReason.routerUnavailable => errorRouterUnavailable,
      RoutingFailureReason.noRouteFound => errorNoRouteFound,
      RoutingFailureReason.emptyRoute => errorEmptyRoute,
      RoutingFailureReason.unknown => errorRoutingUnknown,
    },
    UnexpectedFailure() => errorUnexpected,
    ServerFailure(:final code, :final details) => _serverError(code, details),
    _ => failure.message,
  };

  /// Le texte d'un code d'erreur du serveur (`errors[].extensions.code`).
  /// Un code inconnu de cette version donne le message générique.
  String _serverError(String? code, Map<String, Object?> details) =>
      switch (code) {
        'BAD_USER_INPUT' => errorBadInput,
        'GRAPHQL_VALIDATION_FAILED' => errorOutdatedApp,
        'NOT_FOUND' => errorNotFound,
        'TRIP_DELETED' => errorTripDeleted,
        'CANNOT_FOLLOW_SELF' => errorCannotFollowSelf,
        'STAY_ALREADY_HERE' => errorStayAlreadyHere,
        'STAY_NIGHTS_OUT_OF_RANGE' => errorStayNightsOutOfRange(
          details['min'] as int? ?? 1,
          details['max'] as int? ?? 365,
        ),
        'DAY_OUT_OF_STAY' => errorDayOutOfStay,
        'STALE_ROUTE' => errorStaleRoute,
        'INVALID_ANCHOR' => errorInvalidRouteAnchor,
        'INVALID_EDIT' => errorInvalidRouteEdit,
        'INVALID_SKETCH' => errorInvalidSketch,
        'INVALID_COMPOSITION' => errorInvalidComposition,
        'INSIGHTS_UNAVAILABLE' => errorInsightsUnavailable,
        'SEARCH_UNAVAILABLE' => searchServiceUnavailable,
        'POI_UNAVAILABLE' => poiUnavailable,
        'UNAUTHENTICATED' => errorAuthRequired,
        _ => errorServer,
      };
}
