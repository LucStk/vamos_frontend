import 'dart:async';

import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_map_modes/trip_map_modes.dart' show ExploreMode;
import 'package:vamos_cartographie/data/shared/geosearch/data/geosearch_failures.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/poi_area.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';
import 'package:vamos_cartographie/screens/map/camera/flutter_map_camera.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';

part 'poi_layer_provider.g.dart';

/// Les catégories de points d'intérêt affichées sur la carte. Aucune au
/// départ : la couche ne demande rien tant qu'on n'en a pas choisi.
@Riverpod(keepAlive: true)
class PoiCategories extends _$PoiCategories {
  @override
  Set<PoiCategory> build() => const {};

  void add(PoiCategory category) => state = {...state, category};

  void remove(PoiCategory category) => state = Set.of(state)..remove(category);
}

/// Ce que la couche montre.
final class PoiLayerState {
  const PoiLayerState({
    this.points = const [],
    this.loading = false,
    this.zoomTooLow = false,
    this.someHidden = false,
    this.truncated = false,
    this.failed = false,
  });

  final List<PointOfInterest> points;
  final bool loading;

  /// La vue est trop large pour être demandée : il faut zoomer.
  final bool zoomTooLow;

  /// Une partie des catégories choisies demande de zoomer
  /// ([PoiCategory.minZoom]) ; les autres sont montrées.
  final bool someHidden;

  /// La zone chargée contient d'autres points que ceux montrés.
  final bool truncated;

  /// La dernière demande a échoué (Overpass saturé, réseau).
  final bool failed;
}

/// Suit la caméra en exploration : à chaque arrêt du geste, si la vue sort
/// de la zone déjà chargée, demande au serveur les points d'intérêt d'une
/// zone deux fois plus grande que la vue ([PoiArea.around]).
///
/// Comme la découverte des voyages, seulement en exploration : ailleurs,
/// suivre la caméra ferait des requêtes pour rien.
@Riverpod(keepAlive: true)
class PoiLayer extends _$PoiLayer {
  static const _debounce = Duration(milliseconds: 400);

  Timer? _timer;
  MapLatLngBounds? _loaded;

  /// Les catégories de la dernière page chargée.
  Set<PoiCategory> _loadedCategories = const {};
  bool _someHidden = false;
  PoiPage _page = const PoiPage(points: [], truncated: false);

  /// Incrémenté à chaque demande : une réponse plus ancienne que la
  /// dernière demande est ignorée.
  int _request = 0;

  @override
  PoiLayerState build() {
    final camera = ref.watch(readyCameraProvider);
    final categories = ref.watch(poiCategoriesProvider);
    final exploring = ref.watch(
      mapModeProvider.select((m) => m is ExploreMode),
    );

    // Nouvelles catégories : ce qui était chargé ne vaut plus.
    _request++;
    _loaded = null;
    _page = const PoiPage(points: [], truncated: false);
    if (camera == null || !exploring || categories.isEmpty) {
      return const PoiLayerState();
    }

    final sub = camera.events.listen((_) {
      _timer?.cancel();
      _timer = Timer(_debounce, () => _refresh(camera, categories));
    });
    ref.onDispose(() {
      sub.cancel();
      _timer?.cancel();
    });

    Future.microtask(() => _refresh(camera, categories));
    return const PoiLayerState(loading: true);
  }

  Future<void> _refresh(
    FlutterMapCamera camera,
    Set<PoiCategory> categories,
  ) async {
    if (!ref.mounted) return;
    final view = camera.visibleBounds;
    final zoom = camera.pose.zoom;
    final visible = categories.where((c) => zoom >= c.minZoom).toSet();
    final area = visible.isEmpty ? null : PoiArea.around(view);
    if (area == null) {
      _request++; // une réponse en vol ne doit pas revenir s'afficher
      state = const PoiLayerState(zoomTooLow: true);
      return;
    }

    _someHidden = visible.length < categories.length;

    final sameCategories = setEquals(visible, _loadedCategories);
    if (!sameCategories) {
      // Ce qui reste montré en attendant : sans les catégories cachées.
      _loaded = null;
      _page = PoiPage(
        points: [
          for (final p in _page.points)
            if (visible.contains(p.category)) p,
        ],
        truncated: false,
      );
    }

    final loaded = _loaded;
    if (loaded != null &&
        PoiArea.covers(loaded, view) &&
        (!_page.truncated || PoiArea.isDetailedEnough(loaded, view))) {
      _emit();
      return;
    }

    final request = ++_request;
    _emit(loading: true);
    try {
      final page = await ref
          .read(geosearchRepositoryProvider)
          .pointsOfInterest(area, visible);
      if (!ref.mounted || request != _request) return;
      _loaded = area;
      _loadedCategories = visible;
      _page = page;
      _emit();
    } on GeosearchFailure catch (failure) {
      if (!ref.mounted || request != _request) return;
      debugPrint('pointsOfInterest : $failure');
      _emit(failed: true);
    }
  }

  void _emit({bool loading = false, bool failed = false}) =>
      state = PoiLayerState(
        points: _page.points,
        truncated: _page.truncated,
        someHidden: _someHidden,
        loading: loading,
        failed: failed,
      );
}
