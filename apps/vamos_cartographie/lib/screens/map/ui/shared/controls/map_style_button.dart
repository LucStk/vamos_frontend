import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/screens/shared/trip/mobility_type_display.dart';
import 'package:vamos_cartographie/screens/map/layers/base_map.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le bouton du fond de carte, à la manière des applications de cartographie :
/// une vignette du fond courant. Un appui déploie au-dessus de lui le panneau
/// des fonds et des réseaux à mettre en avant ; un appui ailleurs le replie.
class MapStyleButton extends ConsumerStatefulWidget {
  const MapStyleButton({
    super.key,
    this.dropDown = false,
    this.showNetworks = true,
  });

  /// Posé en haut à droite de l'écran : le panneau se déplie sous le bouton,
  /// aligné sur son bord droit, plutôt qu'au-dessus de lui.
  final bool dropDown;

  /// Les réseaux à mettre en avant, dans le panneau et en pastille sur le
  /// bouton. Seule l'exploration les dessine sur la carte (`MapCanvas`) :
  /// ailleurs, on ne propose que le fond.
  final bool showNetworks;

  @override
  ConsumerState<MapStyleButton> createState() => _MapStyleButtonState();
}

class _MapStyleButtonState extends ConsumerState<MapStyleButton>
    with SingleTickerProviderStateMixin {
  static const _size = 60.0;
  static const _radius = BorderRadius.all(Radius.circular(12));

  final _panel = OverlayPortalController();

  /// Le panneau suit le bouton, où qu'il soit posé.
  final _link = LayerLink();

  late final AnimationController _unfold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );

  @override
  void dispose() {
    _unfold.dispose();
    super.dispose();
  }

  void _open() {
    _panel.show();
    _unfold.forward();
  }

  /// Le panneau se replie, puis quitte la surcouche. Rouvert entre-temps,
  /// le repli est interrompu et cette suite ne vient jamais.
  void _close() => _unfold.reverse().then((_) {
    if (mounted) _panel.hide();
  });

  @override
  Widget build(BuildContext context) {
    // Rien tant que le choix n'est pas lu : la vignette serait fausse.
    final current = ref.watch(selectedBaseMapProvider).value;
    if (current == null) return const SizedBox.shrink();
    final highlight = widget.showNetworks
        ? ref.watch(highlightedNetworkProvider)
        : null;

    final label = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );

    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _panel,
        overlayChildBuilder: (_) => _overlay(),
        child: Tooltip(
          message: context.l10n.baseMapTitle,
          child: Material(
            elevation: 3,
            borderRadius: _radius,
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: _size,
              height: _size,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _BaseMapPreviewPainter(current.preview)),
                  // Le nom, sur un dégradé sombre : lisible sur tous les fonds.
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x99000000)],
                        ),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(2, 8, 2, 3),
                          child: Text(
                            current.label(context.l10n),
                            style: label,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Un réseau mis en avant se voit sur le bouton, même
                  // replié : c'est là qu'on l'éteint.
                  if (highlight != null)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: _Badge(highlight.mobility.display),
                    ),
                  // Le cadre, par-dessus la vignette.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: _radius,
                      border: Border.fromBorderSide(
                        BorderSide(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                  // L'appui, au-dessus de tout : sur le `Material` du
                  // dessous, l'effet d'encre serait caché par la vignette.
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => _panel.isShowing ? _close() : _open(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Toute la surcouche : de quoi replier le panneau d'un appui ailleurs, et
  /// le panneau lui-même, posé au-dessus du bouton et déplié depuis lui.
  Widget _overlay() {
    final curved = CurvedAnimation(parent: _unfold, curve: Curves.easeOutCubic);
    final down = widget.dropDown;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _close,
          ),
        ),
        CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: down ? Alignment.bottomRight : Alignment.topLeft,
          followerAnchor: down ? Alignment.topRight : Alignment.bottomLeft,
          offset: Offset(0, down ? 8 : -8),
          child: FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              alignment: down ? Alignment.topRight : Alignment.bottomLeft,
              scale: Tween(begin: 0.85, end: 1.0).animate(curved),
              child: _StylePanel(showNetworks: widget.showNetworks),
            ),
          ),
        ),
      ],
    );
  }
}

/// Le panneau déplié : les fonds de carte, puis les réseaux à mettre en
/// avant. Il reste ouvert pendant qu'on essaie : chaque choix s'applique
/// aussitôt sur la carte, derrière.
class _StylePanel extends ConsumerWidget {
  const _StylePanel({required this.showNetworks});

