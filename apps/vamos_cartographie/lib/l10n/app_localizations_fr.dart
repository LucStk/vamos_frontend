// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Vamos Cartographie';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginSubtitle => 'Connectez-vous à votre compte';

  @override
  String get loginSubmit => 'Se connecter';

  @override
  String get loginCreateAccount => 'Créer un compte';

  @override
  String get loginGenericError =>
      'Impossible de se connecter. Veuillez réessayer.';

  @override
  String tripDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get errorInvalidCredentials =>
      'Adresse e-mail ou mot de passe incorrect.';

  @override
  String get errorEmailNotConfirmed =>
      'Veuillez confirmer votre adresse e-mail avant de vous connecter.';

  @override
  String get errorEmailAlreadyRegistered =>
      'Un compte existe déjà avec cette adresse e-mail.';

  @override
  String get errorWeakPassword => 'Ce mot de passe est trop faible.';

  @override
  String get errorAuthRateLimited =>
      'Trop de tentatives. Réessayez dans quelques instants.';

  @override
  String get errorAuthResponse =>
      'Impossible de traiter la réponse d’authentification.';

  @override
  String get errorAuthUnknown => 'Une erreur d’authentification est survenue.';

  @override
  String get errorStaleRoute =>
      'La route a changé entre-temps, veuillez réessayer';

  @override
  String get errorInvalidRouteAnchor =>
      'Ce point n\'est pas sur la section choisie';

  @override
  String get errorInvalidRouteEdit =>
      'Cette modification de la route est impossible';

  @override
  String get errorTripNotFound => 'Ce voyage est introuvable';

  @override
  String get errorRouteEdit => 'Erreur dans la modification de la route';

  @override
  String get errorUsernameTaken =>
      'Ce nom est déjà utilisé par un autre utilisateur';

  @override
  String get errorUsernameInvalid => 'Ce nom est invalide';

  @override
  String get errorProfileCreation => 'Impossible de créer le compte';

  @override
  String get errorProfileUpdate => 'Impossible de modifier le compte';

  @override
  String get errorAuthRequired => 'Authentification requise';

  @override
  String get errorUnreadableResponse =>
      'Une réponse du serveur n\'a pas pu être lue. Si le problème persiste, mettez l\'application à jour.';

  @override
  String get errorNetwork => 'Erreur réseau';

  @override
  String get errorInvalidServerResponse => 'Réponse invalide du serveur';

  @override
  String get errorNotFound => 'Ressource introuvable';

  @override
  String get errorTripDeleted => 'Ce voyage a été supprimé';

  @override
  String get errorRouterUnavailable =>
      'Le service d\'itinéraire est indisponible : votre tracé à main levée a été conservé';

  @override
  String get errorNoRouteFound =>
      'Aucun itinéraire trouvé pour ce tracé avec cette mobilité : votre tracé à main levée a été conservé';

  @override
  String get errorEmptyRoute =>
      'Le calcul n\'a renvoyé aucun itinéraire : votre tracé à main levée a été conservé';

  @override
  String get errorRoutingUnknown =>
      'L\'itinéraire n\'a pas pu être calculé : votre tracé à main levée a été conservé';

  @override
  String get errorUnexpected => 'Une erreur inattendue est survenue.';

  @override
  String get languageLabel => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get waypointDescriptionHint => 'Décrivez ce point de passage...';

  @override
  String charactersCount(int count, int max) {
    return '$count / $max caractères';
  }

  @override
  String errorOccurred(String error) {
    return 'Une erreur est survenue : $error';
  }

  @override
  String get datePick => 'Choisir une date';

  @override
  String get dateClear => 'Effacer la date';

  @override
  String get confirmDefaultMessage =>
      'Êtes vous sûr de vouloir effectuer cette action';

  @override
  String get confirmTitle => 'Attention';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonExplore => 'Explorer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get fieldRequired => 'Ce champ ne peut pas être vide';

  @override
  String charactersMax(int max) {
    return '$max caractères maximum';
  }

  @override
  String get saveFailedRetry => 'Échec de l’enregistrement, réessaie';

  @override
  String get displayNameLabel => 'Nom d’affichage';

  @override
  String get displayNameHint => 'Votre nom';

  @override
  String get displayNameRequired => 'Veuillez saisir un nom';

  @override
  String displayNameTooShort(int min) {
    return 'Le nom doit contenir au moins $min caractères';
  }

  @override
  String displayNameTooLong(int max) {
    return 'Le nom ne peut pas dépasser $max caractères';
  }

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get emailRequired => 'Veuillez saisir votre adresse e-mail';

  @override
  String get emailInvalid => 'Adresse e-mail invalide';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get passwordShow => 'Afficher le mot de passe';

  @override
  String get passwordHide => 'Masquer le mot de passe';

  @override
  String get passwordRequired => 'Veuillez saisir votre mot de passe';

  @override
  String get stayRemoveTitle => 'Retirer la fin d\'étape ?';

  @override
  String get stayRemoveMessage =>
      'Les journées de cette halte disparaissent, et avec elles les photos et les notes qu’elles contiennent. Les contenus des morceaux, eux, rejoignent la journée suivante.';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle => 'Créez votre compte pour commencer';

  @override
  String get passwordRequiredNew => 'Veuillez saisir un mot de passe';

  @override
  String passwordTooShort(int min) {
    return 'Le mot de passe doit contenir au moins $min caractères';
  }

  @override
  String get passwordConfirmLabel => 'Confirmer le mot de passe';

  @override
  String get passwordConfirmRequired => 'Veuillez confirmer votre mot de passe';

  @override
  String get passwordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get registerSubmit => 'Créer mon compte';

  @override
  String get registerHaveAccount => 'J’ai déjà un compte';

  @override
  String get errorPasswordTooShort => 'Le mot de passe est trop court.';

  @override
  String get errorRegister =>
      'Une erreur est survenue lors de la création du compte.';

  @override
  String get registerSuccessTitle => 'Vérifiez votre e-mail';

  @override
  String get registerSuccessSubtitle => 'Votre compte a bien été créé.';

  @override
  String get registerSuccessSentTo =>
      'Nous avons envoyé un e-mail de confirmation à :';

  @override
  String get registerSuccessInstructions =>
      'Cliquez sur le lien présent dans cet e-mail pour confirmer votre adresse et terminer la création de votre compte.';

  @override
  String get registerBackToLogin => 'Retour à la connexion';

  @override
  String get registerResendEmail => 'Renvoyer l’e-mail';

  @override
  String get signInRequiredTitle => 'Un compte est nécessaire';

  @override
  String get signInRequiredFavorite =>
      'Connectez-vous ou créez un compte pour mettre un voyage en favori.';

  @override
  String get signInRequiredStartTrip =>
      'Connectez-vous ou créez un compte pour commencer un voyage.';

  @override
  String get commonLater => 'Plus tard';

  @override
  String get profilePictureEdit => 'Modifier la photo';

  @override
  String get thumbnailError => 'Erreur';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get mobilityBike => 'Vélo';

  @override
  String get mobilityCar => 'Voiture';

  @override
  String get mobilityBoat => 'Bateau';

  @override
  String get mobilityWalk => 'Marche';

  @override
  String get mobilityTrain => 'Train';

  @override
  String get mobilityBus => 'Bus';

  @override
  String get mobilityUnknown => 'Non déclarée';

  @override
  String get waypointKindResupply => 'Ravitaillement';

  @override
  String get waypointKindEat => 'Repas';

  @override
  String get waypointKindRepair => 'Réparation';

  @override
  String get waypointKindSightsee => 'Visite';

  @override
  String get waypointKindNone => 'Aucune';

  @override
  String get waypointKindStay => 'Halte';

  @override
  String get tripStatusPlanned => 'Prévu';

  @override
  String get tripStatusOngoing => 'En cours';

  @override
  String get tripStatusFinished => 'Terminé';

  @override
  String get tripStatusLabel => 'Statut';

  @override
  String get tripStatusNone => 'Aucun';

  @override
  String get tripStatusTitle => 'Statut du voyage';

  @override
  String get favoriteRemoveFailed =>
      'Impossible de retirer ce voyage des favoris.';

  @override
  String get favoriteAddFailed =>
      'Impossible d\'ajouter ce voyage aux favoris.';

  @override
  String get favoriteAdd => 'Ajouter aux favoris';

  @override
  String get favoriteRemove => 'Retirer des favoris';

  @override
  String get tripUntitled => 'Voyage sans titre';

  @override
  String tripDaysAndDistance(int days, String distance) {
    return '$days j · $distance';
  }

  @override
  String get searchUnavailable => 'Recherche indisponible.';

  @override
  String get searchNoResult => 'Aucun résultat';

  @override
  String searchCategoryAroundYou(String category) {
    return '$category autour de vous';
  }
}
