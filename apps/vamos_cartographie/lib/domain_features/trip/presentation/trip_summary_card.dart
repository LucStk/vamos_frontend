import 'dart:math' as math;

import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/domain.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_story_view.dart';
import 'package:vamos_cartographie/domain_features/stored_file/injection/injection.dart';
import 'package:vamos_cartographie/domain_features/stored_file/presentation/thumbnail_view.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/mobility_type_display.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_favorite_button.dart';
import 'package:vamos_cartographie/domain_features/user_profile/user_profile.dart';
import 'package:vamos_cartographie/map/objects/trip/style/trip_palette.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';

/// La carte résumé d'un voyage choisi par le serveur à une échelle.
///
/// Elle porte le titre, l'auteur, un aperçu des photos, le nombre de jours, la
/// mobilité principale et les kilomètres. Son contour reprend la couleur de son
/// tracé (`tripColor`) : c'est ce qui la relie au terrain.
///
/// Sans fond ni ombre : elle est posée sur un panneau translucide (l'Explorer)
/// ou sur le fond de l'écran (l'Atlas), et seul son contour la marque.
///
/// Titre, auteur et photos viennent des stores, remplis à la réception des
/// voyages : la carte ne charge rien.
class TripSummaryCard extends ConsumerWidget {
  const TripSummaryCard({
    super.key,
    required this.trip,
    required this.onTap,
    this.badge,
  });

  final VisibleTrip trip;

  /// Appui sur la carte : on entre dans le voyage, sa fiche ouverte.
  final VoidCallback onTap;

  /// Numéro de légende, quand la carte est reliée à un tracé numéroté.
  /// L'Atlas le donne — dix couleurs ne suffisent pas à distinguer huit
  /// tracés à coup sûr, le nombre tranche. `null` dans l'Explorer, où la
  /// mise en avant dit déjà quel voyage on lit.
  final int? badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = tripColor(trip.id);