  final bool showNetworks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final current = ref.watch(selectedBaseMapProvider).value;
    final highlight = ref.watch(highlightedNetworkProvider);

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: theme.textTheme.titleSmall),
    );

    return Material(
      elevation: 6,
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title(context.l10n.baseMapTitle),
            _TileRow([
              for (final base in BaseMap.values)
                _Tile(
                  label: base.label(context.l10n),
                  selected: base == current,
                  onTap: () =>
                      ref.read(selectedBaseMapProvider.notifier).select(base),
                  child: CustomPaint(
                    painter: _BaseMapPreviewPainter(base.preview),
                  ),
                ),
            ]),
            if (showNetworks) ...[
              const SizedBox(height: 16),
              title(context.l10n.baseMapHighlight),
              _TileRow([
                for (final network in NetworkHighlight.values)
                  _Tile(
                    label: network.label(context.l10n),
                    selected: network == highlight,
                    // Un appui allume le réseau, un second l'éteint.
                    onTap: () => ref
                        .read(highlightedNetworkProvider.notifier)
                        .toggle(network),
                    child: _MobilityIcon(network.mobility.display),
                  ),
              ]),
              if (ItineraryFamily.of(highlight) case final families
                  when families.isNotEmpty) ...[
                const SizedBox(height: 12),
                _FamilyChips(families),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Les familles du réseau mis en avant : toutes, ou une seule. Elles défilent
/// si elles sont nombreuses, pour que le panneau tienne à l'écran.
class _FamilyChips extends ConsumerWidget {
  const _FamilyChips(this.families);

  final List<ItineraryFamily> families;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(highlightedFamilyProvider);

    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: _TileRow._maxWidth,
        maxHeight: 136,
      ),
      child: SingleChildScrollView(
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final family in [null, ...families])
              ChoiceChip(
                label: Text(
                  family?.label(context.l10n) ?? context.l10n.familyAll,
                ),
                selected: family == current,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onSelected: (_) =>
                    ref.read(highlightedFamilyProvider.notifier).select(family),
              ),
          ],
        ),
      ),
    );
  }
}

class _TileRow extends StatelessWidget {
  const _TileRow(this.tiles);

  // Trois vignettes par ligne : la largeur d'un téléphone.
  static const _maxWidth = 3 * _Tile._width + 2 * 8;

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: _maxWidth),
    child: Wrap(spacing: 8, runSpacing: 8, children: tiles),
  );
}

/// Une vignette du panneau : un carré illustré, et son nom dessous. Choisie,
/// elle prend le contour et la couleur de l'accent.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  static const _width = 72.0;
  static const _side = 60.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: selected ? scheme.primary : scheme.onSurfaceVariant,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: _width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 2),
            Container(
              width: _side,
              height: _side,
              clipBehavior: Clip.antiAlias,
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: child,
            ),
            const SizedBox(height: 4),
            Text(label, style: text, textAlign: TextAlign.center, maxLines: 2),
          ],
        ),
      ),
    );
  }
}

/// L'icône d'une mobilité, sur un fond teinté de sa couleur : celle de son
/// réseau sur la carte.
class _MobilityIcon extends StatelessWidget {
  const _MobilityIcon(this.mobility);

  final MobilityTypeStyle mobility;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: mobility.color.withValues(alpha: 0.15),
    child: Icon(mobility.icon, color: mobility.color, size: 28),
  );
}

/// La pastille du réseau mis en avant, dans un coin du bouton.
class _Badge extends StatelessWidget {
  const _Badge(this.mobility);

  final MobilityTypeStyle mobility;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: mobility.color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 1.5),
    ),
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: Icon(mobility.icon, color: Colors.white, size: 12),
    ),
  );
}

/// Un morceau de carte imaginaire dans les couleurs d'un fond : un parc, une
/// rivière, quelques rues et une route principale.
class _BaseMapPreviewPainter extends CustomPainter {
  const _BaseMapPreviewPainter(this.colors);

  final BaseMapPreview colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas.drawRect(Offset.zero & size, fill(colors.background));

    // Un parc en haut à gauche.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.08, w * 0.42, h * 0.34),
        Radius.circular(w * 0.08),
      ),
      fill(colors.park),
    );

    // Une rivière qui traverse le bas à droite.
    final river = Path()
      ..moveTo(w * 0.45, h)
      ..quadraticBezierTo(w * 0.62, h * 0.55, w, h * 0.42)
      ..lineTo(w, h * 0.68)
      ..quadraticBezierTo(w * 0.78, h * 0.74, w * 0.72, h)
      ..close();
    canvas.drawPath(river, fill(colors.water));

    // Des rues en quadrillage.
    final minor = line(colors.minorRoad, w * 0.035);
    for (final x in [0.3, 0.68]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), minor);
    }
    for (final y in [0.55, 0.82]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), minor);
    }

    // Une route principale, en travers.
    final major = Path()
      ..moveTo(0, h * 0.3)
      ..quadraticBezierTo(w * 0.5, h * 0.42, w, h * 0.12);
    canvas.drawPath(major, line(colors.majorRoad, w * 0.08));
  }

  @override
  bool shouldRepaint(_BaseMapPreviewPainter old) => old.colors != colors;
}
