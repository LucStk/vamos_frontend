# tile_analysis

Calculs **côté client** sur les tuiles de carte, en Dart pur (utilisables dans
un isolate, testables sans Flutter). Deux points d'entrée, qui partagent la
géométrie des tuiles (`src/geo`) :

- `package:tile_analysis/matching.dart` : recaler un tracé à main levée sur
  le réseau routier des tuiles vectorielles ;
- `package:tile_analysis/elevation.dart` : profil d'altitude et dénivelé
  d'un tracé, depuis des tuiles raster d'élévation.

## Recalage (`matching.dart`)

Recale un tracé dessiné à main levée sur le réseau routier, **côté client**, à
partir des tuiles vectorielles z14 au schéma OpenMapTiles (celles
d'OpenFreeMap qu'affiche déjà la carte).

Prototype : il sert d'aperçu instantané. La route définitive reste celle que
calcule le backend (Valhalla `trace_route`), avec dénivelé et types de voie.

### Chaîne

1. **Tuiles** (`geo/tile_math.dart`) : les tuiles z14 qui couvrent le tracé,
   élargi de son incertitude.
2. **Décodage** (`mvt/`) : lecteur protobuf minimal et décodeur Mapbox Vector
   Tile ; on ne garde que les lignes de la couche `transportation`.
3. **Graphe** (`graph/`) : lignes découpées aux bords de tuile, recollées,
   coupées aux croisements de même niveau (pas aux ponts ni aux tunnels), en
   un graphe orienté pondéré selon la mobilité.
4. **Recalage** (`matching/`) : modèle de Markov caché résolu par Viterbi
   (Newson & Krumm 2009, comme Valhalla Meili), adapté au dessin : incertitude
   tirée du zoom du dessin, longueur du trait plutôt que vol d'oiseau, Dijkstra
   borné entre candidats, coupures quand le réseau manque.

### Utilisation

```dart
final job = MatchJob(
  sketch: points,           // List<LatLng>, le tracé dessiné
  drawZoom: 13.5,           // zoom de la carte pendant le dessin
  mobility: MatchMobility.bike,
  tiles: {tileId: bytes},   // tuiles z14 décompressées (voir tilesFor)
);
final result = runMatchJob(job); // synchrone : à lancer dans un isolate
```

`tilesFor(sketch, drawZoom)` donne les tuiles à charger ; le chargement
(réseau, cache, gzip) reste à l'application.

### Prototype dans l'app

En mode sketch, le tracé est recalé localement 350 ms après le dernier point
et affiché par-dessus le trait (violet : suit des voies ; gris : reste
dessiné). Voir `apps/vamos_cartographie/lib/screens/map/modes/trip_edit/sketch/local_match/` ; la constante
`kLocalSketchMatchPreview` coupe tout. Les statistiques (tuiles, graphe,
temps) sortent en `debugPrint`.

### Tests

```
cd packages/tile_analysis && flutter test test/matching
```

L'algorithme a été vérifié sur un portage Python fidèle (mêmes scénarios que
les tests, plus une ville en damier de 3 km) ; le code Dart, lui, n'a pas pu
être compilé là où il a été écrit : lancer `dart analyze` et `dart test`.

## Altitude (`elevation.dart`)

Profil d'altitude et dénivelé d'un tracé, **côté client**, à partir de tuiles
raster d'élévation : des PNG dont la couleur de chaque pixel encode
l'altitude.

- **Terrarium** (par défaut : AWS Terrain Tiles, mondiales, sans clé) :
  `h = R × 256 + G + B / 256 − 32768`
- **Terrain-RGB** (Mapbox, MapTiler, ou nos tuiles générées avec
  `rio-rgbify`) : `h = −10000 + (R × 65536 + G × 256 + B) × 0,1`

### Chaîne

1. **Tuiles** : `elevationZoomFor` choisit le zoom (13 au plus, plus bas pour
   un long tracé, 64 tuiles au plus), `elevationTilesFor` les tuiles qui
   couvrent le tracé.
2. **Décodage** : `decodeElevationGrid` lit le PNG (paquet `image`, Dart pur)
   en une grille d'altitudes ; `ElevationGrid.sample` interpole entre les
   pixels.
3. **Profil** : une altitude tous les 25 m, les trous (tuile manquante)
   comblés entre voisins, une moyenne glissante sur 100 m, puis le dénivelé
   cumulé avec un seuil de 2 m (hystérésis) pour que le bruit du relief ne le
   gonfle pas.

### Utilisation

```dart
final zoom = elevationZoomFor(points);
final job = ElevationJob(
  points: points,                   // List<LatLng>
  zoom: zoom,
  tiles: {tileId: pngBytes},        // tuiles de elevationTilesFor(points, zoom)
  encoding: ElevationEncoding.terrarium,
);
final profile = runElevationJob(job); // synchrone : à lancer dans un isolate
```

Le chargement (réseau, cache) reste à l'application : voir
`ElevationTileLoader` et `ElevationTilesConfig` dans `vamos_cartographie`.

### Tests

```
cd packages/tile_analysis && flutter test test/elevation
```