    // Titre, auteur et photos sont arrivés avec la découverte : ils sont dans
    // les stores, donc rien à charger ici.
    final summary = ref.watch(tripProvider(trip.id));
    final owner = ref.watch(
      profileStoreProvider.select(
        (s) => summary == null ? null : s.profileStore.get(summary.ownerId),
      ),
    );
    final images = ref.watch(tripImagesProvider(trip.id));
    final title = summary?.title ?? '';

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      // Sans fond ni ombre : c'est le panneau, translucide, qu'on voit au
      // travers. Seul le contour marque la carte.
      color: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        // Même couleur que le tracé : c'est ce qui relie la carte au terrain.
        side: BorderSide(color: color, width: 3),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badge != null) ...[
                    _Badge(number: badge!, color: color),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title.isEmpty ? 'Voyage sans titre' : title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (owner != null) _Author(owner: owner),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TripFavoriteButton(tripId: trip.id, askVisitorToSignIn: true),
                ],
              ),
              const SizedBox(height: 10),
              // La pile de photos à gauche, les chiffres à sa droite : la
              // carte est étroite, les trois tiennent mieux en colonne.
              Expanded(
                child: Row(
                  children: [
                    _PhotoStack(
                      tripId: trip.id,
                      images: images,
                      count: summary?.imageCount ?? images.length,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _Numbers(trip: trip)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La couverture présente le voyage, posée sur une pile dont les feuilles
/// dépassent derrière : l'appui ouvre sa story, photos et notes dans l'ordre
/// de l'auteur.
class _PhotoStack extends StatelessWidget {
  const _PhotoStack({
    required this.tripId,
    required this.images,
    required this.count,
  });

  final TripId tripId;

  /// La couverture seule : un résumé de découverte ne porte pas le reste du
  /// contenu, que la story demande à l'ouverture.
  final List<StoredFileFields> images;

  /// Toutes les photos du voyage, couverture comprise : c'est elle qu'on
  /// montre, mais la pile et le compte parlent des autres.
  final int count;

  /// Décalage d'une feuille à la suivante.
  static const _offset = 5.0;

  /// Au-delà, la pile ne dit rien de plus et mange la photo.
  static const _maxBehind = 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = [
      for (final image in images)
        if (!image.hasError) image.id,
    ];

    // Carré : la hauteur disponible donne le côté.
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxHeight;
        if (shown.isEmpty) {
          return _Sheet(
            side: side,
            child: Icon(
              Icons.photo_outlined,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          );
        }

        // Le compte vient du serveur, la vignette du store : un compte en
        // retard ne doit pas donner une pile négative.
        final behind = math.max(0, math.min(count - 1, _maxBehind));
        final photo = side - behind * _offset;

        return SizedBox(
          width: side,
          height: side,
          child: GestureDetector(
            onTap: () =>
                showContentStory(context, container: tripContainer(tripId)),
            child: Stack(
              children: [
                // Les feuilles du dessous, de la plus lointaine à la plus
                // proche, puis la photo par-dessus.
                for (var i = behind; i >= 1; i--)
                  Positioned(
                    left: i * _offset,
                    top: i * _offset,
                    child: _Sheet(side: photo),
                  ),
                ThumbnailView(fileId: shown.first, size: photo),
                if (count > 1)
                  Positioned(
                    left: 0,
                    top: 0,
                    width: photo,
                    height: photo,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: _PhotoCount(count: count),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Une feuille de la pile : le dos d'une photo.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.side, this.child});

  final double side;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}

/// Le nombre de photos, posé sur la pile : ce qui dit qu'il y a à voir.
class _PhotoCount extends StatelessWidget {
  const _PhotoCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.photo_library_outlined,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 3),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// L'auteur du voyage : sa photo et son nom, d'un seul bloc, qui mène à son
/// profil.
class _Author extends StatelessWidget {
  const _Author({required this.owner});

  final UserProfile owner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = owner.profilePictureUrl;

    return InkWell(
      onTap: () => UserProfileRoute(owner.id.value).push(context),
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 10,
              backgroundImage: imageUrl == null ? null : NetworkImage(imageUrl),
              child: imageUrl == null
                  ? const Icon(Icons.person_outline, size: 12)
                  : null,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                owner.profileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Les trois chiffres : jours, mobilité principale, kilomètres. En colonne,
/// à côté de la photo.
class _Numbers extends StatelessWidget {
  const _Numbers({required this.trip});

  final VisibleTrip trip;

  @override
  Widget build(BuildContext context) {
    final mobility = trip.mainMobility?.display;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Number(
          icon: Icons.event_outlined,
          label: '${trip.daysCount} jour${trip.daysCount > 1 ? 's' : ''}',
        ),
        if (mobility != null)
          _Number(icon: mobility.icon, label: mobility.label),
        _Number(icon: Icons.straighten, label: _distance(trip.lengthM)),
      ],
    );
  }

  static String _distance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000;
    return km < 100
        ? '${km.toStringAsFixed(1).replaceAll('.', ',')} km'
        : '${km.round()} km';
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// La carte après la dernière : de quoi en demander plus dans la zone.
class _MoreCard extends StatelessWidget {
  const _MoreCard({
    required this.loading,
    required this.canShowMore,
    required this.onShowMore,
  });

  final bool loading;
  final bool canShowMore;
  final VoidCallback onShowMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      color: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: switch ((loading, canShowMore)) {
            (true, _) => const CircularProgressIndicator(),
            (false, true) => FilledButton.tonalIcon(
              onPressed: onShowMore,
              icon: const Icon(Icons.expand_more),
              label: const Text('Plus de voyages ici'),
            ),
            (false, false) => Text(
              'Tous les voyages de la zone sont là.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          },
        ),
      ),
    );
  }
}

/// Le numéro de légende : le même sur la carte et sur son tracé.
class _Badge extends StatelessWidget {
  const _Badge({required this.number, required this.color});

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        '$number',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
