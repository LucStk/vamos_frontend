import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/map/ui/chrome/dock/dock_button.dart';
import 'package:vamos_cartographie/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/ui_kit/inputs/pinned_actions.dart';

/// Part de la hauteur disponible prise par un dialog qui laisse voir la carte
/// (jour, morceau, waypoint) ; la fiche du voyage prend tout.
const kPartialDialogHeightFactor = 0.55;

/// Marge autour d'un [InfoDialog], en haut comme en bas : il n'y a plus de
/// dock sous une fiche ouverte, ses boutons sont dans son en-tête.
const kInfoDialogMargin = 12.0;

/// Clé commune des dialogs qui laissent la carte visible (jour, morceau,
/// waypoint) : passer de l'un à l'autre garde le même [InfoDialog] (même
/// cadre, pas de réapparition), seuls son contenu et ses onglets changent.
/// Un seul de ces dialogs existe à la fois.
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

/// Fiche en dialog, posée en bas de l'écran : un en-tête (titre et ses
/// boutons), des onglets, un contenu qui défile. La croix est à l'extérieur,
/// dans sa propre boîte, au-dessus du coin haut droit.
///
/// Sa taille ne dépend pas de l'onglet. Une fiche [expandable] se tire
/// (par sa poignée et son en-tête) de [heightFactor] jusqu'à toute la hauteur,
/// et revient ; les autres ont une taille fixe. Les boutons valider / annuler
/// d'un champ multiligne en édition y sont épinglés sous le contenu (voir
/// [PinnedActionsHost]), donc toujours visibles.
///
/// Partagée par la fiche du voyage (à mi-hauteur, à développer) et celles
/// d'une journée, d'un morceau, d'une étape (une partie, pour garder la carte
/// visible).
class InfoDialog extends StatefulWidget {
  const InfoDialog({
    super.key,
    required this.header,
    required this.pages,
    required this.onClose,
    this.actions = const [],
    this.heightFactor = 1,
    this.expandable = false,
    this.closeButton = true,
    this.contentKey,
    this.footer,
  }) : assert(pages.length > 0);

  /// Le titre, en haut (typiquement un champ modifiable en place).
  final Widget header;

  /// Un seul onglet : la barre d'onglets est alors masquée.
  final List<InfoDialogPage> pages;

  /// Ferme la fiche : sa croix ([closeButton]) et, pour une fiche
  /// [expandable], le glissement vers le bas.
  final VoidCallback onClose;

  /// Boutons posés entre le titre et la croix (ex. déplacer une étape).
  final List<Widget> actions;

  /// Part (0..1] de la hauteur disponible occupée par le dialog (à
  /// l'ouverture, pour une fiche [expandable]).
  final double heightFactor;

  /// Se tire vers le haut jusqu'à toute la hauteur disponible, et vers le
  /// bas pour se fermer.
  final bool expandable;

  /// La croix, dans sa propre boîte au-dessus du coin haut droit. Sans elle,
  /// une fiche [expandable] se ferme en la tirant vers le bas.
  final bool closeButton;

  /// Identité de ce que montre le dialog (un autre jour, un autre morceau) :
  /// quand elle change, on revient au premier onglet.
  final Object? contentKey;

  /// Fixé en bas du dialog, sous le contenu qui défile : visible quel que
  /// soit l'onglet.
  final Widget? footer;

  @override
  State<InfoDialog> createState() => _InfoDialogState();
}

class _InfoDialogState extends State<InfoDialog> {
  /// Hauteur prise par la croix au-dessus de la fiche (rien sans croix).
  double get _closeSpace =>
      widget.closeButton ? DockButton.size + DockButton.gap : 0;

  /// Au-delà (px/s), un glissement franc décide seul du sens.
  static const _flickVelocity = 200.0;

  int _tab = 0;
  final _pinned = PinnedActionsHost();

  /// Fiche développée à toute la hauteur ([InfoDialog.expandable]).
  bool _expanded = false;

  /// Part de la hauteur pendant un glissement : la fiche suit le doigt. Null
  /// hors glissement.
  double? _dragFactor;

  /// Hauteur que se partage la fiche (sans la croix), au dernier build.
  double _available = 0;

  /// Tirée vers le bas jusqu'à se fermer : elle glisse hors de l'écran, puis
  /// [InfoDialog.onClose].
  bool _closing = false;

  double get _factor =>
      _dragFactor ??
      (_closing ? 0 : (_expanded ? 1 : widget.heightFactor));

  void _onDragUpdate(DragUpdateDetails d) {
    if (_available <= 0) return;
    setState(() {
      // Sous sa hauteur d'ouverture, elle glisse vers le bas (fermeture).
      _dragFactor = (_factor - (d.primaryDelta ?? 0) / _available).clamp(
        0.0,
        1.0,
      );
    });
  }

