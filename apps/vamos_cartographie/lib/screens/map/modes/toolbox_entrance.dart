import 'package:material_ui/material_ui.dart';

/// L'entrée et la sortie de l'UI d'un mode, quand on passe de la boîte à
/// outils de l'édition ([toolbox]) au reste, ou l'inverse.
///
/// La boîte à outils glisse depuis le bord droit de l'écran en entrant, et y
/// repart en sortant : elle lit où elle en est avec [ToolboxEntrance.of].
/// Toute autre UI paraît d'un coup, et disparaît de même dès qu'on la quitte.
class ToolboxEntrance extends StatefulWidget {
  const ToolboxEntrance({
    super.key,
    required this.animation,
    required this.toolbox,
    required this.child,
  });

  static const duration = Duration(milliseconds: 280);

  /// De 0 (hors de l'écran) à 1 (en place) ; elle repart vers 0 en sortant.
  final Animation<double> animation;

  /// [child] est la boîte à outils.
  final bool toolbox;
  final Widget child;

  /// Où en est la boîte à outils, ou null hors d'une entrée.
  static ToolboxMotion? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Scope>()?.motion;

  @override
  State<ToolboxEntrance> createState() => _ToolboxEntranceState();
}

/// Où en est la boîte à outils : [animation] la fait glisser, et elle s'en
/// va ([leaving]) : seul ce qui glisse reste à l'écran, sans se toucher.
final class ToolboxMotion {
  const ToolboxMotion(this.animation, {required this.leaving});

  final Animation<double> animation;
  final bool leaving;

  /// [child] glissé depuis le bord droit, de toute sa largeur.
  Widget slide(Widget child) => SlideTransition(
    position: animation.drive(
      Tween(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
    ),
    child: IgnorePointer(ignoring: leaving, child: child),
  );
}

class _ToolboxEntranceState extends State<ToolboxEntrance> {
  late bool _leaving = _isLeaving(widget.animation.status);

  static bool _isLeaving(AnimationStatus s) =>
      s == AnimationStatus.reverse || s == AnimationStatus.dismissed;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(ToolboxEntrance old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      old.animation.removeStatusListener(_onStatus);
      widget.animation.addStatusListener(_onStatus);
      _onStatus(widget.animation.status);
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    final leaving = _isLeaving(status);
    if (leaving != _leaving) setState(() => _leaving = leaving);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.toolbox) {
      return _leaving ? const SizedBox.shrink() : widget.child;
    }
    return _Scope(
      motion: ToolboxMotion(widget.animation, leaving: _leaving),
      child: widget.child,
    );
  }
}

class _Scope extends InheritedWidget {
  const _Scope({required this.motion, required super.child});

  final ToolboxMotion motion;

  @override
  bool updateShouldNotify(_Scope old) =>
      old.motion.leaving != motion.leaving ||
      old.motion.animation != motion.animation;
}
