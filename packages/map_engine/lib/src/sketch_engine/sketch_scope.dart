import 'package:domain_core/domain_core.dart';
import 'package:trip_application/trip_application.dart';

/// L'engine du tracé, vu du moteur : ce qu'il tient, et ce que les gestes
/// veulent dire dessus.
///
/// L'application le monte sur un provider. Chaque méthode est synchrone et ne
/// rend rien : un geste dit ce qu'il veut dire, l'engine en tire les
/// conséquences — y compris l'écriture sur l'appareil, qui ne regarde pas le
/// moteur.
abstract interface class SketchScope {
  /// Ce que l'engine tient en ce moment. Pour les modes qui doivent choisir —
  /// `withSketch` —, pas pour la scène, qui lit le provider.
  SketchEngine get engine;

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant.
  void start(SketchAnchor anchor, {bool opensAtAnchor = false});

  /// Le tracé devient [draft] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire. Le crayon reprend sa dernière mobilité.
  void adopt(SketchDraft draft);

  /// Oublie le tracé, sur l'appareil comme en mémoire.
  void clear();

  /// Retient où le pointeur a saisi le crayon.
  void grab(WorldOffset pointer);

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  void extend(WorldOffset pointer, {SketchAnchor? endingAt});

  /// Le doigt se lève : le geste devient une action annulable, et ce qui est
  /// tracé mérite le disque.
  void release();

  void erase(int count);
  void undo();
  void redo();

  /// Remplace le dessin par le tracé recalé sur les voies.
  void snap(List<SketchSection> sections);

  /// Dit où le tracé est désormais gardé. Vient de l'écriture elle-même.
  void targetedAt(SketchTarget at);

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  void fail(Failure failure);

  /// Choisit la mobilité des gestes à venir.
  void chooseMobility(MobilityType type);

  /// Sème [type] comme mobilité du crayon, à défaut de choix déjà fait. Null
  /// ne sème rien.
  void seedMobility(MobilityType? type);
}
