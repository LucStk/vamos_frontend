import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dock/dock_button.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le dock d'un outil, en bas de l'écran, comme celui de la lecture du trip.
///
/// - Sans panneau : un bouton retour en bas à gauche, rien d'autre.
/// - Avec un panneau : il se déploie depuis le bas et prend la place du
///   retour ; sa croix est à l'extérieur, dans sa propre boîte, au-dessus de
///   son coin haut droit, comme celle des fiches. On ferme le panneau avant
///   de pouvoir revenir en arrière.
///
/// Avec une barre d'outils ([toolbar]), elle reste en bas ; le panneau se
/// déploie au-dessus d'elle, sans la cacher. Le retour est alors ailleurs.
///
/// Ne connaît ni les modes ni Riverpod : le parent donne le [panel] (ou null)
/// et les deux actions. [panelKey] identifie le panneau : le changer l'échange
/// en fondu, le garder le met seulement à jour.
class EditDock extends StatefulWidget {
  const EditDock({
    super.key,
    required this.onBack,
    required this.onClose,
    this.panel,
    this.panelKey,
    this.toolbar,
    this.abovePanel,
    this.belowToolbar,
  });

  /// Le bouton retour.
  final VoidCallback onBack;

  /// La croix du panneau.
  final VoidCallback onClose;

  final Widget? panel;
  final Object? panelKey;

  /// Toujours visible en bas, à la place du retour.
  final Widget? toolbar;

  /// Avec [toolbar] : posé en haut du dock, à droite, au-dessus du panneau.
  final Widget? abovePanel;

  /// Posé juste sous [toolbar], tout en bas : la barre des calques.
  final Widget? belowToolbar;

  @override
  State<EditDock> createState() => _EditDockState();
}

class _EditDockState extends State<EditDock>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 240);
  static const _margin = 12.0;
  static const _radius = 20.0;

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: _duration,
    value: widget.panel == null ? 0 : 1,
  );

  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _open,
    curve: Curves.easeOutCubic,
  );

  /// Dernier panneau affiché : il reste le temps de la fermeture.
  Widget? _shown;
  Object? _shownKey;

  /// Clé du fondu entre deux panneaux : un compteur, jamais réutilisé. Avec la
  /// clé du panneau elle-même, repasser à un panneau encore en train de
  /// disparaître donnerait deux enfants de même clé.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _shown = widget.panel;
    _shownKey = widget.panelKey;
  }

  @override
  void didUpdateWidget(EditDock old) {
    super.didUpdateWidget(old);
    if (widget.panel != null) {
      // Le panneau est remplacé par un autre (et non simplement mis à jour).
      if (_shown != null && widget.panelKey != _shownKey) _generation++;
      _shown = widget.panel;
      _shownKey = widget.panelKey;
      _open.forward();
    } else {
      _open.reverse();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _open.dispose();
    super.dispose();
  }

  Widget _surface({required Widget child}) => Material(
    elevation: kSheetElevation,
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(_radius),
    clipBehavior: Clip.antiAlias,
    child: child,
  );

  /// Le panneau et, au-dessus de son coin haut droit, sa croix.
  Widget _panel() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: DockButton(
          icon: Icons.close,
          tooltip: context.l10n.commonClose,
          onPressed: widget.onClose,
        ),
      ),
      const SizedBox(height: DockButton.gap),
      _surface(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: AnimatedSize(
            duration: _duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: _duration,
              child: KeyedSubtree(key: ValueKey(_generation), child: _shown!),
            ),
          ),
        ),
      ),
    ],
  );

  /// Le panneau à [t] de son déploiement. Ouvert en grand : plus rien à
  /// découper, l'ombre du bord haut reste entière.
  Widget _reveal(double t) => t >= 1
      ? _panel()
      : ClipRect(
          clipper: const _RevealClipper(),
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: t,
            child: Opacity(opacity: t, child: _panel()),
          ),
        );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_margin),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
            child: AnimatedBuilder(
              animation: _curve,
              builder: (context, _) {
                final t = _curve.value;
                final toolbar = widget.toolbar;
                if (toolbar != null) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.abovePanel case final above?) ...[
                        Align(alignment: Alignment.centerRight, child: above),
                        const SizedBox(height: DockButton.gap),
                      ],
                      if (t > 0 && _shown != null) ...[
                        _reveal(t),
                        const SizedBox(height: DockButton.gap),
                      ],
                      // Clé : la barre change de rang quand le panneau
                      // paraît, son état (boîte ouverte) doit la suivre.
                      KeyedSubtree(
                        key: const ValueKey('toolbar'),
                        child: toolbar,
                      ),
                      if (widget.belowToolbar case final below?) ...[
                        const SizedBox(height: DockButton.gap),
                        KeyedSubtree(
                          key: const ValueKey('belowToolbar'),
                          child: below,
                        ),
                      ],
                    ],
                  );
                }
                return Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Le retour s'efface quand le panneau s'ouvre : celui-ci
                    // descend jusqu'en bas et prend sa place.
                    if (t < 1)
                      Align(
                        alignment: Alignment.bottomLeft,
                        heightFactor: 1,
                        child: IgnorePointer(
                          ignoring: t > 0,
                          child: Opacity(
                            opacity: 1 - t,
                            child: DockButton(
                              icon: Icons.adaptive.arrow_back,
                              tooltip: context.l10n.commonBack,
                              onPressed: widget.onBack,
                            ),
                          ),
                        ),
                      ),
                    // Le panneau se déploie vers le haut, sa croix en dernier.
                    // Fermé, il n'existe plus du tout (ni ombre ni liseré).
                    if (t > 0 && _shown != null) _reveal(t),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Ne coupe que le bord haut du panneau en cours de dévoilement : l'ombre des
/// autres côtés reste visible.
class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper();

  static const _shadow = 24.0;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-_shadow, 0, size.width + _shadow, size.height + _shadow);

  @override
  bool shouldReclip(_RevealClipper oldClipper) => false;
}
