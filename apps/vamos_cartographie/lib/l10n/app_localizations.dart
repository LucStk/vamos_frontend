import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vamos Cartographie'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous à votre compte'**
  String get loginSubtitle;

  /// No description provided for @loginSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginSubmit;

  /// No description provided for @loginCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get loginCreateAccount;

  /// No description provided for @loginGenericError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de se connecter. Veuillez réessayer.'**
  String get loginGenericError;

  /// Durée d'un voyage sur sa carte résumé.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} jour} other{{count} jours}}'**
  String tripDaysCount(int count);

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail ou mot de passe incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez confirmer votre adresse e-mail avant de vous connecter.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @errorEmailAlreadyRegistered.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cette adresse e-mail.'**
  String get errorEmailAlreadyRegistered;

  /// No description provided for @errorWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Ce mot de passe est trop faible.'**
  String get errorWeakPassword;

  /// No description provided for @errorAuthRateLimited.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques instants.'**
  String get errorAuthRateLimited;

  /// No description provided for @errorAuthResponse.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de traiter la réponse d’authentification.'**
  String get errorAuthResponse;

  /// No description provided for @errorAuthUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur d’authentification est survenue.'**
  String get errorAuthUnknown;

  /// No description provided for @errorStaleRoute.
  ///
  /// In fr, this message translates to:
  /// **'La route a changé entre-temps, veuillez réessayer'**
  String get errorStaleRoute;

  /// No description provided for @errorInvalidRouteAnchor.
  ///
  /// In fr, this message translates to:
  /// **'Ce point n\'est pas sur la section choisie'**
  String get errorInvalidRouteAnchor;

  /// No description provided for @errorInvalidRouteEdit.
  ///
  /// In fr, this message translates to:
  /// **'Cette modification de la route est impossible'**
  String get errorInvalidRouteEdit;

  /// No description provided for @errorTripNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce voyage est introuvable'**
  String get errorTripNotFound;

  /// No description provided for @errorRouteEdit.
  ///
  /// In fr, this message translates to:
  /// **'Erreur dans la modification de la route'**
  String get errorRouteEdit;

  /// No description provided for @errorUsernameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce nom est déjà utilisé par un autre utilisateur'**
  String get errorUsernameTaken;

  /// No description provided for @errorUsernameInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Ce nom est invalide'**
  String get errorUsernameInvalid;

  /// No description provided for @errorProfileCreation.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de créer le compte'**
  String get errorProfileCreation;

  /// No description provided for @errorProfileUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de modifier le compte'**
  String get errorProfileUpdate;

  /// No description provided for @errorAuthRequired.
  ///
  /// In fr, this message translates to:
  /// **'Authentification requise'**
  String get errorAuthRequired;

  /// No description provided for @errorUnreadableResponse.
  ///
  /// In fr, this message translates to:
  /// **'Une réponse du serveur n\'a pas pu être lue. Si le problème persiste, mettez l\'application à jour.'**
  String get errorUnreadableResponse;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Erreur réseau'**
  String get errorNetwork;

  /// No description provided for @errorInvalidServerResponse.
  ///
  /// In fr, this message translates to:
  /// **'Réponse invalide du serveur'**
  String get errorInvalidServerResponse;

  /// No description provided for @errorNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ressource introuvable'**
  String get errorNotFound;

  /// No description provided for @errorTripDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Ce voyage a été supprimé'**
  String get errorTripDeleted;

  /// No description provided for @errorRouterUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Le service d\'itinéraire est indisponible : votre tracé à main levée a été conservé'**
  String get errorRouterUnavailable;

  /// No description provided for @errorNoRouteFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun itinéraire trouvé pour ce tracé avec cette mobilité : votre tracé à main levée a été conservé'**
  String get errorNoRouteFound;

  /// No description provided for @errorEmptyRoute.
  ///
  /// In fr, this message translates to:
  /// **'Le calcul n\'a renvoyé aucun itinéraire : votre tracé à main levée a été conservé'**
  String get errorEmptyRoute;

  /// No description provided for @errorRoutingUnknown.
  ///
  /// In fr, this message translates to:
  /// **'L\'itinéraire n\'a pas pu être calculé : votre tracé à main levée a été conservé'**
  String get errorRoutingUnknown;

  /// No description provided for @errorUnexpected.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue.'**
  String get errorUnexpected;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get languageSystem;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
