import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/mobility_appearance.dart';

/// Ouvre la liste des calques du voyage [tripId].
void showLayersSheet(BuildContext context, TripId tripId) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => LayersSheet(tripId: tripId),
    );

/// Les calques du voyage, du plus ancien au plus récent : chacun se montre
/// ou se masque, se supprime, et se fond dans le calque auquel il tient
/// quand il y tient à ses deux bouts.
class LayersSheet extends ConsumerWidget {
  const LayersSheet({super.key, required this.tripId});

  final TripId tripId;

  /// Le nom d'un calque : son titre, ou son rang.
  static String nameOf(StoredSketch plan, List<StoredSketch> all) =>
      plan.title ?? 'Calque ${all.indexOf(plan) + 1}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = [...?ref.watch(storedSketchesProvider(tripId)).value]
      ..sort((a, b) => a.id.value.compareTo(b.id.value));
    final hidden = ref.watch(hiddenLayersProvider(tripId));
    final theme = Theme.of(context);

    void edit(void Function(PlanEditor s) intent) =>
        ref.applyTransition(editingPlan(tripId, intent));

    String? attachment(StoredSketch plan) {
      if (plan.routeNodes.isNotEmpty) return 'Part de la route';
      final edge = plan.edges.firstOrNull;
      final on = edge == null ? null : plan.node(edge.from).on;
      final host = plans.where((p) => p.id == on).firstOrNull;
      return host == null ? null : 'Tient à ${nameOf(host, plans)}';
    }

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Calques', style: theme.textTheme.titleMedium),
          ),
          if (plans.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Text(
                'Aucun calque : tracez au crayon pour en créer un.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final plan in plans)
                  _LayerTile(
                    name: nameOf(plan, plans),
                    subtitle: attachment(plan),
                    mobility: plan.edges.firstOrNull?.mobilities.first.value,
                    visible: !hidden.contains(plan.id),
                    onToggle: () => ref
                        .read(hiddenLayersProvider(tripId).notifier)
                        .toggle(plan.id),
                    onMerge:
                        plans.any(
                          (p) => p.id == plan.mergesInto && p.edges.length == 1,
                        )
                        ? () => edit((s) => s.mergeLayer(plan.id))
                        : null,
                    onDelete: () => edit((s) => s.dropPlan(plan.id)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LayerTile extends StatelessWidget {
  const _LayerTile({
    required this.name,
    required this.subtitle,
    required this.mobility,
    required this.visible,
    required this.onToggle,
    required this.onMerge,
    required this.onDelete,
  });

  final String name;
  final String? subtitle;
  final MobilityType? mobility;
  final bool visible;
  final VoidCallback onToggle;

  /// Null : ce calque ne tient pas à un autre par ses deux bouts.
  final VoidCallback? onMerge;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = mobility == null
        ? Theme.of(context).colorScheme.outline
        : MobilityAppearances.of(mobility!).color;
    return ListTile(
      leading: Icon(Icons.timeline, color: visible ? color : null),
      title: Text(name),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: visible ? 'Masquer' : 'Afficher',
            icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
            onPressed: onToggle,
          ),
          if (onMerge != null)
            IconButton(
              tooltip: 'Fusionner dans le calque auquel il tient',
              icon: const Icon(Icons.merge),
              onPressed: onMerge,
            ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
