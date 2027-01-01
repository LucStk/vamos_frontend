import 'package:material_ui/material_ui.dart';
import 'package:user_profile_application/domain/domain.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_search_providers.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/place_search_notifier.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/bikes_on_board_icon.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/route_display.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class Results extends StatelessWidget {
  const Results({
    super.key,
    required this.state,
    required this.onSelected,
    this.categories = const [],
    this.onCategorySelected,
    this.people = const UserSearchState(),
    this.onPersonSelected,
  });

  final PlaceSearchState state;
  final ValueChanged<PlaceResult> onSelected;

  /// Les catégories de points d'intérêt proposées, au-dessus des lieux.
  final List<PoiCategory> categories;
  final ValueChanged<PoiCategory>? onCategorySelected;

  /// Les personnes trouvées : une ligne qui défile de côté, sous la liste,
  /// toujours visible.
  final UserSearchState people;
  final ValueChanged<UserProfile>? onPersonSelected;

  @override
  Widget build(BuildContext context) {
    if (state.status == PlaceSearchStatus.idle &&
        categories.isEmpty &&
        people.status == UserSearchStatus.idle) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final response = state.response;

    // Une erreur ou une absence de lieux ne cache pas les catégories.
    final Widget? message;
    if (state.status == PlaceSearchStatus.error) {
      message = ListTile(
        leading: Icon(Icons.error_outline, color: theme.colorScheme.error),
        title: Text(state.errorMessage ?? context.l10n.searchUnavailable),
      );
    } else if (state.status == PlaceSearchStatus.data &&
        response.results.isEmpty &&
        categories.isEmpty &&
        people.users.isEmpty &&
        people.status != UserSearchStatus.loading) {
      // Une recherche de personnes en échec : on ne sait pas s'il y en a.
      message = ListTile(
        title: Text(
          people.status == UserSearchStatus.error
              ? context.l10n.searchUnavailable
              : context.l10n.searchNoResult,
        ),
      );
    } else {
      message = null;
    }

    final rows = [
      for (final category in categories) _categoryTile(context, category),
      if (response.isCategory && response.category != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            context.l10n.searchCategoryAroundYou(response.category!.label),
            style: theme.textTheme.labelLarge,
          ),
        ),
      ?message,
      for (final place in response.results) _placeTile(context, place),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        elevation: 3,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.status == PlaceSearchStatus.loading)
                const LinearProgressIndicator(minHeight: 2),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) => rows[index],
                ),
              ),
              if (people.users.isNotEmpty) ...[
                if (rows.isNotEmpty) const Divider(height: 1),
                _peopleRow(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _peopleRow(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: people.users.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final user = people.users[index];
          final imageUrl = user.profilePictureUrl;
          return Center(
            child: ActionChip(
              avatar: CircleAvatar(
                backgroundImage: imageUrl == null
                    ? null
                    : NetworkImage(imageUrl),
                child: imageUrl == null
                    ? const Icon(Icons.person_outline, size: 16)
                    : null,
              ),
              label: Text(user.profileName),
              onPressed: () => onPersonSelected?.call(user),
            ),
          );
        },
      ),
    );
  }

  Widget _categoryTile(BuildContext context, PoiCategory category) {
    final style = category.display;
    return ListTile(
      leading: Icon(style.icon, color: style.color),
      title: Text(category.label(context.l10n)),
      subtitle: Text(context.l10n.poiShowOnMap),
      onTap: () => onCategorySelected?.call(category),
    );
  }

  Widget _placeTile(BuildContext context, PlaceResult place) {
    return ListTile(
      leading: Icon(
        place.isRoute
            ? place.routeDisplay.icon
            : state.response.isCategory
            ? Icons.place
            : Icons.location_on_outlined,
      ),
      title: Text(place.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: place.subtitle.isEmpty
          ? null
          : Text(place.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: place.isTransitLine
          ? BikesOnBoardIcon(place.bikes)
          : place.distanceM == null
          ? null
          : Text(_formatDistance(context.l10n, place.distanceM!)),
      onTap: () => onSelected(place),
    );
  }
}

String _formatDistance(AppLocalizations l10n, int meters) =>
    meters < 1000 ? l10n.meters(meters) : l10n.kilometers(meters / 1000);
