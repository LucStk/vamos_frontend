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

  /// No description provided for @descriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @waypointDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez ce point de passage...'**
  String get waypointDescriptionHint;

  /// No description provided for @charactersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} / {max} caractères'**
  String charactersCount(int count, int max);

  /// No description provided for @errorOccurred.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue : {error}'**
  String errorOccurred(String error);

  /// No description provided for @datePick.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get datePick;

  /// No description provided for @dateClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la date'**
  String get dateClear;

  /// No description provided for @confirmDefaultMessage.
  ///
  /// In fr, this message translates to:
  /// **'Êtes vous sûr de vouloir effectuer cette action'**
  String get confirmDefaultMessage;

  /// No description provided for @confirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Attention'**
  String get confirmTitle;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get commonExplore;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ ne peut pas être vide'**
  String get fieldRequired;

  /// No description provided for @charactersMax.
  ///
  /// In fr, this message translates to:
  /// **'{max} caractères maximum'**
  String charactersMax(int max);

  /// No description provided for @saveFailedRetry.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l’enregistrement, réessaie'**
  String get saveFailedRetry;

  /// No description provided for @displayNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom d’affichage'**
  String get displayNameLabel;

  /// No description provided for @displayNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get displayNameHint;

  /// No description provided for @displayNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir un nom'**
  String get displayNameRequired;

  /// No description provided for @displayNameTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le nom doit contenir au moins {min} caractères'**
  String displayNameTooShort(int min);

  /// No description provided for @displayNameTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Le nom ne peut pas dépasser {max} caractères'**
  String displayNameTooLong(int max);

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get emailLabel;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre adresse e-mail'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide'**
  String get emailInvalid;

  /// No description provided for @passwordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordLabel;

  /// No description provided for @passwordShow.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get passwordHide;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir votre mot de passe'**
  String get passwordRequired;

  /// No description provided for @stayRemoveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la fin d\'étape ?'**
  String get stayRemoveTitle;

  /// No description provided for @stayRemoveMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les journées de cette halte disparaissent, et avec elles les photos et les notes qu’elles contiennent. Les contenus des morceaux, eux, rejoignent la journée suivante.'**
  String get stayRemoveMessage;

  /// No description provided for @commonRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get commonRemove;

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte pour commencer'**
  String get registerSubtitle;

  /// No description provided for @passwordRequiredNew.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir un mot de passe'**
  String get passwordRequiredNew;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins {min} caractères'**
  String passwordTooShort(int min);

  /// No description provided for @passwordConfirmLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get passwordConfirmLabel;

  /// No description provided for @passwordConfirmRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez confirmer votre mot de passe'**
  String get passwordConfirmRequired;

  /// No description provided for @passwordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordMismatch;

  /// No description provided for @registerSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get registerSubmit;

  /// No description provided for @registerHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J’ai déjà un compte'**
  String get registerHaveAccount;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est trop court.'**
  String get errorPasswordTooShort;

  /// No description provided for @errorRegister.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue lors de la création du compte.'**
  String get errorRegister;

  /// No description provided for @registerSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre e-mail'**
  String get registerSuccessTitle;

  /// No description provided for @registerSuccessSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a bien été créé.'**
  String get registerSuccessSubtitle;

  /// No description provided for @registerSuccessSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un e-mail de confirmation à :'**
  String get registerSuccessSentTo;

  /// No description provided for @registerSuccessInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Cliquez sur le lien présent dans cet e-mail pour confirmer votre adresse et terminer la création de votre compte.'**
  String get registerSuccessInstructions;

  /// No description provided for @registerBackToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get registerBackToLogin;

  /// No description provided for @registerResendEmail.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer l’e-mail'**
  String get registerResendEmail;

  /// No description provided for @signInRequiredTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un compte est nécessaire'**
  String get signInRequiredTitle;

  /// No description provided for @signInRequiredFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous ou créez un compte pour mettre un voyage en favori.'**
  String get signInRequiredFavorite;

  /// No description provided for @signInRequiredStartTrip.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous ou créez un compte pour commencer un voyage.'**
  String get signInRequiredStartTrip;

  /// No description provided for @commonLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get commonLater;

  /// No description provided for @profilePictureEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la photo'**
  String get profilePictureEdit;

  /// No description provided for @thumbnailError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get thumbnailError;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @mobilityBike.
  ///
  /// In fr, this message translates to:
  /// **'Vélo'**
  String get mobilityBike;

  /// No description provided for @mobilityCar.
  ///
  /// In fr, this message translates to:
  /// **'Voiture'**
  String get mobilityCar;

  /// No description provided for @mobilityBoat.
  ///
  /// In fr, this message translates to:
  /// **'Bateau'**
  String get mobilityBoat;

  /// No description provided for @mobilityWalk.
  ///
  /// In fr, this message translates to:
  /// **'Marche'**
  String get mobilityWalk;

  /// No description provided for @mobilityTrain.
  ///
  /// In fr, this message translates to:
  /// **'Train'**
  String get mobilityTrain;

  /// No description provided for @mobilityBus.
  ///
  /// In fr, this message translates to:
  /// **'Bus'**
  String get mobilityBus;

  /// No description provided for @mobilityUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Non déclarée'**
  String get mobilityUnknown;

  /// No description provided for @waypointKindResupply.
  ///
  /// In fr, this message translates to:
  /// **'Ravitaillement'**
  String get waypointKindResupply;

  /// No description provided for @waypointKindEat.
  ///
  /// In fr, this message translates to:
  /// **'Repas'**
  String get waypointKindEat;

  /// No description provided for @waypointKindRepair.
  ///
  /// In fr, this message translates to:
  /// **'Réparation'**
  String get waypointKindRepair;

  /// No description provided for @waypointKindSightsee.
  ///
  /// In fr, this message translates to:
  /// **'Visite'**
  String get waypointKindSightsee;

  /// No description provided for @waypointKindNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get waypointKindNone;

  /// No description provided for @waypointKindStay.
  ///
  /// In fr, this message translates to:
  /// **'Halte'**
  String get waypointKindStay;

  /// No description provided for @tripStatusPlanned.
  ///
  /// In fr, this message translates to:
  /// **'Prévu'**
  String get tripStatusPlanned;

  /// No description provided for @tripStatusOngoing.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get tripStatusOngoing;

  /// No description provided for @tripStatusFinished.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get tripStatusFinished;

  /// No description provided for @tripStatusLabel.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get tripStatusLabel;

  /// No description provided for @tripStatusNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get tripStatusNone;

  /// No description provided for @tripStatusTitle.
  ///
  /// In fr, this message translates to:
  /// **'Statut du voyage'**
  String get tripStatusTitle;

  /// No description provided for @favoriteRemoveFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de retirer ce voyage des favoris.'**
  String get favoriteRemoveFailed;

  /// No description provided for @favoriteAddFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ajouter ce voyage aux favoris.'**
  String get favoriteAddFailed;

  /// No description provided for @favoriteAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get favoriteRemove;

  /// No description provided for @tripUntitled.
  ///
  /// In fr, this message translates to:
  /// **'Voyage sans titre'**
  String get tripUntitled;

  /// No description provided for @tripDaysAndDistance.
  ///
  /// In fr, this message translates to:
  /// **'{days} j · {distance}'**
  String tripDaysAndDistance(int days, String distance);

  /// No description provided for @searchUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Recherche indisponible.'**
  String get searchUnavailable;

  /// No description provided for @searchNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get searchNoResult;

  /// No description provided for @searchCategoryAroundYou.
  ///
  /// In fr, this message translates to:
  /// **'{category} autour de vous'**
  String searchCategoryAroundYou(String category);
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
