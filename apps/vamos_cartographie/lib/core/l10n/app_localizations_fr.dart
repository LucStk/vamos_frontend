// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'OTRA';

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
  String get signInRequiredAddToTrip =>
      'Connectez-vous ou créez un compte pour ajouter un lieu à un voyage.';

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

  @override
  String get poiEau => 'Eau potable';

  @override
  String get poiCamping => 'Campings';

  @override
  String get poiAbri => 'Refuges et abris';

  @override
  String get poiHebergement => 'Gîtes et hôtels';

  @override
  String get poiRavitaillement => 'Ravitaillement';

  @override
  String get poiRestauration => 'Restaurants et cafés';

  @override
  String get poiVelo => 'Réparation vélo';

  @override
  String get poiToilettes => 'Toilettes et douches';

  @override
  String get poiPointDeVue => 'Points de vue';

  @override
  String get poiGare => 'Gares';

  @override
  String get searchInvalid => 'Recherche invalide.';

  @override
  String get searchServiceUnavailable =>
      'Service de recherche indisponible, réessayez plus tard.';

  @override
  String get poiUnavailable =>
      'Points d\'intérêt indisponibles, réessayez plus tard.';

  @override
  String get searchNetwork => 'Recherche impossible, vérifiez votre connexion.';

  @override
  String get contentRemovePhotoTitle => 'Retirer la photo ?';

  @override
  String get contentRemoveNoteTitle => 'Retirer la note ?';

  @override
  String get contentRemovePhotoMessage => 'La photo sera supprimée du voyage.';

  @override
  String get contentRemoveNoteMessage => 'Le texte de cette note sera perdu.';

  @override
  String get contentTitleHint => 'Titre';

  @override
  String get contentNoteHint => 'Écrivez ici…';

  @override
  String get contentCaptionHint => 'Légende de la photo…';

  @override
  String get contentUnavailable => 'Contenu indisponible';

  @override
  String get contentEmpty => 'Aucun contenu';

  @override
  String get contentHelpTooltip => 'Comment composer le contenu';

  @override
  String get contentHelpGesturesList =>
      'Glissez la poignée d’un bloc pour le déplacer. Touchez un bloc pour l’écrire ou le retirer.';

  @override
  String get contentHelpIntro =>
      'Ajoutez des photos et des notes : leur ordre est celui que verront vos lecteurs. La première photo sert de couverture, la première note de description.';

  @override
  String get contentPreview => 'Aperçu';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonGotIt => 'Compris';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get contentBlankPage => 'Page blanche';

  @override
  String get contentPhoto => 'Photo';

  @override
  String get contentNote => 'Note';

  @override
  String get contentEditSaveFailed => 'La retouche n’a pas pu être enregistrée';

  @override
  String get contentRetouch => 'Retoucher';

  @override
  String get contentCaption => 'Légende';

  @override
  String unfollowConfirm(String name) {
    return 'Ne plus suivre $name ?';
  }

  @override
  String unfollowFailed(String name) {
    return 'Impossible de ne plus suivre $name.';
  }

  @override
  String followFailed(String name) {
    return 'Impossible de suivre $name.';
  }

  @override
  String get followFollowing => 'Suivi';

  @override
  String get followFollow => 'Suivre';

  @override
  String get createProfileTitle => 'Bienvenue !';

  @override
  String get createProfileSubtitle => 'Créons votre profil';

  @override
  String get createProfileExplanation =>
      'Choisissez le nom sous lequel vous serez identifié dans l’application.';

  @override
  String get createProfileInProgress => 'Création en cours...';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get createTripTitle => 'Créer un voyage';

  @override
  String get createTripSubtitle => 'Prépare ta prochaine aventure.';

  @override
  String get createTripNew => 'Nouveau voyage';

  @override
  String get tripDeleteUntitledTitle => 'Supprimer ce voyage ?';

  @override
  String tripDeleteTitle(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get tripDeleteMessage =>
      'Le tracé, la description et les photos seront perdus.';

  @override
  String get tripNoDescription => 'Aucune description';

  @override
  String get tripOptions => 'Options du voyage';

  @override
  String get tripChangeStatus => 'Changer le statut';

  @override
  String get tripLibraryEmpty => 'Aucun voyage pour l\'instant.';

  @override
  String get tripLibraryTitle => 'Voyages';

  @override
  String tripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voyages',
      one: '$count voyage',
    );
    return '$_temp0';
  }

  @override
  String get tripLibraryLoadFailed => 'Impossible de charger les voyages.';

  @override
  String get editProfileTitle => 'Modifier mon profil';

  @override
  String get bioLabel => 'Biographie';

  @override
  String get bioHint => 'Présentez-vous...';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get bioEmpty => 'Aucune biographie renseignée.';

  @override
  String get editProfileTooltip => 'Modifier le profil';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get profile => 'Profil';

  @override
  String get followingEmpty => 'Aucun abonnement pour l\'instant.';

  @override
  String get followersEmpty => 'Aucun abonné pour l\'instant.';

  @override
  String get listLoadFailed => 'Impossible de charger la liste.';

  @override
  String get favorites => 'Favoris';

  @override
  String get following => 'Abonnements';

  @override
  String get followers => 'Abonnés';

  @override
  String get profileNotFound => 'Ce profil est introuvable.';

  @override
  String get userSearchTitle => 'Rechercher un utilisateur';

  @override
  String get userSearchHint => 'Nom d\'utilisateur…';

  @override
  String get commonClear => 'Effacer';

  @override
  String get userSearchIdle =>
      'Tapez le début d\'un nom pour trouver un utilisateur.';

  @override
  String userSearchNoResult(String query) {
    return 'Aucun utilisateur ne commence par « $query ».';
  }

  @override
  String get commonShowMore => 'Afficher plus';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get signOutFailed => 'Impossible de se déconnecter.';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountMessage =>
      'Votre profil, vos voyages, vos notes et vos photos seront effacés tout de suite et pour de bon.';

  @override
  String get deleteAccountConfirm => 'Supprimer';

  @override
  String get deleteAccountDone => 'Votre compte a été supprimé.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get backendReconnecting => 'Reconnexion…';

  @override
  String get backendOffline => 'Hors connexion';

  @override
  String get backendStillOffline => 'Toujours hors connexion';

  @override
  String get backendReconnected => 'Reconnecté';

  @override
  String get backendReconnectingSemantics => 'Reconnexion au serveur en cours';

  @override
  String get backendOfflineSemantics =>
      'Serveur injoignable. Appuyer pour réessayer.';

  @override
  String get updateAvailable => 'Nouvelle version disponible';

  @override
  String updateAvailableVersion(String version) {
    return 'Nouvelle version disponible ($version)';
  }

  @override
  String get updateDownload => 'Télécharger';

  @override
  String get navHome => 'Home';

  @override
  String get homeNeedsAccount =>
      'Connectez-vous pour retrouver vos voyages ici.';

  @override
  String get tripsShowCards => 'Afficher en cartes';

  @override
  String get tripsShowCompactList => 'Afficher en liste compacte';

  @override
  String get filterTrips => 'Filtrer les voyages';

  @override
  String get filterMainMobility => 'Mobilité principale';

  @override
  String get filterDuration => 'Durée';

  @override
  String get filterDistance => 'Distance';

  @override
  String get filterAny => 'Toutes';

  @override
  String filterAtLeast(String value) {
    return '$value et plus';
  }

  @override
  String filterAtMost(String value) {
    return 'Jusqu\'à $value';
  }

  @override
  String filterBetween(String min, String max) {
    return '$min à $max';
  }

  @override
  String get filterReset => 'Réinitialiser';

  @override
  String get filterApply => 'Appliquer';

  @override
  String get atlasNoTripForFilters =>
      'Aucun voyage ne correspond à ces filtres ici.\nÉlargissez-les, ou changez de territoire.';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navDiscover => 'Découverte';

  @override
  String get feedForYou => 'Pour moi';

  @override
  String get feedTrending => 'Tendances';

  @override
  String get feedLatest => 'Nouveautés';

  @override
  String get feedLoadFailed =>
      'Impossible de charger les voyages.\nTirez pour réessayer.';

  @override
  String get feedFollowingNeedsAccount =>
      'Connectez-vous pour voir les nouveaux voyages des comptes que vous suivez.';

  @override
  String get feedFollowingEmpty =>
      'Aucun voyage des comptes que vous suivez pour l\'instant.';

  @override
  String get territoryWorld => 'Monde';

  @override
  String get territoryContinent => 'Continent';

  @override
  String get territoryCountry => 'Pays';

  @override
  String get territoryRegion => 'Région';

  @override
  String get territorySubregion => 'Département';

  @override
  String get territoryLocality => 'Commune';

  @override
  String territoriesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count territoires choisis',
      one: '$count territoire choisi',
    );
    return '$_temp0';
  }

  @override
  String get atlasNoTripAtScale =>
      'Aucun voyage à cette échelle.\nEssayez une échelle plus large, ou plus fine.';

  @override
  String get territorySearchHint => 'Un continent, un pays, une région…';

  @override
  String get searchInProgress => 'Recherche…';

  @override
  String get territorySearchEmpty => 'Aucun territoire';

  @override
  String get atlasUnavailable => 'Atlas indisponible';

  @override
  String get atlasEmpty => 'Aucun territoire importé';

  @override
  String atlasGoUpTo(String name) {
    return 'Remonter à $name';
  }

  @override
  String get baseMapTitle => 'Fond de carte';

  @override
  String get baseMapHighlight => 'Mettre en avant';

  @override
  String get baseMapPastel => 'Pastel';

  @override
  String get baseMapNight => 'Nuit';

  @override
  String get baseMapSatellite => 'Satellite';

  @override
  String get networkWalk => 'GR et sentiers';

  @override
  String get networkBike => 'Pistes cyclables';

  @override
  String get networkTrain => 'Voies ferrées';

  @override
  String get networkFerry => 'Lignes de ferry';

  @override
  String get networkBus => 'Lignes de bus';

  @override
  String get pathUnnamed => 'Aucun nom connu pour ce tracé';

  @override
  String get pathUnavailable =>
      'Nom du tracé indisponible, réessayez plus tard.';

  @override
  String get pathCycleway => 'Piste cyclable, hors des grandes véloroutes';

  @override
  String get pathTrail => 'Chemin, hors des sentiers balisés';

  @override
  String get familyAll => 'Tous';

  @override
  String get familyGrPays => 'GR de pays';

  @override
  String get familyCompostelle => 'Saint-Jacques-de-Compostelle';

  @override
  String get familyEuropeanPaths => 'Sentiers européens (E)';

  @override
  String get poiZoomIn => 'Zoomez pour voir les points d\'intérêt';

  @override
  String get poiZoomInForOthers =>
      'Zoomez pour voir les autres points d\'intérêt';

  @override
  String get poiLayerUnavailable => 'Points d\'intérêt indisponibles';

  @override
  String get routeTraceUnavailable => 'Tracé indisponible';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get poiZoomToSeeAll => 'Zoomez pour les voir tous';

  @override
  String get poiShowOnMap => 'Afficher sur la carte';

  @override
  String get osmAttribution => 'Données © les contributeurs d\'OpenStreetMap';

  @override
  String get bikesYes => 'Vélos acceptés';

  @override
  String get bikesSome =>
      'Vélos sous conditions : à vérifier auprès de la compagnie';

  @override
  String get bikesNo => 'Vélos refusés';

  @override
  String get bikesUnknown => 'Vélos : on ne sait pas';

  @override
  String get coachAttribution =>
      'Autocars : FlixBus et BlaBlaCar Bus (ODbL), Entur (NLOD), National Transport Authority (CC BY 4.0)';

  @override
  String get locateMe => 'Me localiser';

  @override
  String get zoomIn => 'Zoom avant';

  @override
  String get zoomOut => 'Zoom arrière';

  @override
  String get recent => 'Récent';

  @override
  String get unavailable => 'Indisponible';

  @override
  String get navMap => 'Carte';

  @override
  String get navPeople => 'Personnes';

  @override
  String get commonBack => 'Retour';

  @override
  String loadError(String error) {
    return 'Erreur de chargement : $error';
  }

  @override
  String get placeSearchHint => 'Lieu, camping, personne…';

  @override
  String get searchRecent => 'Recherches récentes';

  @override
  String get searchHere => 'Dans cette zone';

  @override
  String get searchTripsHere => 'Voyages des utilisateurs';

  @override
  String get tripsLayer => 'Voyages';

  @override
  String get tripsLayerEmpty => 'Aucun voyage dans cette zone';

  @override
  String get tripsLayerUnavailable => 'Voyages indisponibles';

  @override
  String get search => 'Rechercher';

  @override
  String get authorProfile => 'Profil de l’auteur';

  @override
  String profileOf(String name) {
    return 'Profil de $name';
  }

  @override
  String get cursorDrawFromHere => 'Dessiner depuis ici';

  @override
  String get cursorTraceFromHere => 'Tracer depuis ici';

  @override
  String get cursorComputeToHere => 'Calculer jusqu’ici';

  @override
  String get cursorStraightToHere => 'Ligne droite jusqu’ici';

  @override
  String get cursorRouteStart => 'Départ de la route';

  @override
  String get cursorRouteEnd => 'Arrivée de la route';

  @override
  String get cursorOnRoute => 'Sur la route';

  @override
  String get cursorCreateWaypoint => 'Créer une étape ici';

  @override
  String get cursorCreatePin => 'Créer un pin ici';

  @override
  String get cursorMoveOrigin => 'Déplacer le départ ici';

  @override
  String get cursorFindRoute => 'Trouver une route';

  @override
  String get tripLoadFailed => 'Impossible de charger le voyage';

  @override
  String get tripDeletedByAuthor => 'Ce voyage a été supprimé par son auteur';

  @override
  String tripDeletedByAuthorTitled(String title) {
    return '« $title » a été supprimé par son auteur';
  }

  @override
  String get notebookTitle => 'Carnet du voyage';

  @override
  String get originOnlyHint =>
      'Ce voyage n’a que son départ. Tracez depuis lui, ou cherchez un lieu pour y aller.';

  @override
  String get originMove => 'Déplacer le départ';

  @override
  String get originTraceFrom => 'Tracer depuis';

  @override
  String get backToDay => 'Jour';

  @override
  String get backToTrip => 'Voyage';

  @override
  String get tripNoContentYet => 'Ce voyage n’a pas encore de contenu';

  @override
  String get tripEdit => 'Modifier le voyage';

  @override
  String get mobility => 'Mobilité';

  @override
  String get backToTripTooltip => 'Retour au voyage';

  @override
  String get toolPencil => 'Crayon';

  @override
  String get toolLines => 'Lignes';

  @override
  String get toolEraser => 'Gomme';

  @override
  String get magnetOn => 'Aimant allumé : les traits se posent sur les voies';

  @override
  String get magnetOff => 'Aimant éteint : tracé libre';

  @override
  String get magnetNoNetwork =>
      'Aimant : aucune voie à suivre pour cette mobilité';

  @override
  String get magnetNoWay => 'Aucune voie à suivre ici, trait non recalé';

  @override
  String get magnetOffline => 'Réseau indisponible, trait non recalé';

  @override
  String get magnetSlow => 'Recalage trop long, trait non recalé';

  @override
  String get magnetFailed => 'Le recalage a échoué, trait non recalé';

  @override
  String pencilLayer(String layer, String mobility) {
    return '$layer · $mobility';
  }

  @override
  String pencilContinues(String layer) {
    return 'Prolonge $layer';
  }

  @override
  String pencilRedraws(String layer) {
    return 'Redessine $layer';
  }

  @override
  String pencilNewLayer(String mobility) {
    return 'Nouveau calque · $mobility';
  }

  @override
  String pencilNewLayerAfter(String mobility, String layer) {
    return 'Nouveau calque · $mobility, à la suite de $layer';
  }

  @override
  String pencilNewLayerFrom(String mobility, String layer) {
    return 'Nouveau calque · $mobility, depuis $layer';
  }

  @override
  String get pencilIdle => 'Tracez depuis un tracé ou la route';

  @override
  String get undo => 'Annuler';

  @override
  String get redo => 'Rétablir';

  @override
  String get pinPlace => 'Placer un pin';

  @override
  String get routeExtendToHere => 'Avancer la route jusqu\'ici';

  @override
  String get pointDelete => 'Supprimer le point';

  @override
  String get annotationUndocumentedPath => 'Chemin non documenté';

  @override
  String get annotationImpassable => 'Impraticable';

  @override
  String get annotationHazard => 'Danger';

  @override
  String get annotationScenic => 'Point de vue';

  @override
  String annotationHint(String type) {
    return 'Annotation : $type';
  }

  @override
  String get annotationPlaceHint =>
      'Touchez la carte pour placer l\'annotation.';

  @override
  String get waypointAdjustHint =>
      'Glissez l’étape ou son ancre pour l’ajuster.';

  @override
  String get waypointDetachToPin => 'Détacher en pin';

  @override
  String get waypointDelete => 'Supprimer l’étape';

  @override
  String get waypointDeleteTitle => 'Supprimer cette étape ?';

  @override
  String get waypointDeleteMessage =>
      'Elle disparaît du voyage, ainsi que sa halte éventuelle.';

  @override
  String gpsRecordFailed(String reason) {
    return 'La trace n\'a pas pu être enregistrée : $reason';
  }

  @override
  String gpsConfrontFailed(String reason) {
    return 'Confrontation impossible : $reason';
  }

  @override
  String get gpsTrackTitle => 'Trace GPS';

  @override
  String get gpsTrackKept => 'La trace est gardée en calque géolocalisé.';

  @override
  String get gpsNoItinerary =>
      'Le voyage ne suit pas d\'itinéraire : rien à confronter. Suivez un calque composé pour que la trace le valide.';

  @override
  String get gpsNotFollowing =>
      'La trace ne suit l\'itinéraire nulle part en avant de la route.';

  @override
  String get gpsFollowing =>
      'La trace suit l\'itinéraire en avant de la route : elle peut avancer jusqu\'au dernier point suivi.';

  @override
  String get gpsNoDetour => 'Aucun écart avec l\'itinéraire.';

  @override
  String get gpsAdvanceRoute => 'Avancer la route';

  @override
  String gpsDetour(int number) {
    return 'Écart $number';
  }

  @override
  String get gpsDetourOpen =>
      'La trace quitte l\'itinéraire et ne le rejoint pas.';

  @override
  String gpsDetourRejoins(String distance) {
    return 'Quitte l\'itinéraire puis le rejoint $distance plus loin, à vol d\'oiseau.';
  }

  @override
  String get gpsAdopt => 'Adopter';

  @override
  String get gpsRecording => 'Enregistrement GPS en cours…';

  @override
  String gpsPointsRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points enregistrés',
      one: '$count point enregistré',
    );
    return '$_temp0';
  }

  @override
  String get gpsCancelTitle => 'Annuler l\'enregistrement ?';

  @override
  String get gpsCancelMessage => 'La trace GPS sera perdue.';

  @override
  String get gpsCancelConfirm => 'Annuler l\'enregistrement';

  @override
  String get gpsAsLayer => 'En calque';

  @override
  String get routeComputing => 'Calcul de l’itinéraire…';

  @override
  String get routeAdvanceFailed => 'La route n\'a pas pu avancer';

  @override
  String get routeRetreatFailed => 'La route n\'a pas pu reculer';

  @override
  String get routeFollowFailed => 'La route n\'a pas pu suivre';

  @override
  String actionFailed(String action, String reason) {
    return '$action : $reason';
  }

  @override
  String layerCreateFailed(String error) {
    return 'Le calque n\'a pas pu être créé : $error';
  }

  @override
  String get pinToWaypointFailed => 'Le pin n\'a pas pu rejoindre la route';

  @override
  String get waypointToPinFailed => 'L\'étape n\'a pas pu quitter la route';

  @override
  String get layerNotTouchingAssembly =>
      'Ce calque ne touche pas l\'assemblage, ni bout à bout ni à un raccord.';

  @override
  String get layerMergeTooFew =>
      'Sélectionnez au moins deux calques à fusionner.';

  @override
  String get layerMergeImpossible =>
      'Ces calques ne fusionnent pas : ils doivent avoir la même mobilité et se toucher bout à bout, ou l\'un être posé sur l\'autre par ses deux bouts.';

  @override
  String get layerComposeTooFew => 'Sélectionnez au moins deux calques.';

  @override
  String get layerComposeNotChained =>
      'Ces calques ne se touchent pas, ni bout à bout ni à un raccord au milieu de l\'un d\'eux.';

  @override
  String get layerFolderInFolder => 'Un dossier ne se range pas dans un autre.';

  @override
  String get layerNewFolder => 'Nouveau dossier';

  @override
  String get layerLeaveFolder => 'Sortir du dossier';

  @override
  String get layerNameFolder => 'Nommer le dossier';

  @override
  String get layerName => 'Nommer';

  @override
  String layerFolderNumbered(int number) {
    return 'Dossier $number';
  }

  @override
  String layerNumbered(int number) {
    return 'Calque $number';
  }

  @override
  String layerAssemblyNumbered(int number) {
    return 'Assemblage $number';
  }

  @override
  String get layerFolderEmpty => 'Dossier vide';

  @override
  String layerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calques',
      one: '$count calque',
    );
    return '$_temp0';
  }

  @override
  String get layerFollowedItinerary =>
      'Itinéraire suivi : la route avance sur lui';

  @override
  String layerAssemblyOf(int count) {
    return 'Assemblage de $count calques, sans les modifier';
  }

  @override
  String get layerFreeLine => 'Ligne libre';

  @override
  String layerOfficialRoute(String name) {
    return 'D\'après l\'itinéraire officiel $name';
  }

  @override
  String get layersEmpty => 'Aucun calque : tracez au crayon pour en créer un.';

  @override
  String get layersTitle => 'Calques';

  @override
  String get layerDeleteSelection =>
      'Supprimer (dossiers et assemblages avec leurs calques)';

  @override
  String get layerMerge => 'Fusionner en un seul calque';

  @override
  String get layerFile => 'Ranger dans un dossier';

  @override
  String get layerAssemble => 'Assembler, sans les modifier';

  @override
  String get layerToggleVisibility => 'Masquer ou montrer';

  @override
  String get selectionClose => 'Fermer la sélection';

  @override
  String get itineraryUnfollow => 'Ne plus suivre cet itinéraire';

  @override
  String get itineraryFollow => 'Suivre cet itinéraire';

  @override
  String get layerDisassemble => 'Désassembler (les calques restent)';

  @override
  String get layerConfront => 'Confronter à l\'itinéraire suivi';

  @override
  String get commonHide => 'Masquer';

  @override
  String get commonShow => 'Afficher';

  @override
  String get pinUntitled => 'Pin sans titre';

  @override
  String get pinAttachToRoute => 'Accrocher à la route';

  @override
  String get pinDelete => 'Supprimer le pin';

  @override
  String get pinOnLayer =>
      'Posé sur un calque : il deviendra une étape quand la route y passera.';

  @override
  String get pinDeleteTitle => 'Supprimer ce pin ?';

  @override
  String get pinDeleteMessage => 'Il disparaîtra du voyage.';

  @override
  String get pinEditTitle => 'Modifier le pin';

  @override
  String get dayUnnumbered => 'Journée';

  @override
  String dayNumbered(int number) {
    return 'Jour $number';
  }

  @override
  String get dayPrevious => 'Jour précédent';

  @override
  String get dayNext => 'Jour suivant';

  @override
  String get legPrevious => 'Morceau précédent';

  @override
  String get legNext => 'Morceau suivant';

  @override
  String get leg => 'Morceau';

  @override
  String get legGone => 'Ce morceau n’existe plus : la route a changé.';

  @override
  String get contentAvailableAfterStay =>
      'Contenu disponible dès que la halte est enregistrée.';

  @override
  String get ascent => 'Dénivelé positif';

  @override
  String get descent => 'Dénivelé négatif';

  @override
  String get waypointPrevious => 'Étape précédente';

  @override
  String get waypointNext => 'Étape suivante';

  @override
  String get newPosition => 'Nouvelle position';

  @override
  String get stageEnd => 'Fin d\'étape';

  @override
  String get originPlaceHint =>
      'Touchez la carte ou cherchez un lieu pour poser le départ.';

  @override
  String get originAdjustHint => 'Déplacez le point pour ajuster le départ.';

  @override
  String get originStartHere => 'Commencer ici';

  @override
  String get originDragHint => 'Glissez sur la carte pour déplacer le départ.';

  @override
  String get commonDone => 'Terminer';

  @override
  String get tripTitleLabel => 'Titre du voyage';

  @override
  String get commonSkip => 'Passer';

  @override
  String get commonCreate => 'Créer';

  @override
  String get startTripHere => 'Commencer un voyage ici';

  @override
  String get addToTrip => 'Ajouter à un voyage';

  @override
  String addedToTrip(String title) {
    return 'Ajouté à « $title »';
  }

  @override
  String get yourLocation => 'Votre position';

  @override
  String get roadMotorway => 'Autoroute';

  @override
  String get roadTrunk => 'Voie rapide';

  @override
  String get roadPrimary => 'Route nationale';

  @override
  String get roadSecondary => 'Route départementale';

  @override
  String get roadTertiary => 'Route secondaire';

  @override
  String get roadLocal => 'Rue ou voie communale';

  @override
  String get roadService => 'Voie de service';

  @override
  String get roadTrack => 'Chemin';

  @override
  String get roadMountainBike => 'Tout terrain (VTT)';

  @override
  String get roadCycleway => 'Piste cyclable';

  @override
  String get roadPath => 'Sentier ou voie piétonne';

  @override
  String get roadSteps => 'Escaliers';

  @override
  String get roadFerry => 'Bac';

  @override
  String get roadOther => 'Autre';

  @override
  String get surfacePavedSmooth => 'Revêtement lisse';

  @override
  String get surfacePaved => 'Revêtu';

  @override
  String get surfacePavedRough => 'Revêtu irrégulier';

  @override
  String get surfaceCompacted => 'Terre compactée';

  @override
  String get surfaceDirt => 'Terre';

  @override
  String get surfaceGravel => 'Gravier';

  @override
  String get surfacePath => 'Sentier';

  @override
  String get surfaceImpassable => 'Impraticable';

  @override
  String get surfaceUnknown => 'Inconnu';

  @override
  String get cycleSeparated => 'Piste cyclable';

  @override
  String get cycleLane => 'Bande cyclable';

  @override
  String get cycleShared => 'Voie partagée';

  @override
  String get cycleNone => 'Sans aménagement';

  @override
  String get insightsRecomputeFailed =>
      'Le recalcul a échoué, réessaie dans un instant.';

  @override
  String get insightsLoadFailed =>
      'Impossible de charger les informations du parcours.';

  @override
  String get insightsTitle => 'Parcours';

  @override
  String get insightsNotComputed =>
      'Le dénivelé et la nature des voies ne sont pas encore calculés.';

  @override
  String get insightsCompute => 'Calculer';

  @override
  String get insightsStale =>
      'La route a changé depuis le dernier calcul : ces valeurs peuvent ne plus correspondre.';

  @override
  String get insightsRecompute => 'Recalculer';

  @override
  String get insightsNoElevation =>
      'Pas de données d’altitude pour ce parcours.';

  @override
  String get insightsElevationFailed => 'Le dénivelé n\'a pas pu être calculé.';

  @override
  String get insightsNoWays =>
      'Aucune voie à analyser : le tracé est à main levée ou hors réseau.';

  @override
  String get insightsWaysFailed =>
      'La nature des voies n\'a pas pu être calculée.';

  @override
  String get insightsRoadKind => 'Type de voie';

  @override
  String get insightsCycle => 'Aménagement cyclable';

  @override
  String get insightsSurface => 'Revêtement';

  @override
  String insightsCoverage(int percent) {
    return 'Nature connue sur $percent % du parcours : le reste est tracé à main levée ou hors du réseau.';
  }

  @override
  String get insightsOthers => 'Autres';

  @override
  String shareOfLength(int percent, String distance) {
    return '$percent % · $distance';
  }

  @override
  String get errorBadInput => 'Une des valeurs saisies n\'est pas acceptée.';

  @override
  String get errorOutdatedApp =>
      'Cette version de l\'application n\'est plus comprise par le serveur. Mettez-la à jour.';

  @override
  String get errorCannotFollowSelf =>
      'Vous ne pouvez pas vous suivre vous-même.';

  @override
  String get errorStayAlreadyHere => 'Une halte existe déjà à cette étape.';

  @override
  String errorStayNightsOutOfRange(int min, int max) {
    return 'Une halte dure de $min à $max nuits.';
  }

  @override
  String get errorDayOutOfStay => 'Cette journée n\'appartient pas à la halte.';

  @override
  String get errorInvalidSketch => 'Ce tracé est invalide.';

  @override
  String get errorInvalidComposition => 'Cet assemblage est invalide.';

  @override
  String get errorInsightsUnavailable =>
      'Les informations du parcours sont indisponibles pour le moment.';

  @override
  String get errorServer =>
      'Le serveur a rencontré une erreur. Réessayez plus tard.';
}
