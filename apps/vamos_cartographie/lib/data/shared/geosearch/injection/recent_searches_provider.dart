import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';

part 'recent_searches_provider.g.dart';

/// Les derniers lieux et itinéraires choisis dans la recherche, du plus récent
/// au plus ancien, sans doublon.
///
/// Gardés **sur l'appareil**, comme les voyages récents (`RecentTrips`), et
/// entiers : en rechoisir un recadre la carte sans appel réseau.
@Riverpod(keepAlive: true)
class RecentSearches extends _$RecentSearches {
  static const _key = 'recent_searches';
  static const _max = 4;

  @override
  List<PlaceResult> build() {
    _restore();
    return const [];
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    // Un lieu choisi pendant la lecture est plus récent que le disque.
    if (raw == null || !ref.mounted || state.isNotEmpty) return;

    try {
      state = [
        for (final entry
            in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
          _fromJson(entry),
      ];
    } catch (_) {
      // Illisible (format d'une version précédente) : on repart de zéro.
      await prefs.remove(_key);
    }
  }

  /// À appeler quand l'utilisateur choisit un résultat.
  void remember(PlaceResult place) {
    state = [
      place,
      for (final other in state)
        if (other.id != place.id) other,
    ].take(_max).toList();
    _save();
  }

  void clear() {
    state = const [];
    _save();
  }

  Future<void> _save() async {
    final places = state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final p in places) _toJson(p)]),
    );
  }
}

// Sans `distanceM` : la distance valait pour la recherche d'alors.
Map<String, dynamic> _toJson(PlaceResult place) => {
  'id': place.id,
  'name': place.name,
  'subtitle': place.subtitle,
  'lat': place.position.latitude,
  'lon': place.position.longitude,
  'category': place.category,
  'bikes': place.bikes?.name,
  if (place.bbox case final box?)
    'bbox': [box.south, box.west, box.north, box.east],
};

PlaceResult _fromJson(Map<String, dynamic> json) {
  final bbox = (json['bbox'] as List?)?.cast<num>();
  final bikes = json['bikes'] as String?;
  return PlaceResult(
    id: json['id'] as String,
    name: json['name'] as String,
    subtitle: json['subtitle'] as String,
    position: LatLng(
      (json['lat'] as num).toDouble(),
      (json['lon'] as num).toDouble(),
    ),
    category: json['category'] as String,
    bikes: bikes == null ? null : BikesOnBoard.values.byName(bikes),
    bbox: bbox == null
        ? null
        : MapLatLngBounds(
            south: bbox[0].toDouble(),
            west: bbox[1].toDouble(),
            north: bbox[2].toDouble(),
            east: bbox[3].toDouble(),
          ),
  );
}
