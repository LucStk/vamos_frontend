import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/waypoint/waypoint.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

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
      title: Text(context.l10n.stayRemoveTitle),
      content: Text(context.l10n.stayRemoveMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(context.l10n.commonRemove),
        ),
      ],
    ),
  );
  return confirmed == true;
}
