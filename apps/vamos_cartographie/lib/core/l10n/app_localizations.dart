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
  /// **'OTRA'**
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

  /// No description provided for @signInRequiredAddToTrip.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous ou créez un compte pour ajouter un lieu à un voyage.'**
  String get signInRequiredAddToTrip;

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

  /// No description provided for @poiEau.
  ///
  /// In fr, this message translates to:
  /// **'Eau potable'**
  String get poiEau;

  /// No description provided for @poiCamping.
  ///
  /// In fr, this message translates to:
  /// **'Campings'**
  String get poiCamping;

  /// No description provided for @poiAbri.
  ///
  /// In fr, this message translates to:
  /// **'Refuges et abris'**
  String get poiAbri;

  /// No description provided for @poiHebergement.
  ///
  /// In fr, this message translates to:
  /// **'Gîtes et hôtels'**
  String get poiHebergement;

  /// No description provided for @poiRavitaillement.
  ///
  /// In fr, this message translates to:
  /// **'Ravitaillement'**
  String get poiRavitaillement;

  /// No description provided for @poiRestauration.
  ///
  /// In fr, this message translates to:
  /// **'Restaurants et cafés'**
  String get poiRestauration;

  /// No description provided for @poiVelo.
  ///
  /// In fr, this message translates to:
  /// **'Réparation vélo'**
  String get poiVelo;

  /// No description provided for @poiToilettes.
  ///
  /// In fr, this message translates to:
  /// **'Toilettes et douches'**
  String get poiToilettes;

  /// No description provided for @poiPointDeVue.
  ///
  /// In fr, this message translates to:
  /// **'Points de vue'**
  String get poiPointDeVue;

  /// No description provided for @poiGare.
  ///
  /// In fr, this message translates to:
  /// **'Gares'**
  String get poiGare;

  /// No description provided for @searchInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Recherche invalide.'**
  String get searchInvalid;

  /// No description provided for @searchServiceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Service de recherche indisponible, réessayez plus tard.'**
  String get searchServiceUnavailable;

  /// No description provided for @poiUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Points d\'intérêt indisponibles, réessayez plus tard.'**
  String get poiUnavailable;

  /// No description provided for @searchNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Recherche impossible, vérifiez votre connexion.'**
  String get searchNetwork;

  /// No description provided for @contentRemovePhotoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo ?'**
  String get contentRemovePhotoTitle;

  /// No description provided for @contentRemoveNoteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la note ?'**
  String get contentRemoveNoteTitle;

  /// No description provided for @contentRemovePhotoMessage.
  ///
  /// In fr, this message translates to:
  /// **'La photo sera supprimée du voyage.'**
  String get contentRemovePhotoMessage;

  /// No description provided for @contentRemoveNoteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le texte de cette note sera perdu.'**
  String get contentRemoveNoteMessage;

  /// No description provided for @contentTitleHint.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get contentTitleHint;

  /// No description provided for @contentNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez ici…'**
  String get contentNoteHint;

  /// No description provided for @contentCaptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Légende de la photo…'**
  String get contentCaptionHint;

  /// No description provided for @contentUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Contenu indisponible'**
  String get contentUnavailable;

  /// No description provided for @contentEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contenu'**
  String get contentEmpty;

  /// No description provided for @contentHelpTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Comment composer le contenu'**
  String get contentHelpTooltip;

  /// No description provided for @contentHelpGesturesList.
  ///
  /// In fr, this message translates to:
  /// **'Glissez la poignée d’un bloc pour le déplacer. Touchez un bloc pour l’écrire ou le retirer.'**
  String get contentHelpGesturesList;

  /// No description provided for @contentHelpIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des photos et des notes : leur ordre est celui que verront vos lecteurs. La première photo sert de couverture, la première note de description.'**
  String get contentHelpIntro;

  /// No description provided for @contentPreview.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get contentPreview;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonGotIt.
  ///
  /// In fr, this message translates to:
  /// **'Compris'**
  String get commonGotIt;

  /// No description provided for @commonAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get commonAdd;

  /// No description provided for @contentBlankPage.
  ///
  /// In fr, this message translates to:
  /// **'Page blanche'**
  String get contentBlankPage;

  /// No description provided for @contentPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get contentPhoto;

  /// No description provided for @contentNote.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get contentNote;

  /// No description provided for @contentEditSaveFailed.
  ///
  /// In fr, this message translates to:
  /// **'La retouche n’a pas pu être enregistrée'**
  String get contentEditSaveFailed;

  /// No description provided for @contentRetouch.
  ///
  /// In fr, this message translates to:
  /// **'Retoucher'**
  String get contentRetouch;

  /// No description provided for @contentCaption.
  ///
  /// In fr, this message translates to:
  /// **'Légende'**
  String get contentCaption;

  /// No description provided for @unfollowConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus suivre {name} ?'**
  String unfollowConfirm(String name);

  /// No description provided for @unfollowFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de ne plus suivre {name}.'**
  String unfollowFailed(String name);

  /// No description provided for @followFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de suivre {name}.'**
  String followFailed(String name);

  /// No description provided for @followFollowing.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get followFollowing;

  /// No description provided for @followFollow.
  ///
  /// In fr, this message translates to:
  /// **'Suivre'**
  String get followFollow;

  /// No description provided for @createProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue !'**
  String get createProfileTitle;

  /// No description provided for @createProfileSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Créons votre profil'**
  String get createProfileSubtitle;

  /// No description provided for @createProfileExplanation.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le nom sous lequel vous serez identifié dans l’application.'**
  String get createProfileExplanation;

  /// No description provided for @createProfileInProgress.
  ///
  /// In fr, this message translates to:
  /// **'Création en cours...'**
  String get createProfileInProgress;

  /// No description provided for @commonContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// No description provided for @createTripTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un voyage'**
  String get createTripTitle;

  /// No description provided for @createTripSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Prépare ta prochaine aventure.'**
  String get createTripSubtitle;

  /// No description provided for @createTripNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau voyage'**
  String get createTripNew;

  /// No description provided for @tripDeleteUntitledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce voyage ?'**
  String get tripDeleteUntitledTitle;

  /// No description provided for @tripDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {title} » ?'**
  String tripDeleteTitle(String title);

  /// No description provided for @tripDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le tracé, la description et les photos seront perdus.'**
  String get tripDeleteMessage;

  /// No description provided for @tripNoDescription.
  ///
  /// In fr, this message translates to:
  /// **'Aucune description'**
  String get tripNoDescription;

  /// No description provided for @tripOptions.
  ///
  /// In fr, this message translates to:
  /// **'Options du voyage'**
  String get tripOptions;

  /// No description provided for @tripChangeStatus.
  ///
  /// In fr, this message translates to:
  /// **'Changer le statut'**
  String get tripChangeStatus;

  /// No description provided for @tripLibraryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun voyage pour l\'instant.'**
  String get tripLibraryEmpty;

  /// No description provided for @tripLibraryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Voyages'**
  String get tripLibraryTitle;

  /// No description provided for @tripCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} voyage} other{{count} voyages}}'**
  String tripCount(int count);

  /// No description provided for @tripLibraryLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les voyages.'**
  String get tripLibraryLoadFailed;

  /// No description provided for @editProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get editProfileTitle;

  /// No description provided for @bioLabel.
  ///
  /// In fr, this message translates to:
  /// **'Biographie'**
  String get bioLabel;

  /// No description provided for @bioHint.
  ///
  /// In fr, this message translates to:
  /// **'Présentez-vous...'**
  String get bioHint;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @bioEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune biographie renseignée.'**
  String get bioEmpty;

  /// No description provided for @editProfileTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfileTooltip;

  /// No description provided for @myProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get myProfile;

  /// No description provided for @profile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @followingEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun abonnement pour l\'instant.'**
  String get followingEmpty;

  /// No description provided for @followersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun abonné pour l\'instant.'**
  String get followersEmpty;

  /// No description provided for @listLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la liste.'**
  String get listLoadFailed;

  /// No description provided for @favorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get favorites;

  /// No description provided for @following.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get following;

  /// No description provided for @followers.
  ///
  /// In fr, this message translates to:
  /// **'Abonnés'**
  String get followers;

  /// No description provided for @profileNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce profil est introuvable.'**
  String get profileNotFound;

  /// No description provided for @userSearchTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un utilisateur'**
  String get userSearchTitle;

  /// No description provided for @userSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom d\'utilisateur…'**
  String get userSearchHint;

  /// No description provided for @commonClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get commonClear;

  /// No description provided for @userSearchIdle.
  ///
  /// In fr, this message translates to:
  /// **'Tapez le début d\'un nom pour trouver un utilisateur.'**
  String get userSearchIdle;

  /// No description provided for @userSearchNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur ne commence par « {query} ».'**
  String userSearchNoResult(String query);

  /// No description provided for @commonShowMore.
  ///
  /// In fr, this message translates to:
  /// **'Afficher plus'**
  String get commonShowMore;

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get signOut;

  /// No description provided for @signOutFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de se déconnecter.'**
  String get signOutFailed;

  /// No description provided for @deleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer votre compte ?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil, vos voyages, vos notes et vos photos seront effacés tout de suite et pour de bon.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été supprimé.'**
  String get deleteAccountDone;

  /// No description provided for @privacyPolicy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicy;

  /// No description provided for @backendReconnecting.
  ///
  /// In fr, this message translates to:
  /// **'Reconnexion…'**
  String get backendReconnecting;

  /// No description provided for @backendOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors connexion'**
  String get backendOffline;

  /// No description provided for @backendStillOffline.
  ///
  /// In fr, this message translates to:
  /// **'Toujours hors connexion'**
  String get backendStillOffline;

  /// No description provided for @backendReconnected.
  ///
  /// In fr, this message translates to:
  /// **'Reconnecté'**
  String get backendReconnected;

  /// No description provided for @backendReconnectingSemantics.
  ///
  /// In fr, this message translates to:
  /// **'Reconnexion au serveur en cours'**
  String get backendReconnectingSemantics;

  /// No description provided for @backendOfflineSemantics.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable. Appuyer pour réessayer.'**
  String get backendOfflineSemantics;

  /// No description provided for @updateAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version disponible'**
  String get updateAvailable;

  /// No description provided for @updateAvailableVersion.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version disponible ({version})'**
  String updateAvailableVersion(String version);

  /// No description provided for @updateDownload.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger'**
  String get updateDownload;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @homeNeedsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver vos voyages ici.'**
  String get homeNeedsAccount;

  /// No description provided for @tripsShowCards.
  ///
  /// In fr, this message translates to:
  /// **'Afficher en cartes'**
  String get tripsShowCards;

  /// No description provided for @tripsShowCompactList.
  ///
  /// In fr, this message translates to:
  /// **'Afficher en liste compacte'**
  String get tripsShowCompactList;

  /// No description provided for @filterTrips.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer les voyages'**
  String get filterTrips;

  /// No description provided for @filterMainMobility.
  ///
  /// In fr, this message translates to:
  /// **'Mobilité principale'**
  String get filterMainMobility;

  /// No description provided for @filterDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get filterDuration;

  /// No description provided for @filterDistance.
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get filterDistance;

  /// No description provided for @filterAny.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get filterAny;

  /// No description provided for @filterAtLeast.
  ///
  /// In fr, this message translates to:
  /// **'{value} et plus'**
  String filterAtLeast(String value);

  /// No description provided for @filterAtMost.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à {value}'**
  String filterAtMost(String value);

  /// No description provided for @filterBetween.
  ///
  /// In fr, this message translates to:
  /// **'{min} à {max}'**
  String filterBetween(String min, String max);

  /// No description provided for @filterReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get filterReset;

  /// No description provided for @filterApply.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get filterApply;

  /// No description provided for @atlasNoTripForFilters.
  ///
  /// In fr, this message translates to:
  /// **'Aucun voyage ne correspond à ces filtres ici.\nÉlargissez-les, ou changez de territoire.'**
  String get atlasNoTripForFilters;

  /// No description provided for @navAtlas.
  ///
  /// In fr, this message translates to:
  /// **'Atlas'**
  String get navAtlas;

  /// No description provided for @navDiscover.
  ///
  /// In fr, this message translates to:
  /// **'Découverte'**
  String get navDiscover;

  /// No description provided for @feedForYou.
  ///
  /// In fr, this message translates to:
  /// **'Pour moi'**
  String get feedForYou;

  /// No description provided for @feedTrending.
  ///
  /// In fr, this message translates to:
  /// **'Tendances'**
  String get feedTrending;

  /// No description provided for @feedLatest.
  ///
  /// In fr, this message translates to:
  /// **'Nouveautés'**
  String get feedLatest;

  /// No description provided for @feedLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les voyages.\nTirez pour réessayer.'**
  String get feedLoadFailed;

  /// No description provided for @feedFollowingNeedsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour voir les nouveaux voyages des comptes que vous suivez.'**
  String get feedFollowingNeedsAccount;

  /// No description provided for @feedFollowingEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun voyage des comptes que vous suivez pour l\'instant.'**
  String get feedFollowingEmpty;

  /// No description provided for @territoryWorld.
  ///
  /// In fr, this message translates to:
  /// **'Monde'**
  String get territoryWorld;

  /// No description provided for @territoryContinent.
  ///
  /// In fr, this message translates to:
  /// **'Continent'**
  String get territoryContinent;

  /// No description provided for @territoryCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get territoryCountry;

  /// No description provided for @territoryRegion.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get territoryRegion;

  /// No description provided for @territorySubregion.
  ///
  /// In fr, this message translates to:
  /// **'Département'**
  String get territorySubregion;

  /// No description provided for @territoryLocality.
  ///
  /// In fr, this message translates to:
  /// **'Commune'**
  String get territoryLocality;

  /// No description provided for @territoriesSelected.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} territoire choisi} other{{count} territoires choisis}}'**
  String territoriesSelected(int count);

  /// No description provided for @atlasNoTripAtScale.
  ///
  /// In fr, this message translates to:
  /// **'Aucun voyage à cette échelle.\nEssayez une échelle plus large, ou plus fine.'**
  String get atlasNoTripAtScale;

  /// No description provided for @territorySearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Un continent, un pays, une région…'**
  String get territorySearchHint;

  /// No description provided for @searchInProgress.
  ///
  /// In fr, this message translates to:
  /// **'Recherche…'**
  String get searchInProgress;

  /// No description provided for @territorySearchEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun territoire'**
  String get territorySearchEmpty;

  /// No description provided for @atlasUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Atlas indisponible'**
  String get atlasUnavailable;

  /// No description provided for @atlasEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun territoire importé'**
  String get atlasEmpty;

  /// No description provided for @atlasGoUpTo.
  ///
  /// In fr, this message translates to:
  /// **'Remonter à {name}'**
  String atlasGoUpTo(String name);

  /// No description provided for @baseMapTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fond de carte'**
  String get baseMapTitle;

  /// No description provided for @baseMapHighlight.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en avant'**
  String get baseMapHighlight;

  /// No description provided for @baseMapPastel.
  ///
  /// In fr, this message translates to:
  /// **'Pastel'**
  String get baseMapPastel;

  /// No description provided for @baseMapNight.
  ///
  /// In fr, this message translates to:
  /// **'Nuit'**
  String get baseMapNight;

  /// No description provided for @baseMapSatellite.
  ///
  /// In fr, this message translates to:
  /// **'Satellite'**
  String get baseMapSatellite;

  /// No description provided for @networkWalk.
  ///
  /// In fr, this message translates to:
  /// **'GR et sentiers'**
  String get networkWalk;

  /// No description provided for @networkBike.
  ///
  /// In fr, this message translates to:
  /// **'Pistes cyclables'**
  String get networkBike;

  /// No description provided for @networkTrain.
  ///
  /// In fr, this message translates to:
  /// **'Voies ferrées'**
  String get networkTrain;

  /// No description provided for @networkFerry.
  ///
  /// In fr, this message translates to:
  /// **'Lignes de ferry'**
  String get networkFerry;

  /// No description provided for @networkBus.
  ///
  /// In fr, this message translates to:
  /// **'Lignes de bus'**
  String get networkBus;

  /// No description provided for @pathUnnamed.
  ///
  /// In fr, this message translates to:
  /// **'Aucun nom connu pour ce tracé'**
  String get pathUnnamed;

  /// No description provided for @pathUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Nom du tracé indisponible, réessayez plus tard.'**
  String get pathUnavailable;

  /// No description provided for @pathCycleway.
  ///
  /// In fr, this message translates to:
  /// **'Piste cyclable, hors des grandes véloroutes'**
  String get pathCycleway;

  /// No description provided for @pathTrail.
  ///
  /// In fr, this message translates to:
  /// **'Chemin, hors des sentiers balisés'**
  String get pathTrail;

  /// No description provided for @familyAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get familyAll;

  /// No description provided for @familyGrPays.
  ///
  /// In fr, this message translates to:
  /// **'GR de pays'**
  String get familyGrPays;

  /// No description provided for @familyCompostelle.
  ///
  /// In fr, this message translates to:
  /// **'Saint-Jacques-de-Compostelle'**
  String get familyCompostelle;

  /// No description provided for @familyEuropeanPaths.
  ///
  /// In fr, this message translates to:
  /// **'Sentiers européens (E)'**
  String get familyEuropeanPaths;

  /// No description provided for @poiZoomIn.
  ///
  /// In fr, this message translates to:
  /// **'Zoomez pour voir les points d\'intérêt'**
  String get poiZoomIn;

  /// No description provided for @poiZoomInForOthers.
  ///
  /// In fr, this message translates to:
  /// **'Zoomez pour voir les autres points d\'intérêt'**
  String get poiZoomInForOthers;

  /// No description provided for @poiLayerUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Points d\'intérêt indisponibles'**
  String get poiLayerUnavailable;

  /// No description provided for @routeTraceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Tracé indisponible'**
  String get routeTraceUnavailable;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonLoading;

  /// No description provided for @poiZoomToSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Zoomez pour les voir tous'**
  String get poiZoomToSeeAll;

  /// No description provided for @poiShowOnMap.
  ///
  /// In fr, this message translates to:
  /// **'Afficher sur la carte'**
  String get poiShowOnMap;

  /// No description provided for @osmAttribution.
  ///
  /// In fr, this message translates to:
  /// **'Données © les contributeurs d\'OpenStreetMap'**
  String get osmAttribution;

  /// No description provided for @bikesYes.
  ///
  /// In fr, this message translates to:
  /// **'Vélos acceptés'**
  String get bikesYes;

  /// No description provided for @bikesSome.
  ///
  /// In fr, this message translates to:
  /// **'Vélos sous conditions : à vérifier auprès de la compagnie'**
  String get bikesSome;

  /// No description provided for @bikesNo.
  ///
  /// In fr, this message translates to:
  /// **'Vélos refusés'**
  String get bikesNo;

  /// No description provided for @bikesUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Vélos : on ne sait pas'**
  String get bikesUnknown;

  /// No description provided for @coachAttribution.
  ///
  /// In fr, this message translates to:
  /// **'Autocars : FlixBus et BlaBlaCar Bus (ODbL), Entur (NLOD), National Transport Authority (CC BY 4.0)'**
  String get coachAttribution;

  /// No description provided for @locateMe.
  ///
  /// In fr, this message translates to:
  /// **'Me localiser'**
  String get locateMe;

  /// No description provided for @zoomIn.
  ///
  /// In fr, this message translates to:
  /// **'Zoom avant'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In fr, this message translates to:
  /// **'Zoom arrière'**
  String get zoomOut;

  /// No description provided for @recent.
  ///
  /// In fr, this message translates to:
  /// **'Récent'**
  String get recent;

  /// No description provided for @unavailable.
  ///
  /// In fr, this message translates to:
  /// **'Indisponible'**
  String get unavailable;

  /// No description provided for @navMap.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get navMap;

  /// No description provided for @navPeople.
  ///
  /// In fr, this message translates to:
  /// **'Personnes'**
  String get navPeople;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @loadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de chargement : {error}'**
  String loadError(String error);

  /// No description provided for @placeSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Lieu, camping, personne…'**
  String get placeSearchHint;

  /// No description provided for @searchRecent.
  ///
  /// In fr, this message translates to:
  /// **'Recherches récentes'**
  String get searchRecent;

  /// No description provided for @searchHere.
  ///
  /// In fr, this message translates to:
  /// **'Dans cette zone'**
  String get searchHere;

  /// No description provided for @searchTripsHere.
  ///
  /// In fr, this message translates to:
  /// **'Voyages des utilisateurs'**
  String get searchTripsHere;

  /// No description provided for @tripsLayer.
  ///
  /// In fr, this message translates to:
  /// **'Voyages'**
  String get tripsLayer;

  /// No description provided for @tripsLayerEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun voyage dans cette zone'**
  String get tripsLayerEmpty;

  /// No description provided for @tripsLayerUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Voyages indisponibles'**
  String get tripsLayerUnavailable;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get search;

  /// No description provided for @authorProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil de l’auteur'**
  String get authorProfile;

  /// No description provided for @profileOf.
  ///
  /// In fr, this message translates to:
  /// **'Profil de {name}'**
  String profileOf(String name);

  /// No description provided for @cursorDrawFromHere.
  ///
  /// In fr, this message translates to:
  /// **'Dessiner depuis ici'**
  String get cursorDrawFromHere;

  /// No description provided for @cursorTraceFromHere.
  ///
  /// In fr, this message translates to:
  /// **'Tracer depuis ici'**
  String get cursorTraceFromHere;

  /// No description provided for @cursorComputeToHere.
  ///
  /// In fr, this message translates to:
  /// **'Calculer jusqu’ici'**
  String get cursorComputeToHere;

  /// No description provided for @cursorStraightToHere.
  ///
  /// In fr, this message translates to:
  /// **'Ligne droite jusqu’ici'**
  String get cursorStraightToHere;

  /// No description provided for @cursorRouteStart.
  ///
  /// In fr, this message translates to:
  /// **'Départ de la route'**
  String get cursorRouteStart;

  /// No description provided for @cursorRouteEnd.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée de la route'**
  String get cursorRouteEnd;

  /// No description provided for @cursorOnRoute.
  ///
  /// In fr, this message translates to:
  /// **'Sur la route'**
  String get cursorOnRoute;

  /// No description provided for @cursorCreateWaypoint.
  ///
  /// In fr, this message translates to:
  /// **'Créer une étape ici'**
  String get cursorCreateWaypoint;

  /// No description provided for @cursorCreatePin.
  ///
  /// In fr, this message translates to:
  /// **'Créer un pin ici'**
  String get cursorCreatePin;

  /// No description provided for @cursorMoveOrigin.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer le départ ici'**
  String get cursorMoveOrigin;

  /// No description provided for @cursorFindRoute.
  ///
  /// In fr, this message translates to:
  /// **'Trouver une route'**
  String get cursorFindRoute;

  /// No description provided for @tripLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le voyage'**
  String get tripLoadFailed;

  /// No description provided for @tripDeletedByAuthor.
  ///
  /// In fr, this message translates to:
  /// **'Ce voyage a été supprimé par son auteur'**
  String get tripDeletedByAuthor;

  /// No description provided for @tripDeletedByAuthorTitled.
  ///
  /// In fr, this message translates to:
  /// **'« {title} » a été supprimé par son auteur'**
  String tripDeletedByAuthorTitled(String title);

  /// No description provided for @notebookTitle.
  ///
  /// In fr, this message translates to:
  /// **'Carnet du voyage'**
  String get notebookTitle;

  /// No description provided for @originOnlyHint.
  ///
  /// In fr, this message translates to:
  /// **'Ce voyage n’a que son départ. Tracez depuis lui, ou cherchez un lieu pour y aller.'**
  String get originOnlyHint;

  /// No description provided for @originMove.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer le départ'**
  String get originMove;

  /// No description provided for @originTraceFrom.
  ///
  /// In fr, this message translates to:
  /// **'Tracer depuis'**
  String get originTraceFrom;

  /// No description provided for @backToDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get backToDay;

  /// No description provided for @backToTrip.
  ///
  /// In fr, this message translates to:
  /// **'Voyage'**
  String get backToTrip;

  /// No description provided for @tripNoContentYet.
  ///
  /// In fr, this message translates to:
  /// **'Ce voyage n’a pas encore de contenu'**
  String get tripNoContentYet;

  /// No description provided for @tripEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le voyage'**
  String get tripEdit;

  /// No description provided for @mobility.
  ///
  /// In fr, this message translates to:
  /// **'Mobilité'**
  String get mobility;

  /// No description provided for @backToTripTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Retour au voyage'**
  String get backToTripTooltip;

  /// No description provided for @toolPencil.
  ///
  /// In fr, this message translates to:
  /// **'Crayon'**
  String get toolPencil;

  /// No description provided for @toolLines.
  ///
  /// In fr, this message translates to:
  /// **'Lignes'**
  String get toolLines;

  /// No description provided for @toolEraser.
  ///
  /// In fr, this message translates to:
  /// **'Gomme'**
  String get toolEraser;

  /// No description provided for @magnetOn.
  ///
  /// In fr, this message translates to:
  /// **'Aimant allumé : les traits se posent sur les voies'**
  String get magnetOn;

  /// No description provided for @magnetOff.
  ///
  /// In fr, this message translates to:
  /// **'Aimant éteint : tracé libre'**
  String get magnetOff;

  /// No description provided for @magnetNoNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Aimant : aucune voie à suivre pour cette mobilité'**
  String get magnetNoNetwork;

  /// No description provided for @magnetNoWay.
  ///
  /// In fr, this message translates to:
  /// **'Aucune voie à suivre ici, trait non recalé'**
  String get magnetNoWay;

  /// No description provided for @magnetOffline.
  ///
  /// In fr, this message translates to:
  /// **'Réseau indisponible, trait non recalé'**
  String get magnetOffline;

  /// No description provided for @magnetSlow.
  ///
  /// In fr, this message translates to:
  /// **'Recalage trop long, trait non recalé'**
  String get magnetSlow;

  /// No description provided for @magnetFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le recalage a échoué, trait non recalé'**
  String get magnetFailed;

  /// No description provided for @pencilLayer.
  ///
  /// In fr, this message translates to:
  /// **'{layer} · {mobility}'**
  String pencilLayer(String layer, String mobility);

  /// No description provided for @pencilContinues.
  ///
  /// In fr, this message translates to:
  /// **'Prolonge {layer}'**
  String pencilContinues(String layer);

  /// No description provided for @pencilRedraws.
  ///
  /// In fr, this message translates to:
  /// **'Redessine {layer}'**
  String pencilRedraws(String layer);

  /// No description provided for @pencilNewLayer.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau calque · {mobility}'**
  String pencilNewLayer(String mobility);

  /// No description provided for @pencilNewLayerAfter.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau calque · {mobility}, à la suite de {layer}'**
  String pencilNewLayerAfter(String mobility, String layer);

  /// No description provided for @pencilNewLayerFrom.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau calque · {mobility}, depuis {layer}'**
  String pencilNewLayerFrom(String mobility, String layer);

  /// No description provided for @pencilIdle.
  ///
  /// In fr, this message translates to:
  /// **'Tracez depuis un tracé ou la route'**
  String get pencilIdle;

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In fr, this message translates to:
  /// **'Rétablir'**
  String get redo;

  /// No description provided for @pinPlace.
  ///
  /// In fr, this message translates to:
  /// **'Placer un pin'**
  String get pinPlace;

  /// No description provided for @routeExtendToHere.
  ///
  /// In fr, this message translates to:
  /// **'Avancer la route jusqu\'ici'**
  String get routeExtendToHere;

  /// No description provided for @pointDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le point'**
  String get pointDelete;

  /// No description provided for @annotationUndocumentedPath.
  ///
  /// In fr, this message translates to:
  /// **'Chemin non documenté'**
  String get annotationUndocumentedPath;

  /// No description provided for @annotationImpassable.
  ///
  /// In fr, this message translates to:
  /// **'Impraticable'**
  String get annotationImpassable;

  /// No description provided for @annotationHazard.
  ///
  /// In fr, this message translates to:
  /// **'Danger'**
  String get annotationHazard;

  /// No description provided for @annotationScenic.
  ///
  /// In fr, this message translates to:
  /// **'Point de vue'**
  String get annotationScenic;

  /// No description provided for @annotationHint.
  ///
  /// In fr, this message translates to:
  /// **'Annotation : {type}'**
  String annotationHint(String type);

  /// No description provided for @annotationPlaceHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la carte pour placer l\'annotation.'**
  String get annotationPlaceHint;

  /// No description provided for @waypointAdjustHint.
  ///
  /// In fr, this message translates to:
  /// **'Glissez l’étape ou son ancre pour l’ajuster.'**
  String get waypointAdjustHint;

  /// No description provided for @waypointDetachToPin.
  ///
  /// In fr, this message translates to:
  /// **'Détacher en pin'**
  String get waypointDetachToPin;

  /// No description provided for @waypointDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l’étape'**
  String get waypointDelete;

  /// No description provided for @waypointDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette étape ?'**
  String get waypointDeleteTitle;

  /// No description provided for @waypointDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle disparaît du voyage, ainsi que sa halte éventuelle.'**
  String get waypointDeleteMessage;

  /// No description provided for @gpsRecordFailed.
  ///
  /// In fr, this message translates to:
  /// **'La trace n\'a pas pu être enregistrée : {reason}'**
  String gpsRecordFailed(String reason);

  /// No description provided for @gpsConfrontFailed.
  ///
  /// In fr, this message translates to:
  /// **'Confrontation impossible : {reason}'**
  String gpsConfrontFailed(String reason);

  /// No description provided for @gpsTrackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Trace GPS'**
  String get gpsTrackTitle;

  /// No description provided for @gpsTrackKept.
  ///
  /// In fr, this message translates to:
  /// **'La trace est gardée en calque géolocalisé.'**
  String get gpsTrackKept;

  /// No description provided for @gpsNoItinerary.
  ///
  /// In fr, this message translates to:
  /// **'Le voyage ne suit pas d\'itinéraire : rien à confronter. Suivez un calque composé pour que la trace le valide.'**
  String get gpsNoItinerary;

  /// No description provided for @gpsNotFollowing.
  ///
  /// In fr, this message translates to:
  /// **'La trace ne suit l\'itinéraire nulle part en avant de la route.'**
  String get gpsNotFollowing;

  /// No description provided for @gpsFollowing.
  ///
  /// In fr, this message translates to:
  /// **'La trace suit l\'itinéraire en avant de la route : elle peut avancer jusqu\'au dernier point suivi.'**
  String get gpsFollowing;

  /// No description provided for @gpsNoDetour.
  ///
  /// In fr, this message translates to:
  /// **'Aucun écart avec l\'itinéraire.'**
  String get gpsNoDetour;

  /// No description provided for @gpsAdvanceRoute.
  ///
  /// In fr, this message translates to:
  /// **'Avancer la route'**
  String get gpsAdvanceRoute;

  /// No description provided for @gpsDetour.
  ///
  /// In fr, this message translates to:
  /// **'Écart {number}'**
  String gpsDetour(int number);

  /// No description provided for @gpsDetourOpen.
  ///
  /// In fr, this message translates to:
  /// **'La trace quitte l\'itinéraire et ne le rejoint pas.'**
  String get gpsDetourOpen;

  /// No description provided for @gpsDetourRejoins.
  ///
  /// In fr, this message translates to:
  /// **'Quitte l\'itinéraire puis le rejoint {distance} plus loin, à vol d\'oiseau.'**
  String gpsDetourRejoins(String distance);

  /// No description provided for @gpsAdopt.
  ///
  /// In fr, this message translates to:
  /// **'Adopter'**
  String get gpsAdopt;

  /// No description provided for @gpsRecording.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement GPS en cours…'**
  String get gpsRecording;

  /// No description provided for @gpsPointsRecorded.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} point enregistré} other{{count} points enregistrés}}'**
  String gpsPointsRecorded(int count);

  /// No description provided for @gpsCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l\'enregistrement ?'**
  String get gpsCancelTitle;

  /// No description provided for @gpsCancelMessage.
  ///
  /// In fr, this message translates to:
  /// **'La trace GPS sera perdue.'**
  String get gpsCancelMessage;

  /// No description provided for @gpsCancelConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Annuler l\'enregistrement'**
  String get gpsCancelConfirm;

  /// No description provided for @gpsAsLayer.
  ///
  /// In fr, this message translates to:
  /// **'En calque'**
  String get gpsAsLayer;

  /// No description provided for @routeComputing.
  ///
  /// In fr, this message translates to:
  /// **'Calcul de l’itinéraire…'**
  String get routeComputing;

  /// No description provided for @routeAdvanceFailed.
  ///
  /// In fr, this message translates to:
  /// **'La route n\'a pas pu avancer'**
  String get routeAdvanceFailed;

  /// No description provided for @routeRetreatFailed.
  ///
  /// In fr, this message translates to:
  /// **'La route n\'a pas pu reculer'**
  String get routeRetreatFailed;

  /// No description provided for @routeFollowFailed.
  ///
  /// In fr, this message translates to:
  /// **'La route n\'a pas pu suivre'**
  String get routeFollowFailed;

  /// No description provided for @actionFailed.
  ///
  /// In fr, this message translates to:
  /// **'{action} : {reason}'**
  String actionFailed(String action, String reason);

  /// No description provided for @layerCreateFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le calque n\'a pas pu être créé : {error}'**
  String layerCreateFailed(String error);

  /// No description provided for @pinToWaypointFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le pin n\'a pas pu rejoindre la route'**
  String get pinToWaypointFailed;

  /// No description provided for @waypointToPinFailed.
  ///
  /// In fr, this message translates to:
  /// **'L\'étape n\'a pas pu quitter la route'**
  String get waypointToPinFailed;

  /// No description provided for @layerNotTouchingAssembly.
  ///
  /// In fr, this message translates to:
  /// **'Ce calque ne touche pas l\'assemblage, ni bout à bout ni à un raccord.'**
  String get layerNotTouchingAssembly;

  /// No description provided for @layerMergeTooFew.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez au moins deux calques à fusionner.'**
  String get layerMergeTooFew;

  /// No description provided for @layerMergeImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Ces calques ne fusionnent pas : ils doivent avoir la même mobilité et se toucher bout à bout, ou l\'un être posé sur l\'autre par ses deux bouts.'**
  String get layerMergeImpossible;

  /// No description provided for @layerComposeTooFew.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez au moins deux calques.'**
  String get layerComposeTooFew;

  /// No description provided for @layerComposeNotChained.
  ///
  /// In fr, this message translates to:
  /// **'Ces calques ne se touchent pas, ni bout à bout ni à un raccord au milieu de l\'un d\'eux.'**
  String get layerComposeNotChained;

  /// No description provided for @layerFolderInFolder.
  ///
  /// In fr, this message translates to:
  /// **'Un dossier ne se range pas dans un autre.'**
  String get layerFolderInFolder;

  /// No description provided for @layerNewFolder.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau dossier'**
  String get layerNewFolder;

  /// No description provided for @layerLeaveFolder.
  ///
  /// In fr, this message translates to:
  /// **'Sortir du dossier'**
  String get layerLeaveFolder;

  /// No description provided for @layerNameFolder.
  ///
  /// In fr, this message translates to:
  /// **'Nommer le dossier'**
  String get layerNameFolder;

  /// No description provided for @layerName.
  ///
  /// In fr, this message translates to:
  /// **'Nommer'**
  String get layerName;

  /// No description provided for @layerFolderNumbered.
  ///
  /// In fr, this message translates to:
  /// **'Dossier {number}'**
  String layerFolderNumbered(int number);

  /// No description provided for @layerNumbered.
  ///
  /// In fr, this message translates to:
  /// **'Calque {number}'**
  String layerNumbered(int number);

  /// No description provided for @layerAssemblyNumbered.
  ///
  /// In fr, this message translates to:
  /// **'Assemblage {number}'**
  String layerAssemblyNumbered(int number);

  /// No description provided for @layerFolderEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Dossier vide'**
  String get layerFolderEmpty;

  /// No description provided for @layerCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} calque} other{{count} calques}}'**
  String layerCount(int count);

  /// No description provided for @layerFollowedItinerary.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire suivi : la route avance sur lui'**
  String get layerFollowedItinerary;

  /// No description provided for @layerAssemblyOf.
  ///
  /// In fr, this message translates to:
  /// **'Assemblage de {count} calques, sans les modifier'**
  String layerAssemblyOf(int count);

  /// No description provided for @layerFreeLine.
  ///
  /// In fr, this message translates to:
  /// **'Ligne libre'**
  String get layerFreeLine;

  /// No description provided for @layerOfficialRoute.
  ///
  /// In fr, this message translates to:
  /// **'D\'après l\'itinéraire officiel {name}'**
  String layerOfficialRoute(String name);

  /// No description provided for @layersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun calque : tracez au crayon pour en créer un.'**
  String get layersEmpty;

  /// No description provided for @layersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Calques'**
  String get layersTitle;

  /// No description provided for @layerDeleteSelection.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer (dossiers et assemblages avec leurs calques)'**
  String get layerDeleteSelection;

  /// No description provided for @layerMerge.
  ///
  /// In fr, this message translates to:
  /// **'Fusionner en un seul calque'**
  String get layerMerge;

  /// No description provided for @layerFile.
  ///
  /// In fr, this message translates to:
  /// **'Ranger dans un dossier'**
  String get layerFile;

  /// No description provided for @layerAssemble.
  ///
  /// In fr, this message translates to:
  /// **'Assembler, sans les modifier'**
  String get layerAssemble;

  /// No description provided for @layerToggleVisibility.
  ///
  /// In fr, this message translates to:
  /// **'Masquer ou montrer'**
  String get layerToggleVisibility;

  /// No description provided for @selectionClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la sélection'**
  String get selectionClose;

  /// No description provided for @itineraryUnfollow.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus suivre cet itinéraire'**
  String get itineraryUnfollow;

  /// No description provided for @itineraryFollow.
  ///
  /// In fr, this message translates to:
  /// **'Suivre cet itinéraire'**
  String get itineraryFollow;

  /// No description provided for @layerDisassemble.
  ///
  /// In fr, this message translates to:
  /// **'Désassembler (les calques restent)'**
  String get layerDisassemble;

  /// No description provided for @layerConfront.
  ///
  /// In fr, this message translates to:
  /// **'Confronter à l\'itinéraire suivi'**
  String get layerConfront;

  /// No description provided for @commonHide.
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get commonHide;

  /// No description provided for @commonShow.
  ///
  /// In fr, this message translates to:
  /// **'Afficher'**
  String get commonShow;

  /// No description provided for @pinUntitled.
  ///
  /// In fr, this message translates to:
  /// **'Pin sans titre'**
  String get pinUntitled;

  /// No description provided for @pinAttachToRoute.
  ///
  /// In fr, this message translates to:
  /// **'Accrocher à la route'**
  String get pinAttachToRoute;

  /// No description provided for @pinDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le pin'**
  String get pinDelete;

  /// No description provided for @pinOnLayer.
  ///
  /// In fr, this message translates to:
  /// **'Posé sur un calque : il deviendra une étape quand la route y passera.'**
  String get pinOnLayer;

  /// No description provided for @pinDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce pin ?'**
  String get pinDeleteTitle;

  /// No description provided for @pinDeleteMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il disparaîtra du voyage.'**
  String get pinDeleteMessage;

  /// No description provided for @pinEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le pin'**
  String get pinEditTitle;

  /// No description provided for @dayUnnumbered.
  ///
  /// In fr, this message translates to:
  /// **'Journée'**
  String get dayUnnumbered;

  /// No description provided for @dayNumbered.
  ///
  /// In fr, this message translates to:
  /// **'Jour {number}'**
  String dayNumbered(int number);

  /// No description provided for @dayPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get dayPrevious;

  /// No description provided for @dayNext.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get dayNext;

  /// No description provided for @legPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Morceau précédent'**
  String get legPrevious;

  /// No description provided for @legNext.
  ///
  /// In fr, this message translates to:
  /// **'Morceau suivant'**
  String get legNext;

  /// No description provided for @leg.
  ///
  /// In fr, this message translates to:
  /// **'Morceau'**
  String get leg;

  /// No description provided for @legGone.
  ///
  /// In fr, this message translates to:
  /// **'Ce morceau n’existe plus : la route a changé.'**
  String get legGone;

  /// No description provided for @contentAvailableAfterStay.
  ///
  /// In fr, this message translates to:
  /// **'Contenu disponible dès que la halte est enregistrée.'**
  String get contentAvailableAfterStay;

  /// No description provided for @ascent.
  ///
  /// In fr, this message translates to:
  /// **'Dénivelé positif'**
  String get ascent;

  /// No description provided for @descent.
  ///
  /// In fr, this message translates to:
  /// **'Dénivelé négatif'**
  String get descent;

  /// No description provided for @waypointPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Étape précédente'**
  String get waypointPrevious;

  /// No description provided for @waypointNext.
  ///
  /// In fr, this message translates to:
  /// **'Étape suivante'**
  String get waypointNext;

  /// No description provided for @newPosition.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle position'**
  String get newPosition;

  /// No description provided for @stageEnd.
  ///
  /// In fr, this message translates to:
  /// **'Fin d\'étape'**
  String get stageEnd;

  /// No description provided for @originPlaceHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la carte ou cherchez un lieu pour poser le départ.'**
  String get originPlaceHint;

  /// No description provided for @originAdjustHint.
  ///
  /// In fr, this message translates to:
  /// **'Déplacez le point pour ajuster le départ.'**
  String get originAdjustHint;

  /// No description provided for @originStartHere.
  ///
  /// In fr, this message translates to:
  /// **'Commencer ici'**
  String get originStartHere;

  /// No description provided for @originDragHint.
  ///
  /// In fr, this message translates to:
  /// **'Glissez sur la carte pour déplacer le départ.'**
  String get originDragHint;

  /// No description provided for @commonDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get commonDone;

  /// No description provided for @tripTitleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Titre du voyage'**
  String get tripTitleLabel;

  /// No description provided for @commonSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get commonSkip;

  /// No description provided for @commonCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get commonCreate;

  /// No description provided for @startTripHere.
  ///
  /// In fr, this message translates to:
  /// **'Commencer un voyage ici'**
  String get startTripHere;

  /// No description provided for @addToTrip.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter à un voyage'**
  String get addToTrip;

  /// No description provided for @addedToTrip.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté à « {title} »'**
  String addedToTrip(String title);

  /// No description provided for @yourLocation.
  ///
  /// In fr, this message translates to:
  /// **'Votre position'**
  String get yourLocation;

  /// No description provided for @roadMotorway.
  ///
  /// In fr, this message translates to:
  /// **'Autoroute'**
  String get roadMotorway;

  /// No description provided for @roadTrunk.
  ///
  /// In fr, this message translates to:
  /// **'Voie rapide'**
  String get roadTrunk;

  /// No description provided for @roadPrimary.
  ///
  /// In fr, this message translates to:
  /// **'Route nationale'**
  String get roadPrimary;

  /// No description provided for @roadSecondary.
  ///
  /// In fr, this message translates to:
  /// **'Route départementale'**
  String get roadSecondary;

  /// No description provided for @roadTertiary.
  ///
  /// In fr, this message translates to:
  /// **'Route secondaire'**
  String get roadTertiary;

  /// No description provided for @roadLocal.
  ///
  /// In fr, this message translates to:
  /// **'Rue ou voie communale'**
  String get roadLocal;

  /// No description provided for @roadService.
  ///
  /// In fr, this message translates to:
  /// **'Voie de service'**
  String get roadService;

  /// No description provided for @roadTrack.
  ///
  /// In fr, this message translates to:
  /// **'Chemin'**
  String get roadTrack;

  /// No description provided for @roadMountainBike.
  ///
  /// In fr, this message translates to:
  /// **'Tout terrain (VTT)'**
  String get roadMountainBike;

  /// No description provided for @roadCycleway.
  ///
  /// In fr, this message translates to:
  /// **'Piste cyclable'**
  String get roadCycleway;

  /// No description provided for @roadPath.
  ///
  /// In fr, this message translates to:
  /// **'Sentier ou voie piétonne'**
  String get roadPath;

  /// No description provided for @roadSteps.
  ///
  /// In fr, this message translates to:
  /// **'Escaliers'**
  String get roadSteps;

  /// No description provided for @roadFerry.
  ///
  /// In fr, this message translates to:
  /// **'Bac'**
  String get roadFerry;

  /// No description provided for @roadOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get roadOther;

  /// No description provided for @surfacePavedSmooth.
  ///
  /// In fr, this message translates to:
  /// **'Revêtement lisse'**
  String get surfacePavedSmooth;

  /// No description provided for @surfacePaved.
  ///
  /// In fr, this message translates to:
  /// **'Revêtu'**
  String get surfacePaved;

  /// No description provided for @surfacePavedRough.
  ///
  /// In fr, this message translates to:
  /// **'Revêtu irrégulier'**
  String get surfacePavedRough;

  /// No description provided for @surfaceCompacted.
  ///
  /// In fr, this message translates to:
  /// **'Terre compactée'**
  String get surfaceCompacted;

  /// No description provided for @surfaceDirt.
  ///
  /// In fr, this message translates to:
  /// **'Terre'**
  String get surfaceDirt;

  /// No description provided for @surfaceGravel.
  ///
  /// In fr, this message translates to:
  /// **'Gravier'**
  String get surfaceGravel;

  /// No description provided for @surfacePath.
  ///
  /// In fr, this message translates to:
  /// **'Sentier'**
  String get surfacePath;

  /// No description provided for @surfaceImpassable.
  ///
  /// In fr, this message translates to:
  /// **'Impraticable'**
  String get surfaceImpassable;

  /// No description provided for @surfaceUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Inconnu'**
  String get surfaceUnknown;

  /// No description provided for @cycleSeparated.
  ///
  /// In fr, this message translates to:
  /// **'Piste cyclable'**
  String get cycleSeparated;

  /// No description provided for @cycleLane.
  ///
  /// In fr, this message translates to:
  /// **'Bande cyclable'**
  String get cycleLane;

  /// No description provided for @cycleShared.
  ///
  /// In fr, this message translates to:
  /// **'Voie partagée'**
  String get cycleShared;

  /// No description provided for @cycleNone.
  ///
  /// In fr, this message translates to:
  /// **'Sans aménagement'**
  String get cycleNone;

  /// No description provided for @insightsRecomputeFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le recalcul a échoué, réessaie dans un instant.'**
  String get insightsRecomputeFailed;

  /// No description provided for @insightsLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les informations du parcours.'**
  String get insightsLoadFailed;

  /// No description provided for @insightsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Parcours'**
  String get insightsTitle;

  /// No description provided for @insightsNotComputed.
  ///
  /// In fr, this message translates to:
  /// **'Le dénivelé et la nature des voies ne sont pas encore calculés.'**
  String get insightsNotComputed;

  /// No description provided for @insightsCompute.
  ///
  /// In fr, this message translates to:
  /// **'Calculer'**
  String get insightsCompute;

  /// No description provided for @insightsStale.
  ///
  /// In fr, this message translates to:
  /// **'La route a changé depuis le dernier calcul : ces valeurs peuvent ne plus correspondre.'**
  String get insightsStale;

  /// No description provided for @insightsRecompute.
  ///
  /// In fr, this message translates to:
  /// **'Recalculer'**
  String get insightsRecompute;

  /// No description provided for @insightsNoElevation.
  ///
  /// In fr, this message translates to:
  /// **'Pas de données d’altitude pour ce parcours.'**
  String get insightsNoElevation;

  /// No description provided for @insightsElevationFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le dénivelé n\'a pas pu être calculé.'**
  String get insightsElevationFailed;

  /// No description provided for @insightsNoWays.
  ///
  /// In fr, this message translates to:
  /// **'Aucune voie à analyser : le tracé est à main levée ou hors réseau.'**
  String get insightsNoWays;

  /// No description provided for @insightsWaysFailed.
  ///
  /// In fr, this message translates to:
  /// **'La nature des voies n\'a pas pu être calculée.'**
  String get insightsWaysFailed;

  /// No description provided for @insightsRoadKind.
  ///
  /// In fr, this message translates to:
  /// **'Type de voie'**
  String get insightsRoadKind;

  /// No description provided for @insightsCycle.
  ///
  /// In fr, this message translates to:
  /// **'Aménagement cyclable'**
  String get insightsCycle;

  /// No description provided for @insightsSurface.
  ///
  /// In fr, this message translates to:
  /// **'Revêtement'**
  String get insightsSurface;

  /// No description provided for @insightsCoverage.
  ///
  /// In fr, this message translates to:
  /// **'Nature connue sur {percent} % du parcours : le reste est tracé à main levée ou hors du réseau.'**
  String insightsCoverage(int percent);

  /// No description provided for @insightsOthers.
  ///
  /// In fr, this message translates to:
  /// **'Autres'**
  String get insightsOthers;

  /// No description provided for @shareOfLength.
  ///
  /// In fr, this message translates to:
  /// **'{percent} % · {distance}'**
  String shareOfLength(int percent, String distance);

  /// No description provided for @errorBadInput.
  ///
  /// In fr, this message translates to:
  /// **'Une des valeurs saisies n\'est pas acceptée.'**
  String get errorBadInput;

  /// No description provided for @errorOutdatedApp.
  ///
  /// In fr, this message translates to:
  /// **'Cette version de l\'application n\'est plus comprise par le serveur. Mettez-la à jour.'**
  String get errorOutdatedApp;

  /// No description provided for @errorCannotFollowSelf.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas vous suivre vous-même.'**
  String get errorCannotFollowSelf;

  /// No description provided for @errorStayAlreadyHere.
  ///
  /// In fr, this message translates to:
  /// **'Une halte existe déjà à cette étape.'**
  String get errorStayAlreadyHere;

  /// No description provided for @errorStayNightsOutOfRange.
  ///
  /// In fr, this message translates to:
  /// **'Une halte dure de {min} à {max} nuits.'**
  String errorStayNightsOutOfRange(int min, int max);

  /// No description provided for @errorDayOutOfStay.
  ///
  /// In fr, this message translates to:
  /// **'Cette journée n\'appartient pas à la halte.'**
  String get errorDayOutOfStay;

  /// No description provided for @errorInvalidSketch.
  ///
  /// In fr, this message translates to:
  /// **'Ce tracé est invalide.'**
  String get errorInvalidSketch;

  /// No description provided for @errorInvalidComposition.
  ///
  /// In fr, this message translates to:
  /// **'Cet assemblage est invalide.'**
  String get errorInvalidComposition;

  /// No description provided for @errorInsightsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Les informations du parcours sont indisponibles pour le moment.'**
  String get errorInsightsUnavailable;

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur a rencontré une erreur. Réessayez plus tard.'**
  String get errorServer;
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
