import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Les onglets superposés, dont seul [currentIndex] se voit.
///
/// Tous se montent avec la carte, sous l'image de l'écran d'accueil (voir
/// `IntroOverlay`), et vivent [_warmUp] comme s'ils étaient affichés : ils
/// chargent leurs données, leur fond de carte et leurs premières vignettes.
/// Ensuite un onglet caché se met en pause — `TickerMode` arrête ses
/// animations, et Riverpod ses abonnements — jusqu'à ce qu'on l'ouvre.
///
/// En changer fond une page dans l'autre, pendant que leur contenu
/// ([TabBody]) glisse un peu du côté où l'on va ; la barre du bas, elle, ne
/// bouge pas. Les pages sont déjà montées : l'animation part tout de suite.
class TabsContainer extends StatefulWidget {
  const TabsContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<TabsContainer> createState() => _TabsContainerState();
}

class _TabsContainerState extends State<TabsContainer>
    with SingleTickerProviderStateMixin {
  static const _slide = 48.0;

  late final _switch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  )..addListener(_onTick);
  late final _eased = CurvedAnimation(
    parent: _switch,
    curve: Curves.easeOutCubic,
  );

  /// L'onglet quitté, qui se voit encore pendant la transition.
  int? _previous;

  /// Le décalage du contenu de chaque onglet.
  late final _offsets = [
    for (final _ in widget.children) ValueNotifier<double>(0),
  ];

  static const _warmUp = Duration(seconds: 10);

  bool _warming = true;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_warmUp, () => setState(() => _warming = false));
  }

  @override
  void didUpdateWidget(TabsContainer old) {
    super.didUpdateWidget(old);
    if (old.currentIndex == widget.currentIndex) return;
    // Un changement pendant un autre : l'onglet d'avant s'efface d'un coup.
    for (final offset in _offsets) {
      offset.value = 0;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _previous = null;
      _switch.value = 1;
      return;
    }
    _previous = old.currentIndex;
    _switch.forward(from: 0);
  }

  void _onTick() {
    final previous = _previous;
    if (previous == null) return;
    if (_switch.isCompleted) {
      _offsets[previous].value = 0;
      _offsets[widget.currentIndex].value = 0;
      setState(() => _previous = null);
      return;
    }
    final direction = widget.currentIndex > previous ? 1 : -1;
    _offsets[widget.currentIndex].value =
        direction * _slide * (1 - _eased.value);
    _offsets[previous].value = -direction * _slide * _eased.value;
  }

  /// Seul l'onglet du dessus change d'opacité : celui du dessous reste plein,
  /// et rien ne se voit au travers des deux.
  Animation<double> _opacityOf(int index) {
    final previous = _previous;
    final current = widget.currentIndex;
    if (previous == null ||
        index != (current > previous ? current : previous)) {
      return kAlwaysCompleteAnimation;
    }
    return index == current ? _eased : ReverseAnimation(_eased);
  }

  @override
  void dispose() {
    _eased.dispose();
    _switch.dispose();
    for (final offset in _offsets) {
      offset.dispose();
    }
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (index, child) in widget.children.indexed)
          _tab(index, child, current: index == widget.currentIndex),
      ],
    );
  }

  Widget _tab(int index, Widget child, {required bool current}) {
    // Hors scène, un onglet est encore mis en page : il reste prêt.
    return Offstage(
      offstage: !current && index != _previous,
      child: IgnorePointer(
        ignoring: !current,
        // Un onglet quitté perd le focus, donc le clavier.
        child: ExcludeFocus(
          excluding: !current,
          child: TickerMode(
            enabled: _warming || current,
            child: FadeTransition(
              opacity: _opacityOf(index),
              child: _TabOffset(offset: _offsets[index], child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabOffset extends InheritedWidget {
  const _TabOffset({required this.offset, required super.child});

  final ValueListenable<double> offset;

  @override
  bool updateShouldNotify(_TabOffset old) => offset != old.offset;
}

/// Ce qui glisse dans un onglet quand on en change : tout, sauf la barre du
/// bas. Immobile hors d'un [TabsContainer].
class TabBody extends StatelessWidget {
  const TabBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final offset = context
        .dependOnInheritedWidgetOfExactType<_TabOffset>()
        ?.offset;
    if (offset == null) return child;
    return ValueListenableBuilder(
      valueListenable: offset,
      builder: (_, dx, child) =>
          Transform.translate(offset: Offset(dx, 0), child: child),
      // Sa propre couche : glisser ne repeint pas la page.
      child: RepaintBoundary(child: child),
    );
  }
}
