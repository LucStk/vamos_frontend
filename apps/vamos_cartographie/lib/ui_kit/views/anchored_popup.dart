import 'dart:math' as math;
import 'dart:ui' show FlutterView;

import 'package:material_ui/material_ui.dart';

/// Pose un pop-up près de ce qu'il désigne, **toujours entier dans l'écran**.
///
/// La règle de l'application : tout pop-up placé à la main (menu sur la carte,
/// panneau déplié d'un bouton…) passe par ici. Les menus et dialogs de Material
/// (`showMenu`, `PopupMenuButton`, `MenuAnchor`, `showDialog`) se bornent déjà
/// seuls.
///
/// Il se met au-dessus de l'ancre (ou dessous, voir [below]), de l'autre côté
/// faute de place, puis se décale pour ne dépasser d'aucun bord. Plus grand que
/// l'écran, il est réduit : à [child] de défiler ou de passer à la ligne.
///
/// À placer là où il couvre tout l'écran : un `Stack` étendu, ou un overlay. Il
/// ne retient que les appuis sur [child].
class AnchoredPopup extends StatelessWidget {
  const AnchoredPopup({
    super.key,
    required this.anchor,
    required this.child,
    this.below = false,
    this.alignment = 0,
    this.gap = 8,
  });

  /// Ancré au bouton d'un `OverlayPortal.overlayChildLayoutBuilder`.
  AnchoredPopup.overlay(
    OverlayChildLayoutInfo info, {
    super.key,
    required this.child,
    this.below = false,
    this.alignment = 0,
    this.gap = 8,
  }) : anchor = MatrixUtils.transformRect(
         info.childPaintTransform,
         Offset.zero & info.childSize,
       );

  /// Ce que le pop-up désigne, et ne recouvre pas tant qu'il y a la place.
  final Rect anchor;

  /// Sous l'ancre de préférence, plutôt qu'au-dessus.
  final bool below;

  /// -1 : bords gauches alignés ; 0 : centré ; 1 : bords droits alignés.
  final double alignment;

  /// Écart avec l'ancre.
  final double gap;

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
    delegate: _InScreen(
      anchor: anchor,
      below: below,
      alignment: alignment,
      gap: gap,
      view: View.of(context),
    ),
    child: child,
  );
}

class _InScreen extends SingleChildLayoutDelegate {
  const _InScreen({
    required this.anchor,
    required this.below,
    required this.alignment,
    required this.gap,
    required this.view,
  });

  final Rect anchor;
  final bool below;
  final double alignment;
  final double gap;

  /// Pour l'encoche et les barres du système. Le `MediaQuery` ne les dit plus
  /// sous un `SafeArea`, d'où s'ouvrent la plupart des overlays.
  final FlutterView view;

  /// Écart minimal avec le bord de l'écran.
  static const _margin = 8.0;

  EdgeInsets get _insets =>
      EdgeInsets.fromViewPadding(view.padding, view.devicePixelRatio) +
      const EdgeInsets.all(_margin);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(_insets);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final area = _insets.deflateRect(Offset.zero & size);

    final above = anchor.top - gap - childSize.height;
    final under = anchor.bottom + gap;
    final fitsAbove = above >= area.top;
    final fitsUnder = under + childSize.height <= area.bottom;
    final goesUnder = below ? fitsUnder || !fitsAbove : !fitsAbove && fitsUnder;

    final free = anchor.width - childSize.width;
    return Offset(
      _clamp(
        anchor.left + free * (alignment + 1) / 2,
        area.left,
        area.right - childSize.width,
      ),
      _clamp(
        goesUnder ? under : above,
        area.top,
        area.bottom - childSize.height,
      ),
    );
  }

  /// Sans l'exigence `min <= max` de `num.clamp`, qu'une fenêtre minuscule
  /// ne tient pas.
  static double _clamp(double value, double min, double max) =>
      math.max(min, math.min(value, max));

  @override
  bool shouldRelayout(_InScreen old) =>
      old.anchor != anchor ||
      old.below != below ||
      old.alignment != alignment ||
      old.gap != gap ||
      old.view != view;
}
