import 'package:trip_application/trip_application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/route/data/gps_layer_repository.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/route_cursor.dart';

/// La trace [points] devient un calque géolocalisé, puis sa confrontation à
/// l'itinéraire suivi s'ouvre. Rend vrai si le calque a été enregistré.
Future<bool> recordGpsLayer(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  List<LatLng> points,
) async {
  final result = await ref
      .read(gpsLayerRepositoryProvider)
      .record(tripId, points);
  if (!context.mounted) return result.isRight();
  return result.fold(
    (failure) {
      _tell(
        context,
        "La trace n'a pas pu être enregistrée : ${failure.message}",
      );
      return false;
    },
    (confrontation) {
      layersChangedOnServer(ref, tripId);
      _show(context, tripId, confrontation);
      return true;
    },
  );
}

/// Confronte le calque [layerId], une trace GPS, à l'itinéraire suivi.
Future<void> confrontGpsLayer(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  String layerId,
) async {
  final result = await ref
      .read(gpsLayerRepositoryProvider)
      .confront(tripId, layerId);
  if (!context.mounted) return;
  result.fold(
    (failure) =>
        _tell(context, 'Confrontation impossible : ${failure.message}'),
    (confrontation) => _show(context, tripId, confrontation),
  );
}

void _tell(BuildContext context, String message) => ScaffoldMessenger.maybeOf(
  context,
)?.showSnackBar(SnackBar(content: Text(message)));

void _show(BuildContext context, TripId tripId, GpsConfrontation c) =>
    showDialog<void>(
      context: context,
      builder: (_) => _ConfrontationDialog(tripId: tripId, initial: c),
    );

/// Ce que la trace dit de l'itinéraire : jusqu'où elle l'a suivi, et où elle
/// s'en est écartée. De quoi avancer la route, et faire entrer un écart dans
/// l'itinéraire.
class _ConfrontationDialog extends ConsumerStatefulWidget {
  const _ConfrontationDialog({required this.tripId, required this.initial});

  final TripId tripId;
  final GpsConfrontation initial;

  @override
  ConsumerState<_ConfrontationDialog> createState() => _State();
}

class _State extends ConsumerState<_ConfrontationDialog> {
  late GpsConfrontation _c = widget.initial;
  bool _busy = false;
  String? _error;

  Future<void> _adopt(int index) async {
    setState(() => _busy = true);
    final result = await ref
        .read(gpsLayerRepositoryProvider)
        .adopt(widget.tripId, _c.layerId, index);
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _busy = false;
        _error = failure.message;
      }),
      (next) {
        layersChangedOnServer(ref, widget.tripId);
        setState(() {
          _busy = false;
          _error = null;
          _c = next;
        });
      },
    );
  }

  void _advance(LatLng target) {
    // Le contexte du dialogue s'en va : on garde celui de la carte.
    final mapContext = Navigator.of(context).context;
    Navigator.of(context).pop();
    moveRouteEndTo(ref, mapContext, widget.tripId, target, forward: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reached = _c.reached;
    return AlertDialog(
      title: const Text('Trace GPS'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const Text('La trace est gardée en calque géolocalisé.'),
              if (!_c.itinerary)
                const Text(
                  "Le voyage ne suit pas d'itinéraire : rien à confronter. "
                  'Suivez un calque composé pour que la trace le valide.',
                )
              else ...[
                Text(
                  reached == null
                      ? "La trace ne suit l'itinéraire nulle part en avant "
                            'de la route.'
                      : "La trace suit l'itinéraire en avant de la route : "
                            "elle peut avancer jusqu'au dernier point suivi.",
                ),
                if (_c.detours.isEmpty)
                  const Text("Aucun écart avec l'itinéraire.")
                else
                  for (final (i, d) in _c.detours.indexed)
                    _DetourTile(
                      index: i,
                      detour: d,
                      onAdopt: _busy || d.end == null ? null : () => _adopt(i),
                    ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fermer'),
        ),
        if (reached != null)
          FilledButton.icon(
            icon: const Icon(Icons.trending_flat),
            label: const Text('Avancer la route'),
            onPressed: _busy ? null : () => _advance(reached),
          ),
      ],
    );
  }
}

class _DetourTile extends StatelessWidget {
  const _DetourTile({
    required this.index,
    required this.detour,
    required this.onAdopt,
  });

  final int index;
  final GpsDetour detour;
  final VoidCallback? onAdopt;

  @override
  Widget build(BuildContext context) {
    final km = const Distance().as(
      LengthUnit.Meter,
      detour.points.first,
      detour.points.last,
    );
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.alt_route),
      title: Text('Écart ${index + 1}'),
      subtitle: Text(
        detour.end == null
            ? "La trace quitte l'itinéraire et ne le rejoint pas."
            : "Quitte l'itinéraire puis le rejoint "
                  "${(km / 1000).toStringAsFixed(1)} km plus loin, à vol d'oiseau.",
      ),
      trailing: onAdopt == null
          ? null
          : TextButton(onPressed: onAdopt, child: const Text('Adopter')),
    );
  }
}
