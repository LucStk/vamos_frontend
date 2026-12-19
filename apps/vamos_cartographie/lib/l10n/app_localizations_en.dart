// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vamos Cartography';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Sign in to your account';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get loginGenericError => 'Unable to sign in. Please try again.';

  @override
  String tripDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get errorInvalidCredentials => 'Incorrect email address or password.';

  @override
  String get errorEmailNotConfirmed =>
      'Please confirm your email address before signing in.';

  @override
  String get errorEmailAlreadyRegistered =>
      'An account already exists with this email address.';

  @override
  String get errorWeakPassword => 'This password is too weak.';

  @override
  String get errorAuthRateLimited =>
      'Too many attempts. Try again in a moment.';

  @override
  String get errorAuthResponse =>
      'The sign-in response could not be processed.';

  @override
  String get errorAuthUnknown => 'A sign-in error occurred.';

  @override
  String get errorStaleRoute =>
      'The route changed in the meantime, please try again';

  @override
  String get errorInvalidRouteAnchor =>
      'This point is not on the selected section';

  @override
  String get errorInvalidRouteEdit => 'This route change is not possible';

  @override
  String get errorTripNotFound => 'This trip could not be found';

  @override
  String get errorRouteEdit => 'The route could not be changed';

  @override
  String get errorUsernameTaken => 'This name is already used by another user';

  @override
  String get errorUsernameInvalid => 'This name is not valid';

  @override
  String get errorProfileCreation => 'The account could not be created';

  @override
  String get errorProfileUpdate => 'The account could not be updated';

  @override
  String get errorAuthRequired => 'Sign-in required';

  @override
  String get errorUnreadableResponse =>
      'A server response could not be read. If the problem persists, update the app.';

  @override
  String get errorNetwork => 'Network error';

  @override
  String get errorInvalidServerResponse => 'Invalid server response';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get errorTripDeleted => 'This trip has been deleted';

  @override
  String get errorRouterUnavailable =>
      'The routing service is unavailable: your freehand line was kept';

  @override
  String get errorNoRouteFound =>
      'No route found for this line with this mode of travel: your freehand line was kept';

  @override
  String get errorEmptyRoute =>
      'The calculation returned no route: your freehand line was kept';

  @override
  String get errorRoutingUnknown =>
      'The route could not be calculated: your freehand line was kept';

  @override
  String get errorUnexpected => 'An unexpected error occurred.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'Phone language';
}
