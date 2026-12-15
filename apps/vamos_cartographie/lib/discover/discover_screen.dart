import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/discover/providers/discover_feed_provider.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/providers.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_grid_card.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';

/// Le nom de chaque onglet, dans l'ordre de la barre.
const _tabs = [
  (TripFeedTab.forYou, 'Pour moi'),
  (TripFeedTab.trending, 'Tendances'),
  (TripFeedTab.following, 'Abonnements'),
  (TripFeedTab.latest, 'Nouveautés'),
];

/// La Découverte : des voyages proposés, sans carte.
///
/// Une grille de cartes par onglet — recommandés, populaires du moment,
/// nouveaux voyages des comptes suivis, derniers publiés — avec les mêmes
/// cartes que l'Atlas. Un appui ouvre le voyage sur la carte.
///
/// Comme l'Atlas, c'est une page posée par-dessus la carte, qu'elle recouvre
/// entièrement.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [for (final (_, label) in _tabs) Tab(text: label)],
              ),
              Expanded(
                child: TabBarView(
                  children: [for (final (tab, _) in _tabs) _FeedGrid(tab: tab)],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const MapSwitchBar(current: MapView.discover),
      ),
    );
  }
}

/// La grille d'un onglet : tirer pour rafraîchir, la suite arrive en
/// approchant du bas.
class _FeedGrid extends ConsumerWidget {
  const _FeedGrid({required this.tab});

  final TripFeedTab tab;

  static const _padding = EdgeInsets.all(12);

  /// Distance au bas, en pixels, à laquelle on demande la page suivante.
  static const _loadAhead = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(discoverFeedProvider(tab));
    final notifier = ref.read(discoverFeedProvider(tab).notifier);

    if (feed.trips.isEmpty) {
      if (feed.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      return RefreshIndicator(
        onRefresh: notifier.refresh,
        // Défilable même vide : c'est ce qui permet de tirer pour rafraîchir.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: _Empty(tab: tab, failed: feed.failed),
            ),
          ),
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < _loadAhead) {
          notifier.loadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: notifier.refresh,
        child: LayoutBuilder(
          builder: (context, constraints) => CustomScrollView(
            // Garde sa position quand on change d'onglet puis revient.
            key: PageStorageKey(tab),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: _padding,
                sliver: SliverGrid.builder(
                  gridDelegate: TripGridCard.gridDelegate(
                    constraints.maxWidth,
                    _padding,
                  ),
                  itemCount: feed.trips.length,
                  itemBuilder: (context, index) {
                    final trip = feed.trips[index];
                    return TripGridCard(
                      trip: trip,
                      onTap: () => openTripOnMap(context, ref, trip.id),
                    );
                  },
                ),
              ),
              if (feed.loading || feed.failed)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Center(
                      child: feed.loading
                          ? const CircularProgressIndicator()
                          : TextButton(
                              onPressed: notifier.retry,
                              child: const Text('Réessayer'),
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un onglet sans voyage : on dit pourquoi, et ce qu'on peut y faire.
class _Empty extends ConsumerWidget {
  const _Empty({required this.tab, required this.failed});

  final TripFeedTab tab;
  final bool failed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final signedIn = ref.watch(currentUserIdProvider) != null;
    final needsAccount = !signedIn && tab == TripFeedTab.following;

    final message = failed
        ? 'Impossible de charger les voyages.\nTirez pour réessayer.'
        : needsAccount
        ? 'Connectez-vous pour voir les nouveaux voyages des comptes que vous '
              'suivez.'
        : switch (tab) {
            TripFeedTab.following =>
              'Aucun voyage des comptes que vous suivez pour l\'instant.',
            _ => 'Aucun voyage pour l\'instant.',
          };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (needsAccount && !failed) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => const LoginRoute().push(context),
                child: const Text('Se connecter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
