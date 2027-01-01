import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/recent_searches_provider.dart';
import 'package:vamos_cartographie/screens/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/trip_discovery_provider.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/search_panel.dart';
import 'package:vamos_cartographie/data/account/auth/auth.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/recent_trips_provider.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/favorite_trips_providers.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/follow_providers.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/account_button.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/account_panel.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/panel_sections_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/shown_route_chip.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/location/user_location_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Les boutons du haut de la carte, hors exploration (qui a sa barre,
/// `ExploreSearchBar`). En haut à gauche, le compte (qui déplie
/// `AccountPanel` depuis le bord gauche). En haut à droite, un groupe : la
/// loupe (qui ouvre `SearchPanel` au milieu de l'écran) et, dessous, la
/// position ([UserLocationButton]).
class SearchTopSheet extends StatelessWidget {
  const SearchTopSheet({
    super.key,
    this.onPicked,
    this.besideAccount,
    this.below = const [],
  });

  /// Ce que fait le choix d'un résultat à la position donnée. Par défaut : le
  /// curseur de recherche est posé dessus.
  final Transition Function(WorldOffset point)? onPicked;

  /// Posé à droite du bouton du compte, sur la même ligne.
  final Widget? besideAccount;

  /// Les contrôles de l'écran posés sous le groupe de la recherche, à
  /// droite, de haut en bas.
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AccountPanelButton(),
                      if (besideAccount case final beside?) ...[
                        const SizedBox(width: 12),
                        Flexible(child: beside),
                      ],
                    ],
                  ),
                  // À gauche des boutons de droite, larges de 48.
                  const Padding(
                    padding: EdgeInsets.only(top: 8, right: 60),
                    child: ShownRouteChip(),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SearchLocationGroup(onPicked: onPicked),
                  for (final control in below) ...[
                    const SizedBox(height: 12),
                    control,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le bouton du compte, et le panneau qu'il déplie (`AccountPanel`).
class AccountPanelButton extends StatefulWidget {
  const AccountPanelButton({super.key, this.elevation = 4});

  final double elevation;

  @override
  State<AccountPanelButton> createState() => _AccountPanelButtonState();
}

class _AccountPanelButtonState extends State<AccountPanelButton> {
  final _account = OverlayPortalController();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const _AccountPanelWarmup(),
      // Le panneau s'ouvre dans la surcouche de l'écran, donc par-dessus le
      // reste de l'interface, tout en restant dans cet arbre de widgets (les
      // providers du mode restent accessibles).
      OverlayPortal(
        controller: _account,
        overlayChildBuilder: (_) => AccountPanel(onClosed: _account.hide),
        child: AccountButton(onTap: _account.show, elevation: widget.elevation),
      ),
    ],
  );
}

/// La loupe (qui ouvre `SearchPanel`) et, dessous, la position
/// ([UserLocationButton]) : une seule pilule.
class SearchLocationGroup extends StatelessWidget {
  const SearchLocationGroup({super.key, this.onPicked});

  /// Voir [SearchLauncher.onPicked].
  final Transition Function(WorldOffset point)? onPicked;

  @override
  Widget build(BuildContext context) => SearchLauncher(
    onPicked: onPicked,
    builder: (open) => _SearchGroup(onSearch: open),
  );
}

/// Ce qui ouvre `SearchPanel`, et ce que fait le choix d'un résultat.
/// [builder] reçoit de quoi l'ouvrir.
class SearchLauncher extends ConsumerStatefulWidget {
  const SearchLauncher({super.key, required this.builder, this.onPicked});

  final Widget Function(VoidCallback open) builder;

  /// Ce que fait le choix d'un résultat à la position donnée. Par défaut : le
  /// curseur de recherche est posé dessus.
  final Transition Function(WorldOffset point)? onPicked;

  @override
  ConsumerState<SearchLauncher> createState() => _SearchLauncherState();
}

class _SearchLauncherState extends ConsumerState<SearchLauncher> {
  final _search = OverlayPortalController();

