import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_profile_application/domain/domain.dart';
import 'package:vamos_cartographie/domain_features/stored_file/injection/injection.dart';
import 'package:vamos_cartographie/domain_features/stored_file/presentation/thumbnail_view.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/mobility_type_display.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_favorite_button.dart';
import 'package:vamos_cartographie/domain_features/user_profile/user_profile.dart';
import 'package:vamos_cartographie/map/objects/trip/style/trip_palette.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';
import 'package:discovery_application/discovery_application.dart';

/// La carte verticale d'un voyage, faite pour une grille de deux ou trois par
/// ligne : l'Atlas et la Découverte.
///
/// La couverture en carré en haut, puis le titre, l'auteur et les chiffres
/// (jours, kilomètres, mobilité principale). Le contour reprend la couleur du
/// tracé (`tripColor`), comme la carte résumé de l'Explorer.
///
/// Titre, auteur et photos viennent des stores, remplis à la réception des
/// voyages : la carte ne charge rien.
class TripGridCard extends ConsumerWidget {
  const TripGridCard({
    super.key,
    required this.trip,
    required this.onTap,
    this.badge,
  });

  final VisibleTrip trip;

  /// Appui sur la carte : on entre dans le voyage.
  final VoidCallback onTap;

  /// Numéro de légende, quand la carte est reliée à un tracé numéroté (l'Atlas).
  final int? badge;

  /// Hauteur de la partie texte, sous la couverture carrée.
  static const _infoHeight = 92.0;

  /// Largeur visée d'une carte : de quoi en mettre deux sur un téléphone,
  /// trois sur un grand téléphone couché ou une tablette.
  static const _targetWidth = 170.0;

  static const spacing = 10.0;

  /// Le nombre de colonnes pour une grille de [width] : deux au moins.
  static int columnsFor(double width) =>
      (width / _targetWidth).floor().clamp(2, 1 << 30);

  /// Hauteur d'une carte de [width] de large : la grille la fixe, ce qui rend
  /// la fenêtre visible calculable par une division (l'Atlas en a besoin).
  static double heightFor(double width) => width + _infoHeight;

  /// La grille de cartes pour une zone de [width] de large, marges comprises.
  static SliverGridDelegateWithFixedCrossAxisCount gridDelegate(
    double width,
    EdgeInsets padding,
  ) {
    final columns = columnsFor(width);
    final cardWidth =
        (width - padding.horizontal - spacing * (columns - 1)) / columns;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      mainAxisExtent: heightFor(cardWidth),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = tripColor(trip.id);

    final summary = ref.watch(tripProvider(trip.id));
    final owner = ref.watch(
      profileStoreProvider.select(
        (s) => summary == null ? null : s.profileStore.get(summary.ownerId),
      ),
    );
    final images = ref.watch(tripImagesProvider(trip.id));
    final cover = images.where((image) => !image.hasError).firstOrNull;
    final title = summary?.title ?? '';

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      color: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color, width: 2.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) => cover == null
                        ? ColoredBox(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.photo_outlined,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          )
                        : ThumbnailView(
                            fileId: cover.id,
                            size: constraints.maxWidth,
                          ),
                  ),
                  if (badge != null)
                    Positioned(
                      left: 6,
                      top: 6,
                      child: _Badge(number: badge!, color: color),
                    ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: TripFavoriteButton(
                      tripId: trip.id,
                      askVisitorToSignIn: true,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isEmpty ? context.l10n.tripUntitled : title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const Spacer(),
                    if (owner != null) _Author(owner: owner),
                    const SizedBox(height: 2),
                    _Numbers(trip: trip),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// L'auteur : sa photo et son nom, qui mènent à son profil.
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 8,
            backgroundImage: imageUrl == null ? null : NetworkImage(imageUrl),
            child: imageUrl == null
                ? const Icon(Icons.person_outline, size: 10)
                : null,
          ),
          const SizedBox(width: 4),
          Expanded(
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
    );
  }
}

/// Jours, kilomètres et mobilité sur une ligne : la carte est étroite.
class _Numbers extends StatelessWidget {
  const _Numbers({required this.trip});

  final VisibleTrip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mobility = trip.mainMobility?.display;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.tripDaysAndDistance(
              trip.daysCount,
              _distance(context.l10n, trip.lengthM),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium,
          ),
        ),
        if (mobility != null)
          Tooltip(
            message: mobility.label(context.l10n),
            child: Icon(mobility.icon, size: 16, color: muted),
          ),
      ],
    );
  }

  static String _distance(AppLocalizations l10n, double meters) {
    if (meters < 1000) return l10n.meters(meters);
    final km = meters / 1000;
    return l10n.kilometers(km, fractionDigits: km < 100 ? 1 : 0);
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
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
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
