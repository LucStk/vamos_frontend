import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_blocks_view.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_story_view.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_status_button.dart';

/// Le contenu d'un voyage : son statut — et l'aperçu sur la même ligne —,
/// puis ses blocs ordonnés, photos et notes mêlées.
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
    // L'aperçu n'a de sens qu'avec du contenu à jouer, et c'est l'éditeur qui
    // vérifie ainsi l'ordre qu'il a choisi.
    final showsPreview =
        editable &&
        (ref.watch(contentBlocksProvider(container)).value?.isNotEmpty ??
            false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showsStatus || showsPreview) ...[
          // La pastille a la largeur de son texte : une pastille qui tiendrait
          // toute la ligne se lirait comme un bandeau. L'aperçu lui tient
          // compagnie, à l'autre bout de la ligne.
          Row(
            children: [
              if (showsStatus)
                TripStatusButton(trip: trip, editable: editable),
              const Spacer(),
              if (showsPreview) ContentPreviewButton(container: container),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (editable)
          ContentCarouselPicker(
            key: const ValueKey('content_picker'),
            container: container,
            // Il est déjà sur la ligne du statut.
            showsPreview: false,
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
