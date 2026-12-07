import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/atlas/domain/stored_territory.dart';
import 'package:trip_application/src/atlas/domain/territory.dart';

/// Les contours de tout l'arbre, et la version qu'ils décrivent.
///
/// Ils arrivent séparément de l'ossature, parce qu'ils sont cent fois plus
/// lourds qu'elle : voir [TerritoryAtlas.withShapes].
typedef TerritoryShapes = ({
  String version,
  Map<TerritoryId, List<TerritoryPart>> parts,
});

/// L'arbre des territoires en entier, en mémoire.
///
/// Mesuré sur les contours réellement stockés, une région pèse une quarantaine
/// de points : les 4 600 régions du monde tiennent en trois mégaoctets. Tout
/// garder coûte donc un téléchargement, et fait disparaître une requête par
/// navigation — composer une planche, trouver le territoire sous le doigt et
/// chercher par nom se font ici. Il ne reste à demander que les voyages.
///
/// Les index sont deux tables et rien de plus : à cinq mille territoires, un
/// balayage des boîtes coûte quelques microsecondes et un arbre spatial serait
/// de la complexité pour rien.
final class TerritoryAtlas {
  TerritoryAtlas._(this.version, this._byId, this._childrenOf);

  factory TerritoryAtlas.of(
    String version,
    Iterable<StoredTerritory> territories,
  ) {
    final byId = <TerritoryId, StoredTerritory>{};
    final childrenOf = <TerritoryId?, List<StoredTerritory>>{};
    for (final territory in territories) {
      byId[territory.id] = territory;
      (childrenOf[territory.parentId] ??= []).add(territory);
    }
    for (final siblings in childrenOf.values) {
      siblings.sort((a, b) => a.name.compareTo(b.name));
    }
    return TerritoryAtlas._(version, byId, childrenOf);
  }

  static final empty = TerritoryAtlas.of('', const []);

  /// La version du serveur : elle lui est renvoyée pour demander si l'arbre a
  /// changé, et ne change qu'à un réimport.
  final String version;

  final Map<TerritoryId, StoredTerritory> _byId;
  final Map<TerritoryId?, List<StoredTerritory>> _childrenOf;

  bool get isEmpty => _byId.isEmpty;

  /// La racine, ou `null` si rien n'a été importé.
  ///
  /// **L'échelle la plus large** parmi les territoires sans parent, et non le
  /// premier venu : un import en laisse d'autres, les régions dont le pays
  /// manque à la source des pays (la source mondiale n'en porte que 177).
  /// L'ordre des noms mettait alors « 'Eua », une division de Tonga, devant
  /// « Monde » — l'apostrophe précède les lettres — et l'Atlas s'ouvrait sur
  /// une île du Pacifique.
  StoredTerritory? get root {
    final roots = _childrenOf[null];
    if (roots == null || roots.isEmpty) return null;
    return roots.reduce((a, b) => a.level.index <= b.level.index ? a : b);
  }

  StoredTerritory? find(TerritoryId id) => _byId[id];

  List<StoredTerritory> childrenOf(TerritoryId id) =>
      _childrenOf[id] ?? const [];

  /// Du plus large au parent de [id], exclu lui-même.
  List<StoredTerritory> ancestorsOf(TerritoryId id) {
    final chain = <StoredTerritory>[];
    var current = _byId[id]?.parentId;
    while (current != null && chain.length <= _byId.length) {
      final found = _byId[current];
      if (found == null) break;
      chain.add(found);
      current = found.parentId;
    }
    return chain.reversed.toList(growable: false);
  }

  /// La planche d'un cadre, composée ici : plus de requête pour l'obtenir.
  ///
  /// [frame] à `null` demande la racine, comme l'ancienne requête.
  AtlasPlate? plate(TerritoryId? frame) {
    final found = frame == null ? root : _byId[frame];
    if (found == null) return null;
    return AtlasPlate(
      frame: found.asTerritory(),
      ancestors: [for (final a in ancestorsOf(found.id)) a.asTerritory()],
      children: [for (final c in childrenOf(found.id)) c.asTerritory()],
    );
  }

  /// Le même arbre, ses contours posés dessus.
  ///
  /// L'ossature — identité, parent, nom, boîte, teinte — arrive seule et tout
  /// de suite : elle suffit à composer une planche, à remonter les ancêtres et
  /// à chercher par nom. Les contours sont cent fois plus lourds et suivent
  /// derrière ; la planche se repeint à leur arrivée.
  ///
  /// L'arbre est rendu **inchangé** si les versions divergent : un réimport
  /// tombé entre les deux requêtes a changé les identifiants, et les contours
  /// iraient se coller sur les mauvais territoires.
  TerritoryAtlas withShapes(TerritoryShapes shapes) {
    if (shapes.version != version) return this;
    return TerritoryAtlas.of(version, [
      for (final territory in _byId.values)
        if (shapes.parts[territory.id] case final parts?)
          territory.withParts(parts)
        else
          territory,
    ]);
  }

  /// Le territoire de ce niveau sous [point], ou `null`.
  ///
  /// Le **plus serré** gagne quand plusieurs répondent : deux territoires ne se
  /// recouvrent pas, mais un contour simplifié peut mordre sur son voisin, et
  /// le plus petit est alors presque toujours le bon.
  StoredTerritory? at(LatLng point, TerritoryLevel level) {
    StoredTerritory? best;
    for (final territory in _byId.values) {
      if (territory.level != level) continue;
      if (!territory.holds(point)) continue;
      if (best == null || territory.spread < best.spread) best = territory;
    }
    return best;
  }

  /// Les territoires dont le nom commence par [prefix].
  ///
  /// Même classement que la recherche serveur qu'elle remplace : le nom exact
  /// d'abord, puis du plus large au plus fin — qui tape « Loire » cherche plus
  /// souvent la région que l'une des communes qui portent ce nom — puis
  /// l'ordre alphabétique.
  ///
  /// Sans accents tolérés ni fautes de frappe, comme avant : « ille et
  /// vilaine » ne trouve pas « Ille-et-Vilaine ».
  List<StoredTerritory> search(String prefix, {int limit = 20}) {
    final wanted = prefix.trim().toLowerCase();
    if (wanted.isEmpty) return const [];

    final hits = [
      for (final territory in _byId.values)
        if (territory.name.toLowerCase().startsWith(wanted)) territory,
    ];
    hits.sort((a, b) {
      final exact = _exactness(a, wanted).compareTo(_exactness(b, wanted));
      if (exact != 0) return exact;
      final scale = a.level.index.compareTo(b.level.index);
      if (scale != 0) return scale;
      return a.name.compareTo(b.name);
    });
    return hits.take(limit).toList(growable: false);
  }

  static int _exactness(StoredTerritory territory, String wanted) =>
      territory.name.toLowerCase() == wanted ? 0 : 1;
}
