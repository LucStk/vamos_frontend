import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Dit à [onHeight] la hauteur de [child], à la première mise en page puis à
/// chaque changement. Après l'image en cours : l'appelant peut se reconstruire.
class HeightReporter extends SingleChildRenderObjectWidget {
  const HeightReporter({
    super.key,
    required this.onHeight,
    required Widget super.child,
  });

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightReporter(onHeight);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHeightReporter).onHeight = onHeight;
}

class _RenderHeightReporter extends RenderProxyBox with _Reports {
  _RenderHeightReporter(this.onHeight);

  @override
  ValueChanged<double> onHeight;

  @override
  void performLayout() {
    super.performLayout();
    report(size.height);
  }
}

/// Comme [HeightReporter], pour un sliver : toute l'étendue de son contenu,
/// même ce qui n'est pas à l'écran.
class SliverExtentReporter extends SingleChildRenderObjectWidget {
  const SliverExtentReporter({
    super.key,
    required this.onExtent,
    required Widget sliver,
  }) : super(child: sliver);

  final ValueChanged<double> onExtent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverExtentReporter(onExtent);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSliverExtentReporter).onHeight = onExtent;
}

class _RenderSliverExtentReporter extends RenderProxySliver with _Reports {
  _RenderSliverExtentReporter(this.onHeight);

  @override
  ValueChanged<double> onHeight;

  @override
  void performLayout() {
    super.performLayout();
    report(geometry!.scrollExtent);
  }
}

mixin _Reports on RenderObject {
  ValueChanged<double> get onHeight;

  double? _reported;

  void report(double height) {
    if (_reported == height) return;
    _reported = height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
  }
}
