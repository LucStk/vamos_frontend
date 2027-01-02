import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/sketch_magnet.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/stroke_matcher.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';

/// L'aimant, dans la boîte du crayon : l'allume et l'éteint. Un anneau tourne
/// autour de lui tant qu'il recale un trait.
class MagnetButton extends ConsumerWidget {
  const MagnetButton(this.tripId, {super.key});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (on, working) = ref.watch(
      sketchMagnetProvider(tripId).select((m) => (m.on, m.working.isNotEmpty)),
    );
    final follows =
        matchMobilityOf(ref.watch(sketchMobilityTypeProvider)) != null;
    final active = on && follows;
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          tooltip: !follows
              ? l10n.magnetNoNetwork
              : on
              ? l10n.magnetOn
              : l10n.magnetOff,
          onPressed: follows
              ? ref.read(sketchMagnetProvider(tripId).notifier).toggle
              : null,
          isSelected: active,
          iconSize: 28,
          style: IconButton.styleFrom(
            backgroundColor: active ? scheme.secondaryContainer : null,
            foregroundColor: active ? scheme.onSecondaryContainer : null,
          ),
          icon: const _MagnetIcon(),
        ),
        if (working)
          const IgnorePointer(
            child: SizedBox.square(
              dimension: 42,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          ),
      ],
    );
  }
}

/// Pourquoi le dernier trait est resté tel que dessiné, au-dessus des outils,
/// et de quoi réessayer.
class MagnetNotice extends ConsumerWidget {
  const MagnetNotice(this.tripId, {super.key});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = ref.watch(
      sketchMagnetProvider(tripId).select((m) => m.problem),
    );
    if (problem == null) return const SizedBox.shrink();
    final magnet = ref.read(sketchMagnetProvider(tripId).notifier);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        elevation: 3,
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(switch (problem) {
                  MagnetProblem.noWay => l10n.magnetNoWay,
                  MagnetProblem.offline => l10n.magnetOffline,
                  MagnetProblem.slow => l10n.magnetSlow,
                  MagnetProblem.failed => l10n.magnetFailed,
                }, style: TextStyle(color: scheme.onInverseSurface)),
              ),
              if (problem.canRetry)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.inversePrimary,
                  ),
                  onPressed: magnet.retry,
                  child: Text(l10n.commonRetry),
                ),
              IconButton(
                tooltip: l10n.commonClose,
                color: scheme.onInverseSurface,
                icon: const Icon(Icons.close),
                onPressed: magnet.dismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un aimant en fer à cheval : les icônes Material n'en ont pas.
/// Couleur et taille du thème d'icône, comme une [Icon].
class _MagnetIcon extends StatelessWidget {
  const _MagnetIcon();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SizedBox.square(
      dimension: theme.size ?? 24,
      child: CustomPaint(
        painter: _MagnetPainter(theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

/// Dessiné sur une grille de 24 : l'arc, puis ses deux pôles détachés.
class _MagnetPainter extends CustomPainter {
  const _MagnetPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4;
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        Path()
          ..moveTo(6.2, 8.4)
          ..lineTo(6.2, 13)
          ..arcToPoint(
            const Offset(17.8, 13),
            radius: const Radius.circular(5.8),
            clockwise: false,
          )
          ..lineTo(17.8, 8.4),
        paint,
      )
      ..drawLine(const Offset(6.2, 3.2), const Offset(6.2, 6.8), paint)
      ..drawLine(const Offset(17.8, 3.2), const Offset(17.8, 6.8), paint);
  }

  @override
  bool shouldRepaint(_MagnetPainter old) => old.color != color;
}
