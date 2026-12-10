import 'package:map_engine/map_engine.dart';

/// Un point porté au doigt : le curseur, ou un pin. Son menu se retire
/// pendant le geste, et revient au lâcher.
const liftedPointSlot = Slot<bool>('liftedPoint');
