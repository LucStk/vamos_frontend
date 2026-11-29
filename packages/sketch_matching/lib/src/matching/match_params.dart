import 'dart:math' as math;

/// Réglages du recalage. Les valeurs par défaut sont un point de départ, à
/// ajuster en comparant avec Valhalla (`trace_route`) sur de vrais tracés.
class MatchParams {
  const MatchParams({
    this.sigmaPixels = 8,
    this.minSigma = 8,
    this.maxSigma = 250,
    this.maxCandidates = 6,
    this.classWeight = 0.5,
    this.routeFactor = 3,
    this.pruneMargin = 40,
  });

  /// Imprécision du dessin, en pixels d'écran (la largeur d'un doigt) :
  /// convertie en mètres au zoom du dessin, c'est σ.
  final double sigmaPixels;

  /// Bornes de σ (m) : on ne descend pas sous l'imprécision des tuiles, et on
  /// ne monte pas au point de tout confondre.
  final double minSigma;
  final double maxSigma;

  /// Candidats gardés par point du tracé.
  final int maxCandidates;

  /// Poids du coût de la voie (préférences de la mobilité) dans la
  /// transition, à côté de l'écart de longueur.
  final double classWeight;

  /// Une route plus longue que [routeFactor] × le trait dessiné (plus une
  /// marge) n'est pas cherchée.
  final double routeFactor;

  /// Candidats dont le score est en retard de plus de ceci (en log) sur le
  /// meilleur : abandonnés, pour ne pas lancer de recherche inutile.
  final double pruneMargin;

  /// σ (m), d'après les mètres par pixel au zoom du dessin.
  double sigmaFor(double metersPerPixel) =>
      (sigmaPixels * metersPerPixel).clamp(minSigma, maxSigma);

  /// Pas du rééchantillonnage du tracé (m) : de l'ordre de σ. Plus serré
  /// n'apporte rien (les points voisins disent la même chose) et coûte des
  /// recherches.
  double stepFor(double sigma) => sigma.clamp(20.0, 120.0);

  /// Rayon de recherche des candidats (m).
  double radiusFor(double sigma) => math.max(3 * sigma, 30);

  /// β (m) : tolérance sur l'écart entre longueur de la route et longueur du
  /// trait.
  double betaFor(double sigma) => math.max(sigma, 20);
}
