import 'package:map_engine/src/mode_engine/mode_engine.dart';

/// Un point porté au doigt : le curseur, ou un pin. Son menu se retire
/// pendant le geste, et revient au lâcher.
const liftedPointSlot = Slot<bool>('liftedPoint');
