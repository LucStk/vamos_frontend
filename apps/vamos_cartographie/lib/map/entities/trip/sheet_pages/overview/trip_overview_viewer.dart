import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_blocks_view.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';

/// Le contenu d'un voyage : ses blocs ordonnés, photos et notes mêlées. Son
/// statut, lui, est au bout de la ligne du titre.
///
/// L'ordre porte à lui seul ce qui était deux champs : la première photo est
/// la couverture, la première note la description. Le propriétaire le compose
/// dans un carrousel réordonnable, le lecteur le parcourt à la suite.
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
    final container = tripContainer(trip.id);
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
