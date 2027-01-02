import 'package:domain_core/domain_core.dart';
// `Overlay` est ici celui du moteur (la surcouche d'un mode), pas le widget.
import 'package:material_ui/material_ui.dart' hide Overlay;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/account/auth/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/data/account/auth/providers/auth_providers.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/add_to_trip_action.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/network_path_popup.dart';
import 'package:vamos_cartographie/screens/map/modes/place_origin/ui/trip_title_dialog.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/menus/map_point_menu.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Ce sur quoi un menu de l'explorateur est ouvert.
enum ExploreMenuKind {
  /// Un point de la carte, pressé longuement ou d'un clic droit
  /// ([ExploreMode.onLongPress]).
  point,

  /// La position de l'utilisateur, touchée ([ExploreMode.onTap]).
  location,

  /// Un point d'intérêt OpenStreetMap, touché ([ExploreMode.onTap]).
  poi,

  /// Le pin d'un lieu cherché, touché ([ExploreMode.onTap]).
  searchResult,

  /// Un chemin du réseau mis en avant, touché ([ExploreMode.onTap]).
  path,

  /// Le tracé de l'itinéraire choisi, touché ([ExploreMode.onTap]).
  route,
}

/// Le menu de l'explorateur ouvert dans l'overlay du moteur : ce sur quoi il
/// porte, et son point. Null quand aucun ne l'est.
({ExploreMenuKind kind, WorldOffset at})? exploreMenuOf(Overlay? overlay) {
  if (overlay is! TapMenu) return null;
  final kind = switch (overlay.object) {
    null => ExploreMenuKind.point,
    MapLocalization() => ExploreMenuKind.location,
    MapPoi() => ExploreMenuKind.poi,
    MapSearchResult() => ExploreMenuKind.searchResult,
    MapNetworkPath() => ExploreMenuKind.path,
    MapRouteTrace() => ExploreMenuKind.route,
    _ => null,
  };
  return kind == null ? null : (kind: kind, at: overlay.position);
}

/// Ce que le menu d'un point d'intérêt en dit : son nom, et sa catégorie
/// dessous ; sans nom, la catégorie seule.
({String? title, String? description}) poiLabels(
  BuildContext context,
  WidgetRef ref,
  MapPoi object,
) {
  final poi = ref.watch(
    poiLayerProvider.select(
      (s) => s.points.where((p) => p.id == object.id).firstOrNull,
    ),
  );
  final category = poi?.category.label(context.l10n);
  return poi?.name == null
      ? (title: category, description: null)
      : (title: poi!.name, description: category);
}

/// Les menus de l'explorateur, posés au-dessus de ce qu'ils désignent : la
/// goutte d'un point pressé, ou le marqueur de la position. Ils suivent leur
/// point si la carte bouge sans qu'on la touche (molette).
///
/// Chacun a ses propres actions : ce qu'on fait de sa position n'est pas
/// forcément ce qu'on fait d'un point quelconque.
class ExploreMenu extends ConsumerWidget {
  const ExploreMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Le chemin touché n'est plus dessiné : son nom se referme.
    void close(ExploreMenuKind kind) {
      final menu = exploreMenuOf(ref.read(modeOverlayProvider));
      if (menu?.kind == kind) {
        ref.read(appModeMachineProvider.notifier).dismissOverlay();
      }
    }

    ref.listen(
      highlightedNetworkProvider,
      (_, _) => close(ExploreMenuKind.path),
    );
    ref.listen(
      highlightedFamilyProvider,
      (_, _) => close(ExploreMenuKind.path),
    );
    ref.listen(shownRouteProvider, (_, _) => close(ExploreMenuKind.route));

    final overlay = ref.watch(modeOverlayProvider);
    final menu = exploreMenuOf(overlay);
    if (menu == null) return const SizedBox.shrink();
    final at = menu.at;
    if (overlay case TapMenu(object: final MapNetworkPath path)) {
      return NetworkPathPopup(key: ValueKey(at), path: path, at: at);
    }

    if (menu.kind == ExploreMenuKind.route) {
      final route = ref.watch(shownRouteProvider);
      if (route == null) return const SizedBox.shrink();
      return MapPointMenu(
        key: ValueKey(at),
        at: at,
        title: route.name,
        description: route.subtitle.isEmpty ? null : route.subtitle,
        actions: [
          AddToTripAction.route(route),
          MapMenuAction(
            icon: Icons.close,
            label: context.l10n.commonRemove,
            onTap: ref.read(shownRouteProvider.notifier).clear,
          ),
        ],
      );
    }

    // Le nom d'un point d'intérêt ne se recopie pas dans le titre : le pin y
    // fait référence, et l'affiche de lui-même.
    final addToTrip = AddToTripAction.pin(
      at: at,
      title: menu.kind == ExploreMenuKind.searchResult
          ? ref.watch(modeSlotProvider(searchResultMarkerSlot))?.name
          : null,
    );
    final actions = switch (menu.kind) {
      ExploreMenuKind.point => [
        MapMenuAction(
          icon: Icons.flag_outlined,
          label: context.l10n.startTripHere,
          onTap: () => _startTrip(context, ref, at),
        ),
        addToTrip,
      ],
      ExploreMenuKind.location || ExploreMenuKind.poi => [
        MapMenuAction(
          icon: Icons.flag_outlined,
          label: context.l10n.startTripHere,
          onTap: () => _startTrip(context, ref, at),
        ),
        addToTrip,
      ],
      ExploreMenuKind.searchResult => [
        MapMenuAction(
          icon: Icons.flag_outlined,
          label: context.l10n.startTripHere,
          onTap: () => _startTrip(context, ref, at),
        ),
        addToTrip,
        MapMenuAction(
          icon: Icons.close,
          label: context.l10n.commonRemove,
          onTap: () {
            ref.read(appModeMachineProvider.notifier).dismissOverlay();
            ref.applyTransition(CursorActions.clear());
          },
        ),
      ],
      ExploreMenuKind.path || ExploreMenuKind.route => const <Widget>[],
    };

    final poi = switch (overlay) {
      TapMenu(object: final MapPoi poi) => poiLabels(context, ref, poi),
      _ => null,
    };

    final title = switch (menu.kind) {
      ExploreMenuKind.point ||
      ExploreMenuKind.path ||
      ExploreMenuKind.route => null,
      ExploreMenuKind.location => context.l10n.yourLocation,
      ExploreMenuKind.searchResult =>
        ref.watch(modeSlotProvider(searchResultMarkerSlot))?.name,
      ExploreMenuKind.poi => poi?.title,
    };

    return MapPointMenu(
      // Un autre point : la liste des voyages s'y présente repliée.
      key: ValueKey(at),
      at: at,
      title: title,
      description: poi?.description,
      actions: actions,
    );
  }

  /// Demande le titre, puis crée le voyage sur [point] et l'ouvre. Le menu se
  /// referme d'abord : refermer le dialog n'en laisse rien, et le voyage
  /// n'est pas créé.
  ///
  /// Un visiteur apprend qu'il lui faut un compte, au lieu de lancer une
  /// création que le serveur refuserait.
  Future<void> _startTrip(
    BuildContext context,
    WidgetRef ref,
    WorldOffset point,
  ) async {
    ref.read(appModeMachineProvider.notifier).dismissOverlay();
    if (ref.read(currentUserIdProvider) == null) {
      await showSignInRequiredDialog(
        context,
        message: context.l10n.signInRequiredStartTrip,
      );
      return;
    }
    final title = await showTripTitleDialog(context);
    if (title == null || !context.mounted) return;
    ref.applyTransition(ExploreMode.createTripAt(point, title: title));
  }
}
