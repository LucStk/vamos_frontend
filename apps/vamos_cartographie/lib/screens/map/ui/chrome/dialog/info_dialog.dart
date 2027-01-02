import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/ui_kit/inputs/pinned_actions.dart';
import 'package:vamos_cartographie/ui_kit/views/notebook_paper.dart';
import 'package:vamos_cartographie/ui_kit/views/size_reporter.dart';

/// Part de la hauteur disponible prise, au plus, par une fiche à son ouverture
/// (jour, morceau, waypoint) : la carte reste visible au-dessus. Un contenu
/// plus court en prend moins.
const kPartialDialogHeightFactor = 0.4;

/// Marge autour d'un [InfoDialog], en haut comme en bas : il n'y a pas de
/// dock sous une fiche ouverte, ses boutons sont dans son en-tête.
const kInfoDialogMargin = 12.0;

/// Hauteur supposée de l'en-tête d'une fiche, avant de l'avoir mesuré : la
/// taille de la fiche repliée au maximum.
const kInfoDialogMinimalHeight = 84.0;

/// Clé commune des fiches de la lecture d'un voyage (voyage, jour, morceau,
/// waypoint) : passer de l'une à l'autre garde le même [InfoDialog] (même
/// cadre, même hauteur, pas de réapparition), seul son contenu change. Une
/// seule de ces fiches existe à la fois.
final kSelectionDialogKey = GlobalKey(debugLabel: 'selection_dialog');

/// Hauteurs où une fiche se pose.
enum _Snap { minimal, open, full }

/// Le cran choisi pour la dernière fiche posée (null : aucun), et celui à reprendre à la prochaine
/// ouverture (voir [keepInfoDialogHeightForReturn]).
_Snap? _lastSnap;
_Snap? _resumeSnap;

/// La fiche ouverte va disparaître le temps d'un outil (l'édition du voyage) :
/// la prochaine fiche créée, celle du retour, reprendra sa hauteur au lieu de
/// s'ouvrir à la hauteur par défaut. Lue une seule fois.
void keepInfoDialogHeightForReturn() => _resumeSnap = _lastSnap;

/// Fiche en dialog, posée en bas de l'écran : un en-tête (barre de
/// développement, nom de l'objet et ses boutons), puis ses [sections] à la
/// suite dans un contenu qui défile. Pas de croix.
///
/// Elle se pose d'elle-même à la taille de ce qu'elle a à montrer : ouverte à
/// la hauteur de son contenu, [heightFactor] au plus, ou réduite à son en-tête
/// sans contenu ([hasContent]). Une fois sa taille réglée à la main, elle la
/// garde.
///
/// - **L'en-tête** règle la taille : glissé vers le haut ou le bas, la fiche
///   passe de son seul en-tête (repliée au maximum) à son ouverture et à
///   toute la hauteur. Un appui sur la barre bascule
///   entre ouverture et toute la hauteur. Repliée au maximum, l'en-tête tiré
///   vers le bas revient en arrière.
/// - **Le reste de la fiche** (son contenu une fois en haut, la place vide
///   sous un contenu court), tiré vers le bas, revient en arrière quelle que
///   soit sa taille.
///
/// Revenir en arrière : la fiche suit le doigt et pâlit ; passé le seuil
/// (retour haptique, barre élargie et colorée), la lâcher la fait sortir par
/// le bas et appelle [onClose]. Repliée au maximum, le seuil est plus court :
/// le geste n'a pas à faire descendre la carte pour aboutir.
///
/// Posée à une hauteur qui laisse voir la carte (repliée ou à son ouverture,
/// pas à toute la hauteur), elle le dit à [onSettle] : le parent y recadre la
/// caméra.
///
/// Glissée de côté puis lâchée, elle passe à sa voisine ([onPrevious],
/// [onNext]) : elle sort d'un côté, la voisine entre de l'autre. Il faut
/// l'avoir tirée au-delà du seuil, ou lancée franchement ; lâchée en deçà,
/// elle revient à sa place. Le doigt se lève entre deux fiches, un geste ne
/// passe donc jamais plus d'un cran.
///
/// Quel que soit le geste, elle s'écarte en découvrant derrière elle, du bord
/// d'où elle vient, le nom de ce qu'il atteint : la voisine de côté
/// ([previousLabel], [nextLabel]), le niveau du dessus par le haut quand on
/// la tire vers le bas ([backLabel]).
///
/// Sous [kSelectionDialogKey], elle garde la taille réglée à la main quand une autre fiche
/// prend sa place (voisine, niveau du dessus ou du dessous).
///
/// Les boutons d'un champ multiligne en édition sont épinglés sous le contenu
/// (voir [PinnedActionsHost]), donc toujours visibles.
class InfoDialog extends StatefulWidget {
  const InfoDialog({
    super.key,
    required this.header,
    required this.sections,
    required this.onClose,
    required this.hasContent,
    this.actions = const [],
    this.heightFactor = kPartialDialogHeightFactor,
    this.onPrevious,
    this.onNext,
    this.previousLabel,
    this.nextLabel,
    this.backLabel,
    this.onSettle,
    this.contentKey,
    this.footer,
    this.notebook = false,
  }) : assert(sections.length > 0);

