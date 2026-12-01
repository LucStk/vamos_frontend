import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/waypoint/waypoint.dart';

/// Fait de l'étape une halte de nuit, ou lui retire ce rôle.
///
/// Retirer demande confirmation, et toujours : les journées de la halte
/// disparaissent avec elle, et leur contenu n'est pas chargé ici — un test
/// sur les seules notes d'autrefois laisserait partir les photos sans un mot.
Future<void> setWaypointStay(
  BuildContext context,
  WidgetRef ref, {
  required TripId tripId,
  required WaypointId waypointId,
  required bool on,
}) async {
  final editor = ref.read(waypointStoreProvider(tripId).notifier);
  if (on) {
    editor.setStay(waypointId, 1);
    return;
  }
  if (!await _confirmClearStay(context)) return;
  editor.clearStay(waypointId);
}

Future<bool> _confirmClearStay(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text("Retirer la fin d'étape ?"),
      content: const Text(
        'Les journées de cette halte disparaissent, et avec elles les '
        'photos et les notes qu’elles contiennent. Les contenus des '
        'morceaux, eux, rejoignent la journée suivante.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Retirer'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
