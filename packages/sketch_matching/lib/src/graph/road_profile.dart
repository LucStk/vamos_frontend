/// La mobilité pour laquelle on recale : elle décide des voies permises et de
/// leur coût.
///
/// - [foot], [bike], [car] : les routes et chemins, et les ferries ;
/// - [bus] : les routes comme en voiture, les couloirs de bus en priorité ;
/// - [train] : les voies ferrées seulement (train, tram, métro, funiculaire) ;
/// - [boat] : les lignes de ferry seulement.
enum MatchMobility {
  foot,
  bike,
  car,
  bus,
  train,
  boat;

  /// Suit les routes (sens uniques, accès…), plutôt que des lignes.
  bool get onRoads => switch (this) {
    foot || bike || car || bus => true,
    train || boat => false,
  };
}

/// Les attributs d'une voie de la couche `transportation` d'OpenMapTiles qui
/// comptent pour le recalage.
class RoadAttributes {
  const RoadAttributes({
    required this.roadClass,
    this.subclass,
    this.oneway = 0,
    this.level = 0,
    this.noAccess = false,
    this.bicycle,
    this.foot,
    this.unpaved = false,
    this.service,
  });

  /// Lit les attributs d'une entité de la couche `transportation`.
  factory RoadAttributes.fromProperties(Map<String, Object> p) {
    final brunnel = p['brunnel'];
    final layer = p['layer'];
    final access = p['access'];
    return RoadAttributes(
      roadClass: p['class'] is String ? p['class']! as String : '',
      subclass: p['subclass'] is String ? p['subclass']! as String : null,
      oneway: switch (p['oneway']) {
        final num v => v.toInt().sign,
        _ => 0,
      },
      // Pas de nœud entre deux voies qui se croisent à des niveaux
      // différents : un pont, un tunnel, `layer`.
      level: switch (layer) {
        final num v => v.toInt(),
        _ => switch (brunnel) {
          'bridge' => 1,
          'tunnel' => -1,
          _ => 0,
        },
      },
      // OpenMapTiles ne garde que `access=no|private`, réduit à « non ».
      noAccess: access == false || access == 'no' || access == 'private',
      bicycle: p['bicycle'] is String ? p['bicycle']! as String : null,
      foot: p['foot'] is String ? p['foot']! as String : null,
      unpaved: p['surface'] == 'unpaved',
      service: p['service'] is String ? p['service']! as String : null,
    );
  }

  /// `class` : motorway, trunk, primary, secondary, tertiary, minor, service,
  /// track, path, busway, bus_guideway, rail, transit, ferry…
  final String roadClass;

  /// `subclass` : pour les chemins (path, footway, cycleway, steps,
  /// bridleway, pedestrian…), pour les voies ferrées (rail, narrow_gauge,
  /// preserved, funicular, subway, light_rail, monorail, tram).
  final String? subclass;

  /// 1 : sens unique dans le sens du tracé ; -1 : à l'opposé ; 0 : non.
  final int oneway;

  /// Niveau (pont, tunnel, `layer`).
  final int level;

  final bool noAccess;
  final String? bicycle;
  final String? foot;
  final bool unpaved;

  /// `service` : pour une voie ferrée, spur, yard, siding, crossover ; pour
  /// une route, driveway, alley, parking_aisle.
  final String? service;
}

/// Coût d'une voie, par mètre, dans chaque sens : 1 pour une voie neutre,
/// moins pour une voie qu'on préfère (piste cyclable à vélo), plus pour une
/// voie qu'on évite. Null : interdite.
({double? forward, double? backward}) roadCost(
  RoadAttributes a,
  MatchMobility mobility,
) {
  final base = _baseCost(a, mobility);
  if (base == null) return (forward: null, backward: null);
  final against = switch (mobility) {
    // En voiture, en bus, un sens unique est infranchissable à l'envers.
    MatchMobility.car || MatchMobility.bus => null,
    // À vélo, souvent toléré (double sens cyclable), mais à éviter.
    MatchMobility.bike => base * 3,
    // Le sens unique d'une route ne concerne ni le piéton, ni les rails, ni
    // les ferries.
    MatchMobility.foot || MatchMobility.train || MatchMobility.boat => base,
  };
  return switch (a.oneway) {
    1 => (forward: base, backward: against),
    -1 => (forward: against, backward: base),
    _ => (forward: base, backward: base),
  };
}

