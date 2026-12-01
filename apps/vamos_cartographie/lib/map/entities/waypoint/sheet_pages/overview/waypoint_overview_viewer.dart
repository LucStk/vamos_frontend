import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_blocks_view.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';
import 'package:trip_application/trip_application.dart';

/// Le contenu d'une étape : ses blocs ordonnés, photos et notes mêlées.
///
/// La fin d'étape, elle, se règle depuis le bouton de catégorie de l'en-tête :
/// c'est là que se décide ce qu'est cette étape.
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
    return editable
        ? ContentCarouselPicker(
            key: const ValueKey('content_picker'),
            container: container,
          )
        : ContentBlocksView(
            key: const ValueKey('content_blocks'),
            container: container,
          );
  }
}
