import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/trip/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/screens/shared/waypoint/waypoint_kind_display.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/pin/pin_attachment.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/menus/map_point_menu.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le menu d'un pin touché, au-dessus de lui : son titre, sa description, de
/// quoi les modifier avec sa nature, et de quoi le supprimer — après
/// confirmation.
@Dependencies([modeSelection, ModeMachine])
class PinPopup extends ConsumerWidget {
  const PinPopup({
    super.key,
    required this.pin,
    required this.remove,
    required this.deselect,
  });

  final MapPin pin;

  /// Supprime le pin, une fois confirmé.
  final Transition remove;

  /// Ferme le menu : le pin devenu étape n'est plus là.
  final Transition deselect;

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
      title: _title(context.l10n, fields),
      description: _description(context.l10n, fields),
      actions: [
        MapMenuAction(
          icon: Icons.add_road,
          label: context.l10n.pinAttachToRoute,
          onTap: () {
            ref.applyTransition(deselect);
            pinToWaypoint(ref, context, pin.tripId, pin.id);
          },
        ),
        MapMenuAction(
          icon: Icons.edit_outlined,
          label: context.l10n.commonEdit,
          onTap: () => _edit(context, ref, fields),
        ),
        MapMenuAction(
          icon: Icons.delete_outline,
          label: context.l10n.pinDelete,
          onTap: () => _confirmDelete(context, ref),
        ),
      ],
    );
  }

  static String? _category(AppLocalizations l10n, PinFields fields) =>
      PoiCategory.fromKey(fields.poi?.category ?? '')?.label(l10n);

  /// Son titre ; à défaut, le nom de l'aménité où il est posé, ou ce qu'elle
  /// est.
  static String _title(AppLocalizations l10n, PinFields fields) {
    if (fields.title.isNotEmpty) return fields.title;
    return fields.poi?.name ?? _category(l10n, fields) ?? l10n.pinUntitled;
  }

  /// L'aménité où il est posé, sans redire ce que le titre montre déjà.
  static String? _poi(AppLocalizations l10n, PinFields fields) {
    final parts = [
      ?_category(l10n, fields),
      ?fields.poi?.name,
    ].where((part) => part != _title(l10n, fields));
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// L'aménité liée, sa description, et s'il est posé sur un calque, ce que ça
  /// lui promet.
  static String? _description(AppLocalizations l10n, PinFields fields) {
    final lines = [
      ?_poi(l10n, fields),
      if (fields.description.isNotEmpty) fields.description,
      if (fields.layer != null)
        l10n.pinOnLayer,
    ];
    return lines.isEmpty ? null : lines.join('\n\n');
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    PinFields fields,
  ) async {
    final edited = await showDialog<_PinEdit>(
      context: context,
      builder: (_) => _PinEditDialog(fields),
    );
    if (edited == null) return;
    final result = await ref
        .read(pinStoreProvider(pin.tripId).notifier)
        .editPin(
          pin.id,
          title: edited.title,
          description: edited.description,
          kind: edited.kind,
        );
    result.fold((_) {}, (after) {
      ref.read(tripHistoryProvider(pin.tripId).notifier).recordPinText(
        pin.id,
        (title: fields.title, description: fields.description, kind: fields.kind),
        (title: after.title, description: after.description, kind: after.kind),
      );
    });
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.pinDeleteTitle),
        content: Text(context.l10n.pinDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) ref.applyTransition(remove);
  }
}

typedef _PinEdit = ({String title, String description, WaypointKind? kind});

/// Le titre, la description et la nature d'un pin, à modifier.
class _PinEditDialog extends StatefulWidget {
  const _PinEditDialog(this.fields);

  final PinFields fields;

  @override
  State<_PinEditDialog> createState() => _PinEditDialogState();
}

class _PinEditDialogState extends State<_PinEditDialog> {
  late final _title = TextEditingController(text: widget.fields.title);
  late final _description = TextEditingController(
    text: widget.fields.description,
  );
  late WaypointKind? _kind = widget.fields.kind;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.pinEditTitle),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.contentTitleHint,
              hintText: widget.fields.poi?.name,
            ),
          ),
          TextField(
            controller: _description,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.descriptionLabel,
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final style in WaypointKindStyle.selectable)
                ChoiceChip(
                  avatar: Icon(style.icon, color: style.color, size: 18),
                  label: Text(style.label(context.l10n)),
                  selected: style.kind == _kind,
                  onSelected: (_) => setState(() => _kind = style.kind),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.commonCancel),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop<_PinEdit>((
          title: _title.text.trim(),
          description: _description.text.trim(),
          kind: _kind,
        )),
        child: Text(context.l10n.commonSave),
      ),
    ],
  );
}
