# sketch_matching

Recale un tracé dessiné à main levée sur le réseau routier, **côté client**, à
partir des tuiles vectorielles z14 au schéma OpenMapTiles (celles
d'OpenFreeMap qu'affiche déjà la carte).

Prototype : il sert d'aperçu instantané. La route définitive reste celle que
calcule le backend (Valhalla `trace_route`), avec dénivelé et types de voie.

## Chaîne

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

## Utilisation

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

## Tests

```
cd packages/sketch_matching && dart test
```
