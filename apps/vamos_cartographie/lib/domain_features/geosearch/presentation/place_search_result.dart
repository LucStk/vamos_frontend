import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/domain_features/geosearch/injection/place_search_notifier.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

class Results extends StatelessWidget {
  const Results({super.key, required this.state, required this.onSelected});

  final PlaceSearchState state;
  final ValueChanged<PlaceResult> onSelected;

  @override
  Widget build(BuildContext context) {
    if (state.status == PlaceSearchStatus.idle) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final response = state.response;

    Widget body;
    if (state.status == PlaceSearchStatus.error) {
      body = ListTile(
        leading: Icon(Icons.error_outline, color: theme.colorScheme.error),
        title: Text(state.errorMessage ?? context.l10n.searchUnavailable),
      );
    } else if (state.status == PlaceSearchStatus.data &&
        response.results.isEmpty) {
      body = ListTile(title: Text(context.l10n.searchNoResult));
    } else {
      body = ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: response.results.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final place = response.results[index];
          return ListTile(
            leading: Icon(
              response.isCategory ? Icons.place : Icons.location_on_outlined,
            ),
            title: Text(
              place.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: place.subtitle.isEmpty
                ? null
                : Text(
                    place.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: place.distanceM == null
                ? null
                : Text(_formatDistance(context.l10n, place.distanceM!)),
            onTap: () => onSelected(place),
          );
        },
      );
    }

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
              if (response.isCategory && response.category != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    context.l10n.searchCategoryAroundYou(response.category!.label),
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              Flexible(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDistance(AppLocalizations l10n, int meters) =>
    meters < 1000 ? l10n.meters(meters) : l10n.kilometers(meters / 1000);
