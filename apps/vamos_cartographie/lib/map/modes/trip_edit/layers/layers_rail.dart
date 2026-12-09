import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/mobility_appearance.dart';

/// Les calques du voyage, dans une barre verticale au milieu à gauche de la
/// carte, du plus ancien en haut au plus récent en bas.
///
/// Chaque calque est une pastille. La toucher la déplie vers la droite : son
/// nom, ce à quoi il tient, et de quoi le masquer, le fondre ou le
/// supprimer. La toucher de nouveau la replie.
class LayersRail extends ConsumerStatefulWidget {
  const LayersRail({super.key, required this.tripId});

  final TripId tripId;

  /// Le nom d'un calque : son titre, ou son rang.
  static String nameOf(StoredSketch plan, List<StoredSketch> all) =>
      plan.title ?? 'Calque ${all.indexOf(plan) + 1}';

  @override
  ConsumerState<LayersRail> createState() => _LayersRailState();
}

class _LayersRailState extends ConsumerState<LayersRail> {
  /// Le calque déplié, s'il y en a un.
  Id<StoredSketch>? _open;

  TripId get _tripId => widget.tripId;

  void _edit(void Function(PlanEditor s) intent) =>
      ref.applyTransition(editingPlan(_tripId, intent));

  @override
  Widget build(BuildContext context) {
    final plans = [...?ref.watch(storedSketchesProvider(_tripId)).value]
      ..sort((a, b) => a.id.value.compareTo(b.id.value));
    final hidden = ref.watch(hiddenLayersProvider(_tripId));
    final scheme = Theme.of(context).colorScheme;

    String attachment(StoredSketch plan) {
      if (plan.routeNodes.isNotEmpty) return 'Part de la route';
      final edge = plan.edges.firstOrNull;
      final on = edge == null ? null : plan.node(edge.from).on;
      final host = plans.where((p) => p.id == on).firstOrNull;
      return host == null
          ? 'Ne tient à rien'
          : 'Tient à ${LayersRail.nameOf(host, plans)}';
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          child: Material(
            elevation: 4,
            color: scheme.surface,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: plans.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: Tooltip(
                      message:
                          'Aucun calque : tracez au crayon pour en '
                          'créer un.',
                      child: Icon(Icons.layers_clear, color: scheme.outline),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: IntrinsicWidth(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, plan) in plans.indexed)
                            _LayerEntry(
                              rank: i + 1,
                              name: LayersRail.nameOf(plan, plans),
                              attachment: attachment(plan),
                              mobility: plan
                                  .edges
                                  .firstOrNull
                                  ?.mobilities
                                  .first
                                  .value,
                              open: _open == plan.id,
                              visible: !hidden.contains(plan.id),
                              onTap: () => setState(
                                () => _open = _open == plan.id ? null : plan.id,
                              ),
                              onToggle: () => ref
                                  .read(hiddenLayersProvider(_tripId).notifier)
                                  .toggle(plan.id),
                              onMerge:
                                  plans.any(
                                    (p) =>
                                        p.id == plan.mergesInto &&
                                        p.edges.length == 1,
                                  )
                                  ? () => _edit((s) => s.mergeLayer(plan.id))
                                  : null,
                              onDelete: () => _edit((s) => s.dropPlan(plan.id)),
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Un calque de la barre : sa pastille, et, déplié, ce qu'on en sait.
class _LayerEntry extends StatelessWidget {
  const _LayerEntry({
    required this.rank,
    required this.name,
    required this.attachment,
    required this.mobility,
    required this.open,
    required this.visible,
    required this.onTap,
    required this.onToggle,
    required this.onMerge,
    required this.onDelete,
  });

  final int rank;
  final String name;
  final String attachment;
  final MobilityType? mobility;
  final bool open;
  final bool visible;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  /// Null : ce calque ne tient pas au même calque par ses deux bouts.
  final VoidCallback? onMerge;
  final VoidCallback onDelete;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = mobility == null
        ? scheme.outline
        : MobilityAppearances.of(mobility).color;

    return AnimatedContainer(
      duration: _duration,
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: open
            ? scheme.secondaryContainer.withValues(alpha: 0.6)
            : scheme.secondaryContainer.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(22),
      ),
      child: AnimatedSize(
        duration: _duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: name,
              child: InkResponse(
                onTap: onTap,
                radius: 24,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: visible
                        ? color
                        : color.withValues(alpha: 0.25),
                    foregroundColor: Colors.white,
                    child: Text(
                      '$rank',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (open) ...[
              const SizedBox(width: 6),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.labelLarge),
                  Text(attachment, style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(width: 4),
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
          ],
        ),
      ),
    );
  }
}