  /// Le nom de l'objet, dans l'en-tête (typiquement un champ modifiable en
  /// place).
  final Widget header;

  /// Le contenu de la fiche, empilé dans cet ordre et séparé par un blanc.
  final List<Widget> sections;

  /// La fiche est tirée vers le bas : au parent de dire où l'on revient.
  final VoidCallback onClose;

  /// Boutons posés à droite du nom, dans l'en-tête (ex. déplacer une étape).
  final List<Widget> actions;

  /// L'objet a-t-il un contenu (des photos, des notes) ? Sans, la fiche reste
  /// réduite à son en-tête, et la tirer montre le reste. Null : on ne le sait
  /// pas encore, elle attend de même.
  final bool? hasContent;

  /// Part (0..1] de la hauteur disponible occupée, au plus, par la fiche à son
  /// ouverture.
  final double heightFactor;

  /// La fiche voisine, glissée vers la droite (précédente) ou la gauche
  /// (suivante). Null : pas de voisine de ce côté, la fiche résiste.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Ce que l'on atteint de ce côté (« Jour précédent », « Jour suivant ») :
  /// montré derrière la fiche pendant qu'elle s'écarte, le geste est ainsi
  /// nommé avant d'aboutir.
  final String? previousLabel;
  final String? nextLabel;

  /// Le niveau du dessus, celui où mène [onClose] (« Voyage », « Jour ») :
  /// montré de la même façon derrière la fiche tirée vers le bas.
  final String? backLabel;

  /// La fiche s'est posée (ouverte, repliée, ou montre un autre contenu) à
  /// une hauteur qui laisse voir la carte : [covered] px depuis le bas de
  /// l'écran. Pas d'appel à toute la hauteur, ni en revenant en arrière.
  final ValueChanged<double>? onSettle;

  /// Identité de ce que montre le dialog (un autre jour, un autre morceau) :
  /// quand elle change, on revient au premier onglet.
  final Object? contentKey;

  /// Fixé en bas du dialog, sous le contenu qui défile : visible quel que
  /// soit l'onglet.
  final Widget? footer;

  /// La fiche prend l'allure du carnet du voyage : papier jauni, spirale en
  /// haut.
  final bool notebook;

  @override
  State<InfoDialog> createState() => _InfoDialogState();
}

class _InfoDialogState extends State<InfoDialog> with TickerProviderStateMixin {
  /// Au-delà (px/s), un glissement franc de l'en-tête va au cran suivant.
  static const _flickVelocity = 200.0;

  /// Fiche tirée de tant (px) vers le bas, ou lancée plus vite (px/s) : la
  /// lâcher revient en arrière.
  static const _backDistance = 96.0;
  static const _backVelocity = 700.0;

  /// Repliée au maximum, la fiche n'a presque rien à montrer et c'est la
  /// carte qu'on fait descendre en la tirant : un geste court suffit alors à
  /// remonter d'un niveau.
  static const _minimalBackDistance = 40.0;

