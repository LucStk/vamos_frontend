import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/intro/intro_title.dart';

/// Le ciel en haut de l'image. C'est aussi le fond du splash natif (Android :
/// values/colors.xml, iOS : LaunchScreen.storyboard), pour enchaîner sans
/// rupture.
const introSky = Color(0xFFB7DCEC);

/// L'écran d'accueil, au lancement de l'app : le paysage recule pendant que la
/// silhouette monte au premier plan, le titre entre, puis un fondu mène à
/// [child]. Un toucher l'abrège.
class IntroOverlay extends StatefulWidget {
  const IntroOverlay({super.key, required this.child});

  final Widget child;

  @override
  State<IntroOverlay> createState() => _IntroOverlayState();
}

class _IntroOverlayState extends State<IntroOverlay>
    with SingleTickerProviderStateMixin {
  // Deux calques de même taille : superposés, ils recomposent l'affiche.
  static const _landscape = AssetImage('assets/intro/landscape.webp');
  static const _silhouette = AssetImage('assets/intro/silhouette.webp');

  /// Fin de l'entrée (image et titre), puis début du fondu de sortie.
  static const _entranceEnd = .58;
  static const _fadeStart = .875;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
    // « Supprimer les animations » : tout est posé d'emblée (voir _start),
    // mais l'écran garde sa durée au lieu de passer en un éclair.
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _title = CurvedAnimation(
    parent: _controller,
    curve: const Interval(.3 * _entranceEnd, _entranceEnd),
  );
  late final _landscapeScale = Tween<double>(begin: 1.15, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, _entranceEnd, curve: Curves.easeOutCubic),
    ),
  );
  late final _silhouetteOffset =
      Tween<Offset>(begin: const Offset(0, .7), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(
            0,
            .55 * _entranceEnd,
            curve: Curves.easeOutCubic,
          ),
        ),
      );
  late final _opacity = Tween<double>(begin: 1, end: 0).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(_fadeStart, 1)),
  );

  bool _started = false;
  bool _childMounted = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // L'animation ne part qu'une fois les deux calques décodés.
    Future.wait([
      precacheImage(_landscape, context),
      precacheImage(_silhouette, context),
    ]).whenComplete(_start);
  }

  void _start() {
    if (!mounted) return;
    final still = MediaQuery.disableAnimationsOf(context);
    _controller.forward(from: still ? _entranceEnd : null);
  }

  /// L'app se monte sous l'image une fois le titre posé : le chargement de la
  /// carte ne saccade pas l'animation.
  void _onTick() {
    final childMounted = _controller.value >= _entranceEnd;
    final finished = _controller.isCompleted;
    if (childMounted == _childMounted && finished == _finished) return;
    setState(() {
      _childMounted = childMounted;
      _finished = finished;
    });
  }

  void _skip() {
    if (_controller.value < _fadeStart) _controller.forward(from: _fadeStart);
  }

  @override
  void dispose() {
    _title.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_childMounted) widget.child,
        if (!_finished)
          FadeTransition(
            opacity: _opacity,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _skip,
              child: ColoredBox(
                color: introSky,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ScaleTransition(
                      scale: _landscapeScale,
                      // Le zoom est centré sur l'horizon.
                      alignment: const Alignment(0, -.37),
                      child: const _Layer(_landscape),
                    ),
                    SlideTransition(
                      position: _silhouetteOffset,
                      child: const _Layer(_silhouette),
                    ),
                    SafeArea(
                      child: FractionallySizedBox(
                        alignment: Alignment.topCenter,
                        widthFactor: .88,
                        heightFactor: .28,
                        child: RepaintBoundary(
                          child: IntroTitle(progress: _title),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Un calque de l'image, cadré à l'identique pour tous.
class _Layer extends StatelessWidget {
  const _Layer(this.image);

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Image(
    image: image,
    fit: BoxFit.cover,
    alignment: const Alignment(0, -.5),
    excludeFromSemantics: true,
  );
}