  void _onPlaceSelected(PlaceResult r) {
    _search.hide();
    ref.read(recentSearchesProvider.notifier).remember(r);
    final bounds = r.bbox;
    // Un itinéraire : son tracé, sans curseur, qui tomberait en plein milieu.
    if (r.isRoute && bounds != null) {
      ref.read(shownRouteProvider.notifier).show(r);
      ref.read(cameraDirectorProvider).submit(CameraRequest(FitBounds(bounds)));
      return;
    }
    final point = ref.read(mapCameraProvider).latLngToWorldOffset(r.position);
    ref.applyTransition(
      widget.onPicked?.call(point) ??
          Transition.set(
            searchResultMarkerSlot,
            SearchResultMarker(point: point, name: r.name),
          ),
    );
    // Un lieu sans emprise (adresse, commerce) : on centre
    // sur lui, sans dézoomer.
    ref
        .read(cameraDirectorProvider)
        .submit(
          CameraRequest(
            bounds != null
                ? FitBounds(bounds)
                : FocusPoint(r.position, minZoom: 14),
          ),
        );
  }

  void _onCategorySelected(PoiCategory category) {
    _search.hide();
    ref.read(poiCategoriesProvider.notifier).add(category);
  }

  void _onTripsSelected() {
    _search.hide();
    ref.read(tripsShownProvider.notifier).set(true);
  }

  @override
  Widget build(BuildContext context) {
    // Les points d'intérêt et les voyages ne s'affichent qu'en exploration
    // (`PoiLayer`, `TripDiscovery`).
    final exploring = ref.watch(
      mapModeProvider.select((m) => m is ExploreMode),
    );
    // Le panneau s'ouvre dans la surcouche de l'écran, par-dessus le reste
    // de l'interface, tout en restant dans cet arbre de widgets (les
    // providers du mode restent accessibles).
    return OverlayPortal(
      controller: _search,
      overlayChildBuilder: (_) => SearchPanel(
        origin: () => ref.read(mapCameraProvider).center,
        onPlaceSelected: _onPlaceSelected,
        onClose: _search.hide,
        onCategorySelected: exploring ? _onCategorySelected : null,
        onTripsSelected: exploring ? _onTripsSelected : null,
      ),
      child: widget.builder(_search.show),
    );
  }
}

/// La loupe et, dessous, la position : une seule pilule, de la largeur du
/// bouton du compte.
class _SearchGroup extends StatelessWidget {
  const _SearchGroup({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 48,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: context.l10n.search,
              child: InkResponse(
                containedInkWell: true,
                highlightShape: BoxShape.rectangle,
                onTap: onSearch,
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.search),
                ),
              ),
            ),
            const Divider(height: 1, indent: 10, endIndent: 10),
            const UserLocationButton(),
          ],
        ),
      ),
    );
  }
}

/// Ne peint rien : son seul rôle est de garder abonnées les listes du panneau
/// de compte tant que la carte est à l'écran.
///
/// Le panneau se monte et se démonte à chaque ouverture, et ses providers de
/// favoris et d'abonnements sont `autoDispose` : sans cet abonnement, chaque
/// ouverture relancerait les appels réseau, et les onglets se rempliraient —
/// donc s'ouvriraient — sous les yeux de l'utilisateur. Les deux listes
/// locales (onglets ouverts, voyages récents) viennent du disque, qui répond
/// lui aussi trop tard pour l'animation.
///
/// Les reconstructions qu'entraînent ces chargements s'arrêtent ici : ni les
/// boutons ni le panneau n'en voient passer une.
class _AccountPanelWarmup extends ConsumerWidget {
  const _AccountPanelWarmup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(panelSectionsProvider);
    ref.watch(recentTripsProvider);

    final me = ref.watch(currentUserIdProvider);
    if (me != null) {
      ref.watch(favoriteTripsProvider(me));
      ref.watch(userFollowingProvider(me));
    }

    return const SizedBox.shrink();
  }
}
