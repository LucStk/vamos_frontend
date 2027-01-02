import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/atlas/atlas_screen.dart';
import 'package:vamos_cartographie/screens/discover/discover_screen.dart';
import 'package:vamos_cartographie/screens/home/home_screen.dart';
import 'package:vamos_cartographie/routing/map_shell.dart';
import 'package:vamos_cartographie/routing/tabs_container.dart';

import 'package:vamos_cartographie/routing/routes/auth_routes.dart' as auth;
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
part 'app_router.g.dart';

/// Home : ses propres voyages. Posée par-dessus la carte comme l'Atlas.
///
/// En premier : les onglets suivent l'ordre de ce fichier, qui est celui de la
/// barre du bas.
@TypedGoRoute<HomeRoute>(path: '/home', routes: [])
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(key: state.pageKey, child: const HomeScreen());
}

/// La route "/" n'affiche rien elle-même : la carte vit dans [MapShell].
@TypedGoRoute<ExploreRoute>(path: '/', routes: [])
class ExploreRoute extends GoRouteData with $ExploreRoute {
  const ExploreRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(key: state.pageKey, child: const SizedBox.shrink());
}

/// L'Atlas : parcourir les voyages par territoire. Une page posée par-dessus
/// la carte, qu'elle recouvre entièrement — la carte reste montée dessous
/// (voir [MapShell]), donc revenir à l'Explorer ne la reconstruit pas.
@TypedGoRoute<AtlasRoute>(path: '/atlas', routes: [])
class AtlasRoute extends GoRouteData with $AtlasRoute {
  const AtlasRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(key: state.pageKey, child: const AtlasScreen());
}

/// La Découverte : des voyages proposés par onglet, sans carte. Posée
/// par-dessus la carte comme l'Atlas.
@TypedGoRoute<DiscoverRoute>(path: '/decouverte', routes: [])
class DiscoverRoute extends GoRouteData with $DiscoverRoute {
  const DiscoverRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(key: state.pageKey, child: const DiscoverScreen());
}

/// Routes qui nécessitent d'être connecté.
const _protectedPrefixes = ["/profile"];

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(currentUserIdProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = ref.read(authRepositoryProvider).currentUser != null;
      final needsAuth = _protectedPrefixes.any(
        state.matchedLocation.startsWith,
      );
      if (!loggedIn && needsAuth) return '/login';
      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return MapShell(onMap: state.uri.path == '/', overlay: child);
        },
        routes: [
          // Les onglets se montent ensemble et le restent : en changer
          // montre une page déjà construite, à l'endroit où on l'a laissée,
          // au lieu d'en reconstruire une.
          StatefulShellRoute(
            pageBuilder: (context, state, shell) =>
                NoTransitionPage(key: state.pageKey, child: shell),
            navigatorContainerBuilder: (context, shell, children) =>
                TabsContainer(
                  currentIndex: shell.currentIndex,
                  children: children,
                ),
            branches: [
              for (final route in $appRoutes)
                StatefulShellBranch(preload: true, routes: [route]),
            ],
          ),
          ...auth.$appRoutes,
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
