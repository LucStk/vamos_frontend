import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/map/layers/base_map.dart';

/// Le bouton du fond de carte, à la manière des applications de cartographie :
/// une vignette qui montre un morceau du fond **suivant**, et son nom. Un
/// appui passe à ce fond.
class MapStyleButton extends ConsumerWidget {
  const MapStyleButton({super.key});

  static const _size = 60.0;
  static const _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rien tant que le choix n'est pas lu : on ne saurait pas quoi proposer.
    final current = ref.watch(selectedBaseMapProvider).value;
    if (current == null) return const SizedBox.shrink();

    final proposed = current.next;
    final label = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );

    return Tooltip(
      message: 'Fond de carte : ${proposed.label}',
      child: Material(
        elevation: 3,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: _size,
          height: _size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _BaseMapPreviewPainter(proposed.preview)),
              // Le nom, sur un dégradé sombre : lisible sur les deux fonds.
              Align(
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x99000000)],
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(2, 8, 2, 3),
                      child: Text(
                        proposed.label,
                        style: label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
              // Le cadre, par-dessus la vignette.
              const DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: _radius,
                  border: Border.fromBorderSide(
                    BorderSide(color: Colors.white, width: 2),
                  ),
                ),
              ),
              // L'appui, au-dessus de tout : sur le `Material` du dessous,
              // l'effet d'encre serait caché par la vignette.
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => ref
                      .read(selectedBaseMapProvider.notifier)
                      .select(proposed),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un morceau de carte imaginaire dans les couleurs d'un fond : un parc, une
/// rivière, quelques rues et une route principale.
class _BaseMapPreviewPainter extends CustomPainter {
  const _BaseMapPreviewPainter(this.colors);

  final BaseMapPreview colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas.drawRect(Offset.zero & size, fill(colors.background));

    // Un parc en haut à gauche.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.08, w * 0.42, h * 0.34),
        Radius.circular(w * 0.08),
      ),
      fill(colors.park),
    );

    // Une rivière qui traverse le bas à droite.
    final river = Path()
      ..moveTo(w * 0.45, h)
      ..quadraticBezierTo(w * 0.62, h * 0.55, w, h * 0.42)
      ..lineTo(w, h * 0.68)
      ..quadraticBezierTo(w * 0.78, h * 0.74, w * 0.72, h)
      ..close();
    canvas.drawPath(river, fill(colors.water));

    // Des rues en quadrillage.
    final minor = line(colors.minorRoad, w * 0.035);
    for (final x in [0.3, 0.68]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), minor);
    }
    for (final y in [0.55, 0.82]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), minor);
    }

    // Une route principale, en travers.
    final major = Path()
      ..moveTo(0, h * 0.3)
      ..quadraticBezierTo(w * 0.5, h * 0.42, w, h * 0.12);
    canvas.drawPath(major, line(colors.majorRoad, w * 0.08));
  }

  @override
  bool shouldRepaint(_BaseMapPreviewPainter old) => old.colors != colors;
}