  /// Au-delà (px/s), un glissement de côté passe à la voisine.
  static const _swipeVelocity = 300.0;

  /// Distance (px) à partir de laquelle lâcher le glissement de côté passe à
  /// la voisine. De quoi laisser le temps de lire ce qu'on découvre derrière
  /// la fiche ; sur une fiche étroite, elle reste atteignable (jamais plus
  /// des trois cinquièmes de sa largeur).
  static const _swipeCommitDistance = 160.0;

  static const _dividerHeight = 1.0;
  static const _contentPadding = 16.0;

  static const _settle = Duration(milliseconds: 220);

  final _pinned = PinnedActionsHost();

  /// Le cran choisi à la main (ou retenu avant un outil). Null : la fiche
  /// suit son contenu.
  _Snap? _chosen = _resumeSnap;

  /// Le pied demande une réponse : il se montre, même sans contenu.
  _Snap get _snap =>
      _chosen ??
      (widget.hasContent == true || widget.footer != null
          ? _Snap.open
          : _Snap.minimal);

  /// Part de la hauteur pendant un glissement de l'en-tête : la fiche suit
  /// le doigt. Null hors glissement.
  double? _dragFactor;

  /// Le glissement d'en-tête en cours revient en arrière (parti de la fiche
  /// repliée, vers le bas) plutôt que de régler la taille. Null : pas encore
  /// décidé (aucun glissement, ou pas encore de mouvement).
  bool? _headerPulls;

  /// Place disponible, au dernier build.
  double _available = 0;
  double _width = 0;

  /// L'en-tête, mesuré : la taille de la fiche repliée au maximum.
  final _headerKey = GlobalKey();
  double _headerHeight = kInfoDialogMinimalHeight;

  /// Le contenu et le pied, mesurés : la taille de la fiche ouverte. Null
  /// avant la première mesure.
  double? _sectionsHeight;
  double _footerHeight = 0;

  /// Le contenu mesuré est bien celui de la fiche montrée, et non de celle
  /// qu'elle remplace.
  bool _measured = false;

  /// Ce qui a été dit en dernier à [InfoDialog.onSettle].
  (Object?, double)? _reported;

  /// La fiche, tirée vers le bas pour revenir en arrière : décalage (px).
  late final AnimationController _pull = AnimationController.unbounded(
    vsync: this,
  );

  /// Le contenu, tiré au-delà de son haut, tire la fiche.
  bool _pullingContent = false;

  /// Lâcher maintenant revient en arrière : retour haptique au passage, la
  /// barre s'élargit et prend la couleur principale.
  bool _willClose = false;

  /// Décalage horizontal (px) pendant un glissement de côté.
  late final AnimationController _slide = AnimationController.unbounded(
    vsync: this,
  );

  /// En carnet, la spirale dépasse au-dessus de la feuille.
  double get _overhang => widget.notebook ? NotebookSpiralPainter.overhang : 0;

  double get _minimalFactor => _available <= 0
      ? 0
      : math.min((_overhang + _headerHeight) / _available, widget.heightFactor);

  /// La fiche ouverte : à la hauteur de son contenu, [InfoDialog.heightFactor]
  /// au plus.
  double get _openFactor {
    final sections = _sectionsHeight;
    if (sections == null || _available <= 0) return widget.heightFactor;
    final height =
        _overhang +
        _headerHeight +
        _dividerHeight +
        sections +
        (widget.footer == null ? 0 : _footerHeight);
    return math.min(height / _available, widget.heightFactor);
  }

  double _factorOf(_Snap s) => switch (s) {
    _Snap.minimal => _minimalFactor,
    _Snap.open => _openFactor,
    _Snap.full => 1,
  };

  double get _factor => _dragFactor ?? _factorOf(_snap);

  /// Distance (px) de glissement vers le bas au-delà de laquelle lâcher
  /// revient en arrière. Le cran ne change pas pendant un tel geste : elle
  /// reste la même du début à la fin.
  double get _backThreshold =>
      _snap == _Snap.minimal ? _minimalBackDistance : _backDistance;

