import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_blocks_view.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_status_button.dart';

/// Le contenu d'un voyage : son statut, puis ses blocs ordonnés, photos et
/// notes mêlées.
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
    // Un lecteur ne voit rien quand le statut n'a pas été dit : pas de
    // pastille, et pas d'espace réservé pour elle.
    final showsStatus = editable || trip.status != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showsStatus) ...[
          // Aligné à gauche, et de la largeur de son texte : une pastille qui
          // tiendrait toute la ligne se lirait comme un bandeau.
          Align(
            alignment: Alignment.centerLeft,
            child: TripStatusButton(trip: trip, editable: editable),
          ),
          const SizedBox(height: 16),
        ],
        if (editable)
          ContentCarouselPicker(
            key: const ValueKey('content_picker'),
            container: container,
          )
        else
          ContentBlocksView(
            key: const ValueKey('content_blocks'),
            container: container,
          ),
      ],
    );
  }
}