  /// Au relâcher : la direction d'un geste franc, sinon la position la plus
  /// proche. Vers le bas depuis la hauteur d'ouverture, elle se ferme.
  void _onDragEnd(DragEndDetails d) {
    final factor = _factor;
    final low = widget.heightFactor;
    setState(() {
      _dragFactor = null;
      switch (d.primaryVelocity ?? 0) {
        case < -_flickVelocity:
          _expanded = true;
        case > _flickVelocity:
          // Développée : elle revient à sa hauteur d'ouverture ; sinon, elle
          // se ferme.
          if (_expanded && factor > low) {
            _expanded = false;
          } else {
            _closing = true;
          }
        default:
          if (factor < low / 2) {
            _closing = true;
          } else {
            _expanded = factor > (low + 1) / 2;
          }
      }
    });
    // Déjà tout en bas : plus rien à animer, donc pas d'`onEnd` à attendre.
    if (_closing && factor <= 0) widget.onClose();
  }

  @override
  void didUpdateWidget(InfoDialog old) {
    super.didUpdateWidget(old);
    if (old.contentKey != widget.contentKey) _tab = 0;
  }

  @override
  void dispose() {
    _pinned.dispose();
    super.dispose();
  }

  /// Poignée et en-tête : de quoi tirer une fiche [InfoDialog.expandable].
  Widget _grab(Widget child) => !widget.expandable
      ? child
      : GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: _onDragUpdate,
          onVerticalDragEnd: _onDragEnd,
          child: child,
        );

  /// La poignée, en haut de la fiche : un appui la développe ou la réduit.
  Widget _handle(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => _expanded = !_expanded),
    child: SizedBox(
      height: 16,
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outline,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    ),
  );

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
                // La croix, au-dessus, prend sa part de place avant le
                // partage.
                _available = constraints.maxHeight - _closeSpace;
                // Une taille déduite de la place disponible, et non du
                // contenu : le dialog ne bouge pas quand on change d'onglet.
                // Pendant un glissement, il suit le doigt ; au relâcher, il
                // rejoint sa position.
                // Sous sa hauteur d'ouverture, elle ne rétrécit plus : elle
                // glisse vers le bas, jusqu'à sortir de l'écran.
                final low = widget.heightFactor;
                return TweenAnimationBuilder<double>(
                  tween: Tween(end: _factor),
                  duration: _dragFactor == null
                      ? const Duration(milliseconds: 220)
                      : Duration.zero,
                  curve: Curves.easeOutCubic,
                  onEnd: _closing ? widget.onClose : null,
                  builder: (context, factor, child) => Transform.translate(
                    offset: Offset(0, math.max(0, low - factor) * _available),
                    child: SizedBox(
                      width: double.infinity,
                      height: _closeSpace + _available * math.max(factor, low),
                      child: child,
                    ),
                  ),
                  // Surgit du bas de l'écran.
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // La croix, dans sa propre boîte, à l'extérieur de la
                        // fiche, au-dessus de son coin haut droit.
                        if (widget.closeButton) ...[
                          Align(
                            alignment: Alignment.centerRight,
                            child: DockButton(
                              icon: Icons.close,
                              tooltip: 'Fermer',
                              onPressed: widget.onClose,
                            ),
                          ),
                          const SizedBox(height: DockButton.gap),
                        ],
                        Expanded(
                          child: Material(
                            elevation: kSheetElevation,
                            borderRadius: BorderRadius.circular(20),
                            clipBehavior: Clip.antiAlias,
                            color: Theme.of(context).colorScheme.surface,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _grab(
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (widget.expandable) _handle(context),
                                      Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          16,
                                          widget.expandable ? 4 : 12,
                                          8,
                                          0,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(child: widget.header),
                                            ...widget.actions,
                                          ],
                                        ),
                                      ),
                                    ],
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
                                              i == tab
                                                  ? page.selectedIcon ?? page.icon
                                                  : page.icon,
                                            ),
                                            label: Text(page.label),
                                          ),
                                      ],
                                      selected: {tab},
                                      onSelectionChanged: (s) =>
                                          setState(() => _tab = s.first),
                                    ),
                                  ),
                                // Le contenu défile ; la barre des boutons d'édition
                                // vient juste dessous (collée au texte s'il tient, au
                                // bas du dialog s'il défile).
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: PinnedActionsScope(
                                      host: _pinned,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Flexible(
                                            child: SingleChildScrollView(
                                              padding: const EdgeInsets.all(16),
                                              child: AnimatedSwitcher(
                                                duration: const Duration(
                                                  milliseconds: 200,
                                                ),
                                                layoutBuilder: (current, previous) =>
                                                    Stack(
                                                      alignment: Alignment.topCenter,
                                                      children: [...previous, ?current],
                                                    ),
                                                child: KeyedSubtree(
                                                  key: ValueKey((
                                                    widget.contentKey,
                                                    tab,
                                                  )),
                                                  child: pages[tab].child,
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
                                if (widget.footer != null)
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        top: BorderSide(
                                          color: Theme.of(context).dividerColor,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      child: widget.footer,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
