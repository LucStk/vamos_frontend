import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/domain.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/screens/shared/trip/mobility_type_display.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_card.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_favorite_button.dart';
import 'package:vamos_cartographie/data/account/user_profile/user_profile.dart';
import 'package:vamos_cartographie/screens/map/objects/trip/style/trip_palette.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';
import 'package:discovery_application/discovery_application.dart';

/// La carte d'un voyage dans la grille de l'Atlas et de la Découverte : celle
/// des profils ([TripCard]), avec les chiffres (jours, kilomètres, mobilité
/// principale) et l'auteur sous le titre, et le bouton favori.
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

  /// Largeur visée d'une carte : de quoi en mettre deux sur un téléphone,
  /// trois sur un grand téléphone couché ou une tablette.
  static const _targetWidth = 170.0;

  /// Largeur / hauteur : un peu plus ramassée que dans un profil.
  static const _aspectRatio = 0.86;

  static const _spacing = 10.0;

  /// La grille de cartes pour une zone de [width] de large, marges comprises.
  /// La hauteur y est fixe, ce qui rend la fenêtre visible calculable par une
  /// division (l'Atlas en a besoin).
  static SliverGridDelegateWithFixedCrossAxisCount gridDelegate(
    double width,
    EdgeInsets padding,
  ) {
    final columns = (width / _targetWidth).floor().clamp(2, 1 << 30);
    final cardWidth =
        (width - padding.horizontal - _spacing * (columns - 1)) / columns;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      mainAxisSpacing: _spacing,
      crossAxisSpacing: _spacing,
      mainAxisExtent: cardWidth / _aspectRatio,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Un voyage supprimé quitte le store avant la liste.
    if (ref.watch(tripProvider(trip.id)) == null) {
      return const SizedBox.shrink();
    }
    final summary = ref.watch(tripSummaryProvider(trip.id));
    final owner = ref.watch(_ownerProvider(summary.trip.ownerId));

    return TripCard(
      tripSummary: summary,
      onTap: onTap,
      badge: badge == null ? null : _Badge(number: badge!, tripId: trip.id),
      // Lisible sur n'importe quelle photo, comme le menu des cartes de profil.
      action: IconButtonTheme(
        data: IconButtonThemeData(
          style: IconButton.styleFrom(
            backgroundColor: Colors.black38,
            foregroundColor: Colors.white,
            iconSize: 20,
            fixedSize: const Size.square(36),
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        child: TripFavoriteButton(tripId: trip.id, askVisitorToSignIn: true),
      ),
      details: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Numbers(trip: trip),
          if (owner != null) ...[
            const SizedBox(height: 4),
            _Author(owner: owner),
          ],
        ],
      ),
    );
  }
}

/// Le même voyage sur une ligne basse, de toute la largeur et sans image : la
/// liste compacte de l'Atlas.
class TripRowCard extends ConsumerWidget {
  const TripRowCard({
    super.key,
    required this.trip,
    required this.onTap,
    required this.badge,
  });

  final VisibleTrip trip;
  final VoidCallback onTap;
  final int badge;

  /// Une ligne par voyage, à hauteur fixe comme la grille de [TripGridCard].
  static SliverGridDelegateWithFixedCrossAxisCount gridDelegate(
    BuildContext context,
  ) => SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 1,
    mainAxisSpacing: 6,
    // Deux lignes de texte, à la taille choisie dans les réglages.
    mainAxisExtent: 12 + MediaQuery.textScalerOf(context).scale(44),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(tripProvider(trip.id));
    if (summary == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final owner = ref.watch(_ownerProvider(summary.ownerId));
    final muted = theme.colorScheme.onSurfaceVariant;
    final mobility = trip.mainMobility?.display;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusM)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 4),
          child: Row(
            children: [
              _Badge(number: badge, tripId: trip.id),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.title.isEmpty
                          ? context.l10n.tripUntitled
                          : summary.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.heading,
                    ),
                    Text(
                      [
                        _daysAndDistance(context.l10n, trip),
                        if (owner != null) owner.profileName,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (mobility != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Tooltip(
                    message: mobility.label(context.l10n),
                    child: Icon(mobility.icon, size: 18, color: muted),
                  ),
                ),
              IconButtonTheme(
                data: IconButtonThemeData(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.transparent,
                  ),
                ),
                child: TripFavoriteButton(
                  tripId: trip.id,
                  askVisitorToSignIn: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// L'auteur d'un voyage, rempli avec lui.
final _ownerProvider = Provider.autoDispose.family<UserProfile?, UserId>(
  (ref, id) =>
      ref.watch(profileStoreProvider.select((s) => s.profileStore.get(id))),
);

/// Les jours et les kilomètres d'un voyage.
String _daysAndDistance(AppLocalizations l10n, VisibleTrip trip) {
  final meters = trip.lengthM;
  final km = meters / 1000;
  return l10n.tripDaysAndDistance(
    trip.daysCount,
    meters < 1000
        ? l10n.meters(meters)
        : l10n.kilometers(km, fractionDigits: km < 100 ? 1 : 0),
  );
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
            _daysAndDistance(context.l10n, trip),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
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
}

/// Le numéro de légende, de la couleur du tracé : le même sur la planche.
class _Badge extends StatelessWidget {
  const _Badge({required this.number, required this.tripId});

  final int number;
  final TripId tripId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tripColor(tripId),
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
