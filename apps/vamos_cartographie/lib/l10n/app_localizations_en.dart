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

  @override
  String get descriptionLabel => 'Description';

  @override
  String get waypointDescriptionHint => 'Describe this waypoint...';

  @override
  String charactersCount(int count, int max) {
    return '$count / $max characters';
  }

  @override
  String errorOccurred(String error) {
    return 'An error occurred: $error';
  }

  @override
  String get datePick => 'Pick a date';

  @override
  String get dateClear => 'Clear the date';

  @override
  String get confirmDefaultMessage => 'Are you sure you want to do this?';

  @override
  String get confirmTitle => 'Warning';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonExplore => 'Explore';

  @override
  String get commonEdit => 'Edit';

  @override
  String get fieldRequired => 'This field cannot be empty';

  @override
  String charactersMax(int max) {
    return '$max characters maximum';
  }

  @override
  String get saveFailedRetry => 'Could not save, try again';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get displayNameHint => 'Your name';

  @override
  String get displayNameRequired => 'Please enter a name';

  @override
  String displayNameTooShort(int min) {
    return 'The name must be at least $min characters long';
  }

  @override
  String displayNameTooLong(int max) {
    return 'The name cannot exceed $max characters';
  }

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailRequired => 'Please enter your email address';

  @override
  String get emailInvalid => 'Invalid email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get stayRemoveTitle => 'Remove the end of stage?';

  @override
  String get stayRemoveMessage =>
      'The days of this stop disappear, along with the photos and notes they contain. The content of the legs moves to the following day.';

  @override
  String get commonRemove => 'Remove';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubtitle => 'Create your account to get started';

  @override
  String get passwordRequiredNew => 'Please enter a password';

  @override
  String passwordTooShort(int min) {
    return 'The password must be at least $min characters long';
  }

  @override
  String get passwordConfirmLabel => 'Confirm password';

  @override
  String get passwordConfirmRequired => 'Please confirm your password';

  @override
  String get passwordMismatch => 'The passwords do not match';

  @override
  String get registerSubmit => 'Create my account';

  @override
  String get registerHaveAccount => 'I already have an account';

  @override
  String get errorPasswordTooShort => 'The password is too short.';

  @override
  String get errorRegister => 'An error occurred while creating the account.';

  @override
  String get registerSuccessTitle => 'Check your email';

  @override
  String get registerSuccessSubtitle => 'Your account has been created.';

  @override
  String get registerSuccessSentTo => 'We sent a confirmation email to:';

  @override
  String get registerSuccessInstructions =>
      'Click the link in this email to confirm your address and finish creating your account.';

  @override
  String get registerBackToLogin => 'Back to sign in';

  @override
  String get registerResendEmail => 'Resend the email';

  @override
  String get signInRequiredTitle => 'An account is required';

  @override
  String get signInRequiredFavorite =>
      'Sign in or create an account to add a trip to your favorites.';

  @override
  String get signInRequiredStartTrip =>
      'Sign in or create an account to start a trip.';

  @override
  String get commonLater => 'Later';

  @override
  String get profilePictureEdit => 'Change photo';

  @override
  String get thumbnailError => 'Error';

  @override
  String get commonRetry => 'Retry';

  @override
  String get mobilityBike => 'Bike';

  @override
  String get mobilityCar => 'Car';

  @override
  String get mobilityBoat => 'Boat';

  @override
  String get mobilityWalk => 'Walking';

  @override
  String get mobilityTrain => 'Train';

  @override
  String get mobilityBus => 'Bus';

  @override
  String get mobilityUnknown => 'Not specified';

  @override
  String get waypointKindResupply => 'Resupply';

  @override
  String get waypointKindEat => 'Meal';

  @override
  String get waypointKindRepair => 'Repair';

  @override
  String get waypointKindSightsee => 'Sightseeing';

  @override
  String get waypointKindNone => 'None';

  @override
  String get waypointKindStay => 'Stop';

  @override
  String get tripStatusPlanned => 'Planned';

  @override
  String get tripStatusOngoing => 'Ongoing';

  @override
  String get tripStatusFinished => 'Finished';

  @override
  String get tripStatusLabel => 'Status';

  @override
  String get tripStatusNone => 'None';

  @override
  String get tripStatusTitle => 'Trip status';

  @override
  String get favoriteRemoveFailed =>
      'Could not remove this trip from your favorites.';

  @override
  String get favoriteAddFailed => 'Could not add this trip to your favorites.';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get tripUntitled => 'Untitled trip';

  @override
  String tripDaysAndDistance(int days, String distance) {
    return '$days d · $distance';
  }

  @override
  String get searchUnavailable => 'Search unavailable.';

  @override
  String get searchNoResult => 'No results';

  @override
  String searchCategoryAroundYou(String category) {
    return '$category around you';
  }
}
