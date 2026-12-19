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
}
