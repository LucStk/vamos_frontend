// features/map/presentation/widgets/map_gesture_bridge.dart
import 'package:flutter/gestures.dart' hide PointerEvent;
import 'package:flutter/widgets.dart' hide PointerEvent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/map_gesture_handler.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/press_feedback.dart';
import 'package:vamos_cartographie/screens/map/rendering/map_canvas_view.dart';

/// Les pointeurs de Flutter vers le moteur de gestes, et, par-dessus la
/// carte, le repère de l'appui en cours quand le mode fait quelque chose
/// d'un appui long ([PressFeedback]).
class MapGestureBridge extends ConsumerStatefulWidget {
  const MapGestureBridge({super.key});

  @override
  ConsumerState<MapGestureBridge> createState() => _MapGestureBridgeState();
}

class _MapGestureBridgeState extends ConsumerState<MapGestureBridge>
    with SingleTickerProviderStateMixin {
  /// La durée du `LongPressTimer` du moteur : l'anneau est plein juste quand
  /// l'appui long part.
  static const _hold = Duration(milliseconds: 500);

  /// Au-delà, le doigt glisse et ce n'est plus un appui : même seuil que le
  /// résolveur de gestes, pour que le repère s'efface quand lui abandonne.
  static const _slop = MapGestureHandler.dragStartThreshold;

  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: _hold,
  )..addStatusListener((s) {
    // L'appui long est parti : le curseur prend la place du repère. On ne
    // touche pas au contrôleur ici (`forward(from: 0)` le remet à zéro au
    // prochain appui) : le modifier pendant qu'il notifie le relancerait.
    if (s == AnimationStatus.completed && _at != null) {
      setState(() => _at = null);
    }
  });

  /// Où le doigt est posé, tant qu'un appui long reste possible.
  Offset? _at;

  MapGestureHandlerNotifier get _handler =>
      ref.read(mapGestureHandlerProvider.notifier);

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _clear() {
    if (_at == null) return;
    _press.stop();
    setState(() => _at = null);
  }

  void _down(PointerDownEvent e) {
    _handler.onPointerDown(e);
    // Le clic droit agit tout de suite : rien à attendre, donc rien à
    // montrer. Et rien non plus si le mode ne fait rien d'un appui tenu.
    final secondary = (e.buttons & kSecondaryMouseButton) != 0;
    if (secondary || !ref.read(mapModeProvider).actsOnLongPress) return;
    setState(() => _at = e.localPosition);
    _press.forward(from: 0);
  }

  void _move(PointerMoveEvent e) {
    final from = _at;
    if (from != null && (e.localPosition - from).distance > _slop) _clear();
    _handler.onPointerMove(e);
  }

  void _up(PointerUpEvent e) {
    _clear();
    _handler.onPointerUp(e);
  }

  void _cancel(PointerCancelEvent e) {
    _clear();
    _handler.onPointerCancel(e);
  }

  @override
  Widget build(BuildContext context) {
    final at = _at;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _cancel,
      child: Stack(
        fit: StackFit.expand,
        children: [
          MapCanvas(),
          if (at != null) PressFeedback(at: at, progress: _press),
        ],
      ),
    );
  }
}