  /// Distance (px) de glissement de côté au-delà de laquelle on passe à la
  /// voisine.
  double get _swipeThreshold => math.min(_swipeCommitDistance, _width * 0.6);

  @override
  void initState() {
    super.initState();
    _resumeSnap = null; // reprise une seule fois
  }

  @override
  void didUpdateWidget(InfoDialog old) {
    super.didUpdateWidget(old);
    if (old.contentKey != widget.contentKey) {
      // Une autre fiche reprend ce cadre (voisine, niveau du dessus ou du
      // dessous) : elle garde la taille réglée à la main.
      // Sortie par le bas : la nouvelle fiche remonte à sa place.
      if (_pull.value != 0) {
        _pull.animateTo(0, duration: _settle, curve: Curves.easeOutCubic);
      }
      _willClose = false;
      _measured = false;
    }
  }

  @override
  void dispose() {
    _pull.dispose();
    _slide.dispose();
    _pinned.dispose();
    super.dispose();
  }

  /// Dit au parent la hauteur où la fiche se pose ([InfoDialog.onSettle]),
  /// sauf à toute la hauteur (la carte est cachée).
  ///
  /// Appelé après chaque mise en page : ne dit que ce qui a changé. Tant qu'on
  /// ne sait pas s'il y a un contenu, la hauteur annoncée est celle de la
  /// fiche la plus haute : le cadrage n'attend pas, et son zoom conviendra
  /// dans les deux cas.
  void _report() {
    _lastSnap = _chosen;
    final onSettle = widget.onSettle;
    if (onSettle == null || _available <= 0 || !_measured) return;
    if (_dragFactor != null || _snap == _Snap.full) return;
    final waiting = _chosen == null && widget.hasContent == null;
    final covered =
        _available * (waiting ? widget.heightFactor : _factorOf(_snap));
    final last = _reported;
    if (last != null &&
        last.$1 == widget.contentKey &&
        (last.$2 - covered).abs() < 1) {
      return;
    }
    _reported = (widget.contentKey, covered);
    onSettle(
      MediaQuery.paddingOf(context).bottom + kInfoDialogMargin + covered,
    );
  }

  void _onSectionsHeight(double height) => setState(() {
    _sectionsHeight = height;
    _measured = true;
  });

  /// L'en-tête a changé de hauteur (un nom sur deux lignes, un autre objet) :
  /// la fiche repliée le suit.
  void _measureHeader() {
    final height = _headerKey.currentContext?.size?.height;
    if (height == null || (height - _headerHeight).abs() < 0.5) return;
    setState(() => _headerHeight = height);
  }

  // ------------------------------------------- L'en-tête : taille ou retour

  void _onHeaderDragUpdate(DragUpdateDetails d) {
    final dy = d.primaryDelta ?? 0;
    // Le premier mouvement décide : vers le bas depuis la fiche repliée au
    // maximum, on revient en arrière ; sinon, on règle la taille.
    _headerPulls ??= _snap == _Snap.minimal && dy > 0;
    if (_headerPulls!) {
      _pullBy(dy);
    } else {
      _resizeBy(dy);
    }
  }

  void _onHeaderDragEnd(DragEndDetails d) {
    final pulls = _headerPulls ?? false;
    _headerPulls = null;
    final v = d.primaryVelocity ?? 0;
    if (pulls) {
      _pullEnd(v);
    } else {
      _resizeEnd(v);
    }
  }

  /// La fiche suit le doigt, entre son seul en-tête et toute la hauteur.
  void _resizeBy(double dy) {
    if (_available <= 0) return;
    setState(() {
      _dragFactor = (_factor - dy / _available).clamp(_minimalFactor, 1.0);
    });
  }

