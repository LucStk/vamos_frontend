import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/intro/intro_title.dart';

/// Le ciel en haut de l'image. C'est aussi le fond du splash natif (Android :
/// values/colors.xml, iOS : LaunchScreen.storyboard), pour enchaîner sans
/// rupture.
const introSky = Color(0xFFB7DCEC);

/// L'écran d'accueil : l'image en plein écran et son titre animé, au lancement
/// de l'app, puis un fondu vers [child]. Un toucher l'abrège.
class IntroOverlay extends StatefulWidget {
  const IntroOverlay({super.key, required this.child});

  final Widget child;

  @override
  State<IntroOverlay> createState() => _IntroOverlayState();
}

class _IntroOverlayState extends State<IntroOverlay>
    with SingleTickerProviderStateMixin {
  static const _image = AssetImage('assets/intro/landscape.webp');

  /// Fin de l'animation du titre, puis début du fondu de sortie.
  static const _titleEnd = .5;
  static const _fadeStart = .86;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
    // « Supprimer les animations » : le titre est posé d'emblée (voir _start),
    // mais l'écran garde sa durée au lieu de passer en un éclair.
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _title = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, _titleEnd),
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
    // Le titre n'entre qu'une fois l'image décodée.
    precacheImage(_image, context).whenComplete(_start);
  }

  void _start() {
    if (!mounted) return;
    final still = MediaQuery.disableAnimationsOf(context);
    _controller.forward(from: still ? _titleEnd : null);
  }

  /// L'app se monte sous l'image une fois le titre posé : le chargement de la
  /// carte ne saccade pas l'animation.
  void _onTick() {
    final childMounted = _controller.value >= _titleEnd;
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
                    const Image(
                      image: _image,
                      fit: BoxFit.cover,
                      alignment: Alignment(0, -.5),
                      excludeFromSemantics: true,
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
