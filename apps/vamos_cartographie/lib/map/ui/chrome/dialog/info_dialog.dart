import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/ui_kit/inputs/pinned_actions.dart';

/// Part de la hauteur disponible prise par une fiche à son ouverture (voyage,
/// jour, morceau, waypoint) : la carte reste visible au-dessus.
const kPartialDialogHeightFactor = 0.55;

/// Marge autour d'un [InfoDialog], en haut comme en bas : il n'y a pas de
/// dock sous une fiche ouverte, ses boutons sont dans son en-tête.
const kInfoDialogMargin = 12.0;

/// Hauteur d'une fiche repliée au minimum ([InfoDialog.minimal]) : sa poignée
/// et son en-tête (son nom).
const kInfoDialogMinimalHeight = 80.0;

/// Clé commune des fiches de la lecture d'un voyage (voyage, jour, morceau,
/// waypoint) : passer de l'une à l'autre garde le même [InfoDialog] (même
/// cadre, même hauteur, pas de réapparition), seuls son contenu et ses
/// onglets changent. Une seule de ces fiches existe à la fois.
final kSelectionDialogKey = GlobalKey(debugLabel: 'selection_dialog');

/// Un onglet d'un [InfoDialog].
class InfoDialogPage {
  const InfoDialogPage({
    required this.label,
    required this.icon,
    required this.child,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final Widget child;
}

/// Hauteurs où une fiche se pose.
enum _Snap { closed, minimal, open, full }

/// Fiche en dialog, posée en bas de l'écran : une barre de développement, un
/// en-tête (titre et ses boutons), des onglets, un contenu qui défile. Pas de
/// croix.
///
/// Deux gestes verticaux, distincts :
/// - **la barre** règle la taille : de son seul en-tête ([minimal]) à son
///   ouverture ([heightFactor]) et à toute la hauteur ; tirée sous sa plus
///   petite taille, elle ferme. Un appui bascule entre ouverture et toute la
///   hauteur.
/// - **la fiche** (son en-tête, son contenu une fois en haut, la place vide
///   sous un contenu court), tirée vers le bas, revient en arrière : elle
///   suit le doigt, pâlit, et passé le seuil (retour haptique, barre colorée),
///   la lâcher la fait sortir par le bas et appelle [onClose], quelle que
///   soit sa taille.
///
/// Posée à une hauteur qui laisse voir la carte (repliée ou à son ouverture,
/// pas à toute la hauteur), elle le dit à [onSettle] : le parent y recadre la
/// caméra.
///
/// Glissée de côté, elle passe à sa voisine ([onPrevious], [onNext]) : elle
/// sort d'un côté, la voisine entre de l'autre.
///
/// Sous [kSelectionDialogKey], elle garde sa taille quand une autre fiche
/// prend sa place (voisine, niveau du dessus ou du dessous).
///
/// Sa taille ne dépend pas de l'onglet. Les boutons valider / annuler d'un
/// champ multiligne en édition y sont épinglés sous le contenu (voir
/// [PinnedActionsHost]), donc toujours visibles.
class InfoDialog extends StatefulWidget {
  const InfoDialog({
    super.key,
    required this.header,
    required this.pages,
    required this.onClose,
    this.actions = const [],
    this.heightFactor = kPartialDialogHeightFactor,
    this.minimal = true,
    this.onPrevious,
    this.onNext,
    this.onSettle,
    this.contentKey,
    this.footer,
  }) : assert(pages.length > 0);

  /// Le titre, en haut (typiquement un champ modifiable en place).
  final Widget header;

  /// Un seul onglet : la barre d'onglets est alors masquée.
  final List<InfoDialogPage> pages;

  /// La fiche est fermée (tirée vers le bas) : au parent de dire où l'on va.
  final VoidCallback onClose;

  /// Boutons posés à droite du titre (ex. déplacer une étape).
  final List<Widget> actions;

  /// Part (0..1] de la hauteur disponible occupée par la fiche à son
  /// ouverture.
  final double heightFactor;

  /// Se replie (par sa barre) jusqu'à son seul en-tête. Faux : sa plus petite
  /// taille est son ouverture.
  final bool minimal;

  /// La fiche voisine, glissée vers la droite (précédente) ou la gauche
  /// (suivante). Null : pas de voisine de ce côté, la fiche résiste.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// La fiche s'est posée (ouverte, repliée, ou montre un autre contenu) à
  /// une hauteur qui laisse voir la carte : [covered] px depuis le bas de
  /// l'écran. Pas d'appel à toute la hauteur, ni à la fermeture.
  final ValueChanged<double>? onSettle;

  /// Identité de ce que montre le dialog (un autre jour, un autre morceau) :
  /// quand elle change, on revient au premier onglet.
  final Object? contentKey;

  /// Fixé en bas du dialog, sous le contenu qui défile : visible quel que
  /// soit l'onglet.
  final Widget? footer;

  @override
  State<InfoDialog> createState() => _InfoDialogState();
}

class _InfoDialogState extends State<InfoDialog> with TickerProviderStateMixin {
  /// Au-delà (px/s), un glissement franc de la barre va au cran suivant.
  static const _flickVelocity = 200.0;

  /// Barre tirée de tant (px) sous la plus petite taille : la lâcher ferme.
  static const _closeDistance = 48.0;

  /// Fiche tirée de tant (px) vers le bas, ou lancée plus vite (px/s) : la
  /// lâcher revient en arrière.
  static const _backDistance = 96.0;
  static const _backVelocity = 700.0;

  /// Au-delà (px/s), un glissement de côté passe à la voisine.
  static const _swipeVelocity = 300.0;

  static const _settle = Duration(milliseconds: 220);

  int _tab = 0;
  final _pinned = PinnedActionsHost();

  _Snap _snap = _Snap.open;

  /// Part de la hauteur pendant un glissement de la barre : la fiche suit le
  /// doigt. Null hors glissement.
  double? _dragFactor;

  /// Place disponible, au dernier build.
  double _available = 0;
  double _width = 0;

  /// La fiche, tirée vers le bas pour revenir en arrière : décalage (px).
  late final AnimationController _pull = AnimationController.unbounded(
    vsync: this,
  );

  /// Le contenu, tiré au-delà de son haut, tire la fiche.
  bool _pullingContent = false;

  /// Lâcher maintenant ferme la fiche : retour haptique au passage, la barre
  /// prend la couleur principale.
  bool _willClose = false;

  /// Décalage horizontal (px) pendant un glissement de côté.
  late final AnimationController _slide = AnimationController.unbounded(
    vsync: this,
  );

  double get _minimalFactor => _available <= 0
      ? 0
      : math.min(kInfoDialogMinimalHeight / _available, widget.heightFactor);

  /// La plus petite taille où la fiche se pose ; en dessous, elle glisse
  /// vers le bas pour se fermer.
  double get _floor => widget.minimal ? _minimalFactor : widget.heightFactor;

  double _factorOf(_Snap s) => switch (s) {
    _Snap.closed => 0,
    _Snap.minimal => _minimalFactor,
    _Snap.open => widget.heightFactor,
    _Snap.full => 1,
  };

  double get _factor => _dragFactor ?? _factorOf(_snap);

  List<_Snap> get _stops => [
    if (widget.minimal) _Snap.minimal,
    _Snap.open,
    _Snap.full,
  ];

  /// Sous cette part de la hauteur, lâcher la barre ferme la fiche.
  double get _closeLine =>
      _available <= 0 ? 0 : _floor - _closeDistance / _available;

  @override
  void initState() {
    super.initState();
    _reportAfterLayout();
  }

  @override
  void didUpdateWidget(InfoDialog old) {
    super.didUpdateWidget(old);
    if (old.contentKey != widget.contentKey) {
      _tab = 0;
      // Une autre fiche reprend ce cadre (voisine, niveau du dessus) : elle
      // garde sa taille. Si l'on est remonté en fermant par la barre, elle
      // reprend la plus petite ; une fiche sans état replié, son ouverture.
      if (_snap == _Snap.closed) {
        _snap = widget.minimal ? _Snap.minimal : _Snap.open;
      }
      if (_snap == _Snap.minimal && !widget.minimal) _snap = _Snap.open;
      // Sortie par le bas : la nouvelle fiche remonte à sa place.
      if (_pull.value != 0) {
        _pull.animateTo(0, duration: _settle, curve: Curves.easeOutCubic);
      }
      _willClose = false;
      _reportAfterLayout();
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
  /// sauf à toute la hauteur (la carte est cachée) ou à la fermeture.
  void _report(_Snap snap) {
    final onSettle = widget.onSettle;
    if (onSettle == null || _available <= 0) return;
    if (snap == _Snap.full || snap == _Snap.closed) return;
    onSettle(
      MediaQuery.paddingOf(context).bottom +
          kInfoDialogMargin +
          _available * _factorOf(snap),
    );
  }

  /// Après la mise en page : [_available] n'est connu qu'alors.
  void _reportAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report(_snap);
    });
  }

  /// Le seuil de fermeture franchi, dans un sens ou dans l'autre : on le
  /// sent, et la barre le montre.
  void _setWillClose(bool value) {
    if (value == _willClose) return;
    HapticFeedback.selectionClick();
    setState(() => _willClose = value);
  }

  // ------------------------------------------------- La barre : la taille

  void _onResizeUpdate(DragUpdateDetails d) {
    if (_available <= 0) return;
    final factor = (_factor - (d.primaryDelta ?? 0) / _available).clamp(
      0.0,
      1.0,
    );
    setState(() => _dragFactor = factor);
    _setWillClose(factor < _closeLine);
  }

  /// Au relâcher : sous la plus petite taille, la fiche se ferme ; un geste
  /// franc va au cran suivant dans son sens ; sinon, le cran le plus proche.
  void _onResizeEnd(DragEndDetails d) {
    final factor = _factor;
    final stops = _stops;
    final v = d.primaryVelocity ?? 0;
    const eps = 1e-3;
    final _Snap target;
    if (factor < _closeLine) {
      target = _Snap.closed;
    } else if (v < -_flickVelocity) {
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
    final moved = target != _snap;
    setState(() {
      _dragFactor = null;
      _willClose = false;
      _snap = target;
    });
    if (moved) _report(target);
    // Déjà tout en bas : plus rien à animer, donc pas d'`onEnd` à attendre.
    if (target == _Snap.closed && factor <= 0) widget.onClose();
  }

  /// Un appui sur la barre : la fiche repliée s'ouvre, l'ouverte prend toute
  /// la hauteur, et celle-ci revient à l'ouverture.
  void _toggle() {
    final target = _snap == _Snap.open ? _Snap.full : _Snap.open;
    setState(() => _snap = target);
    _report(target);
  }

  // ------------------------------------------- La fiche : retour en arrière

  void _pullBy(double dy) {
    _pull.value = math.max(0.0, _pull.value + dy);
    _setWillClose(_pull.value > _backDistance);
  }

  /// Au relâcher ([v] px/s, > 0 vers le bas) : tirée assez loin ou lancée
  /// vers le bas, la fiche sort par le bas et l'on revient en arrière ;
  /// sinon, elle remonte à sa place.
  Future<void> _pullEnd(double v) async {
    final back = _pull.value > _backDistance || v > _backVelocity;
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

  Future<void> _onSwipeEnd(DragEndDetails d) async {
    final x = _slide.value;
    final v = d.primaryVelocity ?? 0;
    final flick = v.abs() > _swipeVelocity;
    // Vers la gauche : la suivante ; vers la droite : la précédente.
    final toNext = (flick ? v : x) < 0;
    final go = flick || x.abs() > _width * 0.25;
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

  /// L'en-tête, la place vide sous le contenu : de quoi tirer la fiche vers
  /// le bas.
  Widget _grab(Widget child) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragUpdate: _onPullUpdate,
    onVerticalDragEnd: _onPullEnd,
    child: child,
  );

  /// La barre de développement : elle règle la taille de la fiche.
  Widget _handle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      onVerticalDragUpdate: _onResizeUpdate,
      onVerticalDragEnd: _onResizeEnd,
      child: SizedBox(
        height: 20,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: _willClose ? 48 : 36,
            height: 4,
            decoration: BoxDecoration(
              // Lâcher fermera la fiche : la barre le dit.
              color: _willClose ? colors.primary : colors.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  /// Le contenu de la fiche, à sa hauteur d'ouverture au moins : repliée, la
  /// fiche le coupe et n'en montre que le haut (barre et en-tête).
  Widget _content(BuildContext context, List<InfoDialogPage> pages, int tab) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _handle(context),
          _grab(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
              child: Row(
                children: [
                  Expanded(child: widget.header),
                  ...widget.actions,
                ],
              ),
            ),
          ),
          if (pages.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final (i, page) in pages.indexed)
                    ButtonSegment(
                      value: i,
                      icon: Icon(
                        i == tab ? page.selectedIcon ?? page.icon : page.icon,
                      ),
                      label: Text(page.label),
                    ),
                ],
                selected: {tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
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
                            padding: const EdgeInsets.all(16),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              layoutBuilder: (current, previous) => Stack(
                                alignment: Alignment.topCenter,
                                children: [...previous, ?current],
                              ),
                              child: KeyedSubtree(
                                key: ValueKey((widget.contentKey, tab)),
                                child: pages[tab].child,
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
            DecoratedBox(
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
        ],
      );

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
        child: AnimatedBuilder(
          animation: Listenable.merge([_slide, _pull]),
          builder: (context, child) => Transform.translate(
            offset: Offset(_slide.value, _pull.value),
            // Tirée vers le bas, elle pâlit à mesure qu'on approche du seuil.
            child: Opacity(
              opacity: 1 - 0.5 * (_pull.value / _backDistance).clamp(0.0, 1.0),
              child: child,
            ),
          ),
          child: GestureDetector(
            onHorizontalDragUpdate: hasNeighbour ? _onSwipeUpdate : null,
            onHorizontalDragEnd: hasNeighbour ? _onSwipeEnd : null,
            child: Material(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.pages;
    final tab = _tab.clamp(0, pages.length - 1);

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
                final low = widget.heightFactor;
                // Une taille déduite de la place disponible, et non du
                // contenu : la fiche ne bouge pas quand on change d'onglet.
                // Pendant un glissement de la barre, elle suit le doigt ; au
                // relâcher, elle rejoint son cran.
                return TweenAnimationBuilder<double>(
                  tween: Tween(end: _factor),
                  duration: _dragFactor == null ? _settle : Duration.zero,
                  curve: Curves.easeOutCubic,
                  onEnd: _snap == _Snap.closed ? widget.onClose : null,
                  builder: (context, factor, content) {
                    final floor = _floor;
                    // Sous sa plus petite taille, elle ne rétrécit plus : elle
                    // glisse vers le bas, et pâlit, jusqu'à sortir de l'écran.
                    return Transform.translate(
                      offset: Offset(
                        0,
                        math.max(0.0, floor - factor) * _available,
                      ),
                      child: Opacity(
                        opacity: floor <= 0
                            ? 1
                            : (0.4 + 0.6 * factor / floor).clamp(0.4, 1.0),
                        child: _sheet(
                          context,
                          height: _available * math.max(factor, floor),
                          contentHeight: _available * math.max(factor, low),
                          content: content!,
                        ),
                      ),
                    );
                  },
                  child: _content(context, pages, tab),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
