import 'package:trip_application/trip_application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/data/trip/route/data/gps_layer_repository.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/route_cursor.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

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
        context.l10n.gpsRecordFailed(context.l10n.failure(failure)),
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
        _tell(
          context,
          context.l10n.gpsConfrontFailed(context.l10n.failure(failure)),
        ),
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
        _error = context.l10n.failure(failure);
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
      title: Text(context.l10n.gpsTrackTitle),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(context.l10n.gpsTrackKept),
              if (!_c.itinerary)
                Text(context.l10n.gpsNoItinerary)
              else ...[
                Text(
                  reached == null
                      ? context.l10n.gpsNotFollowing
                      : context.l10n.gpsFollowing,
                ),
                if (_c.detours.isEmpty)
                  Text(context.l10n.gpsNoDetour)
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
          child: Text(context.l10n.commonClose),
        ),
        if (reached != null)
          FilledButton.icon(
            icon: const Icon(Icons.trending_flat),
            label: Text(context.l10n.gpsAdvanceRoute),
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
      title: Text(context.l10n.gpsDetour(index + 1)),
      subtitle: Text(
        detour.end == null
            ? context.l10n.gpsDetourOpen
            : context.l10n.gpsDetourRejoins(
                context.l10n.kilometers(km / 1000),
              ),
      ),
      trailing: onAdopt == null
          ? null
          : TextButton(onPressed: onAdopt, child: Text(context.l10n.gpsAdopt)),
    );
  }
}
