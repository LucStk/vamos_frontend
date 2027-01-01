import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Les onglets superposés, dont seul [currentIndex] se voit.
///
/// Tous se montent avec la carte, sous l'image de l'écran d'accueil (voir
/// `IntroOverlay`), et vivent [_warmUp] comme s'ils étaient affichés : ils
/// chargent leurs données, leur fond de carte et leurs premières vignettes.
/// Ensuite un onglet caché se met en pause — `TickerMode` arrête ses
/// animations, et Riverpod ses abonnements — jusqu'à ce qu'on l'ouvre.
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

class _TabsContainerState extends State<TabsContainer> {
  static const _warmUp = Duration(seconds: 10);

  bool _warming = true;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_warmUp, () => setState(() => _warming = false));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // `IndexedStack` retire aussi le focus, donc le clavier, à l'onglet caché.
    return IndexedStack(
      index: widget.currentIndex,
      sizing: StackFit.expand,
      children: [
        for (final (index, child) in widget.children.indexed)
          TickerMode(
            enabled: _warming || index == widget.currentIndex,
            child: child,
          ),
      ],
    );
  }
}
