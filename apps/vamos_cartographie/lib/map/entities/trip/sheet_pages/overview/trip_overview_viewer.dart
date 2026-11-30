import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_blocks_view.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:vamos_cartographie/domain_features/stored_file/presentation/carousel_picker.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/ui_kit/inputs/inline_editable_text.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

/// Page dépliée "Aperçu". TODO: y déplacer le contenu de ton
/// trip_viewer_content.dart actuel (description + galerie complète).
class TripOverviewViewer extends ConsumerWidget {
  const TripOverviewViewer({
    super.key,
    required this.trip,
    this.editable = false,
  });

  final Trip trip;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // En lecture, le contenu vient des blocs ordonnés : images et notes
    // mêlées dans l'ordre choisi par l'éditeur, sans sections séparées.
    // L'édition passe encore par l'ancien chemin (les photos d'un côté, la
    // description de l'autre), le temps que les mutations de blocs soient
    // branchées.
    if (!editable) {
      return ContentBlocksView(
        key: const ValueKey('content_blocks'),
        container: tripContainer(trip.id),
      );
    }

    final theme = Theme.of(context);
    final description = trip.description.trim();

    return Column(
      key: const ValueKey('full_content'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle('Photos', theme: theme),
        const SizedBox(height: 8),

        ImageCarouselPicker(id: trip.id, ownerType: TargetType.trip),

        const SizedBox(height: 20),
        _SectionTitle('Description', theme: theme),
        const SizedBox(height: 8),

        InlineEditableText(
          text: description.isEmpty ? '' : description,
          canEdit: true,
          multiline: true,
          maxLength: 1000,
          expand: true,
          placeholder: 'Ajoutez une description…',
          style: theme.textTheme.prose,
          onSave: (value) async {
            ref
                .read(tripStoreProvider.notifier)
                .updateTrip(trip.copyWith(description: value));
            return null;
          },
        ),

        const SizedBox(height: 8),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label, {required this.theme});

  final String label;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      label,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