  /// Au relâcher ([v] px/s, > 0 vers le bas) : un geste franc va au cran
  /// suivant dans son sens ; sinon, le cran le plus proche.
  void _resizeEnd(double v) {
    final factor = _factor;
    const stops = _Snap.values;
    const eps = 1e-3;
    final _Snap target;
    if (v < -_flickVelocity) {
      target = stops.firstWhere(
        (s) => _factorOf(s) > factor + eps,
        orElse: () => stops.last,
      );
    } else if (v > _flickVelocity) {
      target = stops.lastWhere(
        (s) => _factorOf(s) < factor - eps,
        orElse: () => stops.first,
      );
    } else {
      target = stops.reduce(
        (a, b) => (_factorOf(a) - factor).abs() <= (_factorOf(b) - factor).abs()
            ? a
            : b,
      );
    }
    setState(() {
      _dragFactor = null;
      _chosen = target;
    });
  }

  /// Un appui sur la barre : la fiche repliée s'ouvre, l'ouverte prend toute
  /// la hauteur, et celle-ci revient à l'ouverture.
  void _toggle() {
    final target = _snap == _Snap.open ? _Snap.full : _Snap.open;
    setState(() => _chosen = target);
  }

  // ------------------------------------------------- Le retour en arrière

  /// La fiche suit le doigt vers le bas. Le seuil franchi, dans un sens ou
  /// dans l'autre : on le sent, et la barre le montre.
  void _pullBy(double dy) {
    _pull.value = math.max(0.0, _pull.value + dy);
    final willClose = _pull.value > _backThreshold;
    if (willClose == _willClose) return;
    HapticFeedback.selectionClick();
    setState(() => _willClose = willClose);
  }

  /// Au relâcher ([v] px/s, > 0 vers le bas) : tirée assez loin ou lancée
  /// vers le bas, la fiche sort par le bas et l'on revient en arrière ;
  /// sinon, elle remonte à sa place.
  Future<void> _pullEnd(double v) async {
    final back = _pull.value > _backThreshold || v > _backVelocity;
    setState(() => _willClose = false);
    if (!back) {
      await _pull.animateTo(0, duration: _settle, curve: Curves.easeOutCubic);
      return;
    }
    await _pull.animateTo(
      _available * _factor + kInfoDialogMargin + 48,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeIn,
    );
    if (mounted) widget.onClose();
  }

  void _onPullUpdate(DragUpdateDetails d) => _pullBy(d.primaryDelta ?? 0);

  void _onPullEnd(DragEndDetails d) => _pullEnd(d.primaryVelocity ?? 0);

