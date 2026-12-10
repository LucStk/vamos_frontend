// là où ZoomIn est visible (couche qui voit les commandes)
import 'package:map_engine/map_engine.dart';
import 'package:trip_map_modes/src/modes/shared/commands/camera_command.dart';


abstract class AppMode extends Mode {
  const AppMode();

  @override
  Transition onDoubleTap(DoubleTapGesture g) =>
      Transition.run(ZoomIn(g.position.screen));
  @override
  Transition onTap(TapGesture g) => Transition.overlay(g.tapMenu);
  @override
  Transition onDragEnd(DragEndGesture g) => Transition.overlay(g.dragEndMenu);

  Transition get back => Transition.stay();
}