double? _baseCost(RoadAttributes a, MatchMobility mobility) {
  final cls = a.roadClass;
  if (cls.endsWith('_construction')) return null;

  // Un ferry embarque piétons, vélos et véhicules : permis, mais plus cher
  // qu'une route, pour ne le prendre que s'il évite un vrai détour.
  const ferry = 1.5;

  double? cost = switch (mobility) {
    MatchMobility.car => switch (cls) {
      'ferry' => ferry,
      _ => _carCost(cls),
    },
    // Les routes de la voiture, et les couloirs qui lui sont réservés.
    MatchMobility.bus => switch (cls) {
      'busway' => 0.8,
      'bus_guideway' => 0.9,
      'ferry' => ferry,
      _ => _carCost(cls),
    },
    MatchMobility.train => switch (cls) {
      'rail' => switch (a.subclass) {
        'narrow_gauge' => 1.1,
        'funicular' => 1.5,
        // Ligne touristique : à prendre seulement si c'est elle.
        'preserved' => 2.0,
        _ => 1.0,
      },
      'transit' => switch (a.subclass) {
        'monorail' => 1.2,
        _ => 1.0,
      },
      _ => null,
    },
    MatchMobility.boat => cls == 'ferry' ? 1.0 : null,
    MatchMobility.bike => switch (cls) {
      'motorway' => null,
      'trunk' => 3.0,
      'primary' => 1.8,
      'secondary' => 1.4,
      'tertiary' => 1.15,
      'minor' => 1.0,
      'service' => 1.2,
      'track' => 1.3,
      'ferry' => ferry,
      'path' => switch (a.subclass) {
        'cycleway' => 0.85,
        'steps' => null,
        'footway' => 1.8,
        'pedestrian' => 1.6,
        'bridleway' => 2.0,
        _ => 1.3,
      },
      _ => null,
    },
    MatchMobility.foot => switch (cls) {
      'motorway' => null,
      'trunk' => 2.5,
      'primary' => 1.4,
      'secondary' => 1.2,
      'tertiary' => 1.1,
      'minor' || 'service' || 'track' => 1.0,
      'ferry' => ferry,
      'path' => switch (a.subclass) {
        'cycleway' => 1.3,
        'bridleway' => 1.2,
        _ => 0.9,
      },
      _ => null,
    },
  };

  // Les autorisations explicites l'emportent sur la classe.
  final tag = switch (mobility) {
    MatchMobility.bike => a.bicycle,
    MatchMobility.foot => a.foot,
    _ => null,
  };
  if (tag == 'no') return null;
  if (tag == 'dismount' && cost != null) cost = cost * 2.5;
  if ((tag == 'yes' || tag == 'designated') && cost == null && cls == 'path') {
    cost = 1.0;
  }
  if (tag == 'designated' && cost != null) cost = cost < 0.9 ? cost : 0.9;

  // Accès interdit : seule une autorisation explicite le lève.
  if (a.noAccess && tag != 'yes' && tag != 'designated') return null;

  if (cost != null && a.unpaved) {
    cost *= switch (mobility) {
      MatchMobility.car || MatchMobility.bus => 1.5,
      MatchMobility.bike => 1.25,
      _ => 1.0,
    };
  }

  // Voies de service d'une voie ferrée (embranchement, triage, garage) : un
  // train de voyageurs n'y passe pas, sauf pour un aiguillage.
  if (cost != null && mobility == MatchMobility.train) {
    if (const {'spur', 'yard', 'siding'}.contains(a.service)) cost *= 3;
  }
  return cost;
}

/// Les routes d'une voiture (et d'un bus).
double? _carCost(String cls) => switch (cls) {
  'motorway' || 'trunk' || 'primary' => 1.0,
  'secondary' => 1.05,
  'tertiary' => 1.1,
  'minor' => 1.2,
  'service' => 1.6,
  'track' => 3.0,
  _ => null,
};