  /// Le contenu défile tant qu'il le peut ; tiré au-delà de son haut, c'est
  /// la fiche qu'il tire vers le bas.
  bool _onContentScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is OverscrollNotification &&
        n.dragDetails != null &&
        (n.overscroll < 0 || _pullingContent)) {
      _pullingContent = true;
      _pullBy(-n.overscroll);
    } else if (n is ScrollEndNotification && _pullingContent) {
      _pullingContent = false;
      _pullEnd(n.dragDetails?.primaryVelocity ?? 0);
    }
    return false;
  }

  // ------------------------------------------------------------ De côté

  void _onSwipeUpdate(DragUpdateDetails d) {
    final dx = d.primaryDelta ?? 0;
    final x = _slide.value + dx;
    // Sans voisine de ce côté, la fiche résiste.
    final free = x > 0 ? widget.onPrevious != null : widget.onNext != null;
    _slide.value += free ? dx : dx * 0.3;
  }

  /// Au relâcher seulement : tirée au-delà du seuil, ou lancée franchement,
  /// la fiche sort d'un côté et la voisine entre de l'autre. Le doigt se lève
  /// donc entre deux fiches, et un geste ne passe jamais plus d'un cran.
  Future<void> _onSwipeEnd(DragEndDetails d) async {
    final x = _slide.value;
    final v = d.primaryVelocity ?? 0;
    final flick = v.abs() > _swipeVelocity;
    // Vers la gauche : la suivante ; vers la droite : la précédente.
    final toNext = (flick ? v : x) < 0;
    final go = flick || x.abs() > _swipeThreshold;
    final neighbour = toNext ? widget.onNext : widget.onPrevious;

    if (!go || neighbour == null || _width <= 0) {
      await _slide.animateTo(0, duration: _settle, curve: Curves.easeOut);
      return;
    }
    final out = toNext ? -_width : _width;
    await _slide.animateTo(
      out,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeIn,
    );
    if (!mounted) return;
    neighbour();
    // La voisine est construite à la prochaine image : elle entre alors par
    // l'autre côté.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _slide.value = -out;
    await _slide.animateTo(0, duration: _settle, curve: Curves.easeOutCubic);
  }

  // -------------------------------------------------------------- Rendu

  /// La place vide sous le contenu : de quoi tirer la fiche vers le bas.
  Widget _grab(Widget child) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragUpdate: _onPullUpdate,
    onVerticalDragEnd: _onPullEnd,
    child: child,
  );

  /// L'en-tête : la barre de développement et le nom de l'objet. Toute sa
  /// surface se saisit pour régler la taille ; c'est lui qui reste quand la
  /// fiche est repliée au maximum.
  Widget _header(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      key: _headerKey,
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: _onHeaderDragUpdate,
      onVerticalDragEnd: _onHeaderDragEnd,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // La barre : un appui bascule entre ouverture et toute la hauteur.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            child: SizedBox(
              // Autant d'air au-dessus du titre que la marge sous lui : ainsi
              // centré, il tient le milieu de la fiche repliée au maximum.
              height: 20,
              child: Center(
                // En carnet, la spirale tient lieu de barre : elle ne se
                // montre que pour dire que lâcher reviendra en arrière.
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: widget.notebook && !_willClose
                      ? 0
                      : _willClose
                      ? 48
                      : 36,
                  height: 4,
                  decoration: BoxDecoration(
                    // Lâcher reviendra en arrière : la barre le dit.
                    color: _willClose ? colors.primary : colors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 20),
            child: Row(
              children: [
                Expanded(child: widget.header),
                ...widget.actions,
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Le contenu de la fiche, à sa hauteur d'ouverture au moins : repliée, la
  /// fiche le coupe et n'en montre que le haut (son en-tête).
  Widget _content(BuildContext context, List<Widget> sections) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(context),
      Divider(
        height: _dividerHeight,
        thickness: 0.5,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
      // Le contenu défile ; la barre des boutons d'édition vient juste
      // dessous (collée au texte s'il tient, au bas du dialog s'il défile).
      // Sous un contenu court, la place vide tire la fiche elle aussi
      // (là où il y a du contenu, son défilement garde la main).
      Expanded(
        child: _grab(
          Align(
            alignment: Alignment.topCenter,
            child: PinnedActionsScope(
              host: _pinned,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _onContentScroll,
                      child: SingleChildScrollView(
                        // Même un contenu court se tire : il entraîne
                        // alors la fiche. Sans rebond, pour que le
                        // dépassement revienne à la fiche, sur tous les
                        // systèmes.
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: ClampingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.all(_contentPadding),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          layoutBuilder: (current, previous) => Stack(
                            alignment: Alignment.topCenter,
                            children: [...previous, ?current],
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(widget.contentKey),
                            child: HeightReporter(
                              onHeight: (height) => _onSectionsHeight(
                                height + 2 * _contentPadding,
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: [
                                  for (final (i, section)
                                      in sections.indexed) ...[
                                    if (i > 0) const SizedBox(height: 28),
                                    section,
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  PinnedActionsBar(host: _pinned),
                ],
              ),
            ),
          ),
        ),
      ),
      if (widget.footer != null)
        HeightReporter(
          onHeight: (height) => setState(() => _footerHeight = height),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: widget.footer,
            ),
          ),
        ),
    ],
  );

  /// Ce que le geste en cours atteint, et le bord d'où la fiche s'écarte pour
  /// le découvrir : une voisine sur les côtés, le niveau du dessus par le
  /// haut. Rien tant que la fiche n'a pas bougé, ni sans nom à donner.
  (String?, Alignment) get _hint {
    final x = _slide.value;
    if (x != 0) {
      final toNext = x < 0;
      final neighbour = toNext ? widget.onNext : widget.onPrevious;
      if (neighbour == null) return (null, Alignment.center);
      final label = toNext ? widget.nextLabel : widget.previousLabel;
      return (label, toNext ? Alignment.centerRight : Alignment.centerLeft);
    }
    if (_pull.value > 0) return (widget.backLabel, Alignment.topCenter);
    return (null, Alignment.center);
  }

  /// Derrière la fiche et à sa taille : le repère nommant [_hint]. Fixe —
  /// c'est la fiche qui s'écarte et le découvre peu à peu, de son bord.
  Widget _dragHint(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: Listenable.merge([_slide, _pull]),
      builder: (context, _) {
        final (label, alignment) = _hint;
        if (label == null) return const SizedBox.shrink();
        return Material(
          elevation: kSheetElevation,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          color: colors.primaryContainer,
          child: Align(
            alignment: alignment,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// La fiche en carnet : la feuille jaunie commence sous la spirale, qui
  /// dépasse au-dessus d'elle.
  Widget _notebook(double contentHeight, Widget content) {
    const overhang = NotebookSpiralPainter.overhang;
    return Stack(
      children: [
        Positioned.fill(
          top: overhang,
          child: Material(
            elevation: kSheetElevation,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            color: NotebookPaperPainter.paper,
            child: CustomPaint(
              painter: NotebookPaperPainter(),
              isComplex: true,
              willChange: false,
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: contentHeight - overhang,
                maxHeight: contentHeight - overhang,
                child: content,
              ),
            ),
          ),
        ),
        // Un décor, que le doigt traverse.
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: overhang * 2,
          child: IgnorePointer(
            child: CustomPaint(painter: NotebookSpiralPainter()),
          ),
        ),
      ],
    );
  }

  /// Le cadre de la fiche, à [height] (visible), son contenu posé à
  /// [contentHeight] et coupé au besoin. Il surgit du bas à l'ouverture et
  /// suit le doigt : de côté (voisine) et vers le bas (retour).
  Widget _sheet(
    BuildContext context, {
    required double height,
    required double contentHeight,
    required Widget content,
  }) {
    final hasNeighbour = widget.onPrevious != null || widget.onNext != null;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(
            scale: 0.92 + 0.08 * t,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _dragHint(context),
            AnimatedBuilder(
              animation: Listenable.merge([_slide, _pull]),
              builder: (context, child) => Transform.translate(
                offset: Offset(_slide.value, _pull.value),
                // Tirée vers le bas, elle pâlit à mesure qu'on approche du
                // seuil.
                child: Opacity(
                  opacity:
                      1 - 0.5 * (_pull.value / _backThreshold).clamp(0.0, 1.0),
                  child: child,
                ),
              ),
              child: GestureDetector(
                onHorizontalDragUpdate: hasNeighbour ? _onSwipeUpdate : null,
                onHorizontalDragEnd: hasNeighbour ? _onSwipeEnd : null,
                child: widget.notebook
                    ? _notebook(contentHeight, content)
                    : Material(
                        elevation: kSheetElevation,
                        borderRadius: BorderRadius.circular(20),
                        clipBehavior: Clip.antiAlias,
                        color: Theme.of(context).colorScheme.surface,
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minHeight: contentHeight,
                          maxHeight: contentHeight,
                          child: content,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measureHeader();
      _report();
    });

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(kInfoDialogMargin),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
            child: LayoutBuilder(
              builder: (context, constraints) {
                _available = constraints.maxHeight;
                _width = constraints.maxWidth;
                final low = _openFactor;
                // Pendant un glissement de l'en-tête, elle suit le doigt ; au
                // relâcher, elle rejoint son cran.
                return TweenAnimationBuilder<double>(
                  tween: Tween(end: _factor),
                  duration: _dragFactor == null ? _settle : Duration.zero,
                  curve: Curves.easeOutCubic,
                  builder: (context, factor, content) => _sheet(
                    context,
                    height: _available * factor,
                    contentHeight: _available * math.max(factor, low),
                    content: content!,
                  ),
                  child: _content(context, widget.sections),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
