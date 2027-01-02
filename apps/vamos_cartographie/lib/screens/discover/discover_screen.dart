import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/discover/providers/discover_feed_provider.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_grid_card.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_list_view.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';
import 'package:vamos_cartographie/routing/tabs_container.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:discovery_application/discovery_application.dart';

/// Les onglets, dans l'ordre de la barre.
const _tabs = [
  TripFeedTab.forYou,
  TripFeedTab.trending,
  TripFeedTab.following,
  TripFeedTab.latest,
];

String _tabLabel(AppLocalizations l10n, TripFeedTab tab) => switch (tab) {
  TripFeedTab.forYou => l10n.feedForYou,
  TripFeedTab.trending => l10n.feedTrending,
  TripFeedTab.following => l10n.following,
  TripFeedTab.latest => l10n.feedLatest,
};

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
        body: TabBody(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        tabs: [
                          for (final tab in _tabs)
                            Tab(text: _tabLabel(context.l10n, tab)),
                        ],
                      ),
                    ),
                    const CompactTripsButton(),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [for (final tab in _tabs) _FeedGrid(tab: tab)],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const MapSwitchBar(current: MapView.discover),
      ),
    );
  }
}

/// La grille d'un onglet : tirer pour rafraîchir, la suite arrive en
/// approchant du bas.
class _FeedGrid extends ConsumerStatefulWidget {
  const _FeedGrid({required this.tab});

  final TripFeedTab tab;

  @override
  ConsumerState<_FeedGrid> createState() => _FeedGridState();
}

class _FeedGridState extends ConsumerState<_FeedGrid> {
  static const _padding = EdgeInsets.all(12);

  /// Distance au bas, en pixels, à laquelle on demande la page suivante.
  static const _loadAhead = 600.0;

  final _controller = ScrollController();
  SliverGridDelegateWithFixedCrossAxisCount? _grid;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// La présentation change : le voyage qui était en haut y reste.
  void _keepFirst() {
    final before = _grid;
    if (before == null || !_controller.hasClients) return;
    final row =
        math.max(0, _controller.offset - _padding.top) ~/ tripRowExtent(before);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      jumpToTrip(
        _controller,
        row * before.crossAxisCount,
        grid: _grid!,
        top: _padding.top,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;
    final compact = ref.watch(compactTripsProvider);
    ref.listen(compactTripsProvider, (_, _) => _keepFirst());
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
            controller: _controller,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: _padding,
                sliver: SliverGrid.builder(
                  gridDelegate: _grid = TripGridCard.gridDelegate(
                    context,
                    constraints.maxWidth,
                    _padding,
                    compact: compact,
                  ),
                  itemCount: feed.trips.length,
                  itemBuilder: (context, index) {
                    final trip = feed.trips[index];
                    return TripGridCard(
                      trip: trip,
                      compact: compact,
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
                              child: Text(context.l10n.commonRetry),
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
        ? context.l10n.feedLoadFailed
        : needsAccount
        ? context.l10n.feedFollowingNeedsAccount
        : switch (tab) {
            TripFeedTab.following => context.l10n.feedFollowingEmpty,
            _ => context.l10n.tripLibraryEmpty,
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
                child: Text(context.l10n.loginSubmit),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
