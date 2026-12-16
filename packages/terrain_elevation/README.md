# terrain_elevation

Profil d'altitude et dénivelé d'un tracé, **côté client**, à partir de tuiles
raster d'élévation : des PNG dont la couleur de chaque pixel encode
l'altitude.

- **Terrarium** (par défaut : AWS Terrain Tiles, mondiales, sans clé) :
  `h = R × 256 + G + B / 256 − 32768`
- **Terrain-RGB** (Mapbox, MapTiler, ou nos tuiles générées avec
  `rio-rgbify`) : `h = −10000 + (R × 65536 + G × 256 + B) × 0,1`

## Chaîne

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

## Utilisation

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

## Tests

```
cd packages/terrain_elevation && flutter test
```
