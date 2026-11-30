import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_blocks_view.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/waypoint/waypoint.dart';

/// Le contenu d'une étape : ses blocs ordonnés, photos et notes mêlées,
/// plus la bascule « Fin d'étape » qui lui est propre.
class WaypointOverviewViewer extends ConsumerWidget {
  const WaypointOverviewViewer({
    super.key,
    required this.tripId,
    required this.waypoint,
    this.editable = false,
  });

  final WaypointFields waypoint;
  final TripId tripId;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final container = waypointContainer(tripId, waypoint.id);
    if (!editable) {
      return ContentBlocksView(
        key: const ValueKey('content_blocks'),
        container: container,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContentCarouselPicker(
          key: const ValueKey('content_picker'),
          container: container,
        ),
        const SizedBox(height: 20),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text("Fin d'étape"),
          subtitle: const Text(
            'Halte de nuit : la route est découpée en jours',
          ),
          value: waypoint.stay != null,
          onChanged: (on) => _setStay(context, ref, on),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Future<void> _setStay(BuildContext context, WidgetRef ref, bool on) async {
    final editor = ref.read(waypointStoreProvider(tripId).notifier);
    if (on) {
      editor.setStay(waypoint.id, 1);
      return;
    }
    // Les journées de la halte disparaissent avec elle, et leur contenu avec
    // elles. On demande toujours : ce contenu n'est pas chargé ici, et un
    // test sur les seules notes d'autrefois laisserait partir les photos sans
    // un mot.
    if (!await _confirmClearStay(context)) return;
    editor.clearStay(waypoint.id);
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
}


