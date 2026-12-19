import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/user_profile/providers/profile_store.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Qui a créé le voyage qu'on regarde, en compact dans la barre du voyage
/// (`TripTopBar`) : son image et son nom, qui s'ouvrent sur son profil.
///
/// Le nom cède la place au titre : il est court ([_maxNameWidth]) et
/// s'abrège au besoin.
class TripAuthorBar extends ConsumerWidget {
  const TripAuthorBar({super.key, required this.tripId});

  final TripId tripId;

  static const _maxNameWidth = 80.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ownerId = ref.watch(
      tripRequiredProvider(tripId).select((trip) => trip.ownerId),
    );
    final profile = ref.watch(userProfileAsyncProvider(ownerId)).value;
    final imageUrl = profile?.profilePictureUrl;
    final name = profile?.profileName ?? '';

    return Tooltip(
      message: name.isEmpty
          ? context.l10n.authorProfile
          : context.l10n.profileOf(name),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => UserProfileRoute(ownerId.value).push(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 12,
                backgroundImage: imageUrl != null
                    ? NetworkImage(imageUrl)
                    : null,
                child: imageUrl == null
                    ? const Icon(Icons.person, size: 16)
                    : null,
              ),
              if (name.isNotEmpty) ...[
                const SizedBox(width: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxNameWidth),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
