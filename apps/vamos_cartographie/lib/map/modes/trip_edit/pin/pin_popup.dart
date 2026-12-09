import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/domain_features/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/ui/shared/menus/map_point_menu.dart';

/// Le menu d'un pin touché, au-dessus de lui : son titre, sa description, et
/// de quoi le supprimer — après confirmation.
@Dependencies([modeSelection, ModeMachine])
class PinPopup extends ConsumerWidget {
  const PinPopup({super.key, required this.pin, required this.remove});

  final MapPin pin;

  /// Supprime le pin, une fois confirmé.
  final Transition remove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fields = ref.watch(
      pinStoreProvider(
        pin.tripId,
      ).select((s) => s.pinStore.get(pin.id)?.current),
    );
    // Supprimé entre-temps : plus rien à montrer.
    if (fields == null) return const SizedBox.shrink();

    final camera = ref.watch(mapCameraProvider);
    return MapPointMenu(
      at: camera.latLngToWorldOffset(fields.position),
      title: fields.title.isEmpty ? 'Pin sans titre' : fields.title,
      description: fields.description.isEmpty ? null : fields.description,
      actions: [
        MapMenuAction(
          icon: Icons.delete_outline,
          label: 'Supprimer le pin',
          onTap: () => _confirmDelete(context, ref),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce pin ?'),
        content: const Text('Il disparaîtra du voyage.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) ref.applyTransition(remove);
  }
}
