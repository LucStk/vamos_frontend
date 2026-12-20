# Archive de tuiles Vamos

Une archive PMTiles servie **à côté** d'OpenFreeMap : ce que ses tuiles n'ont
pas, ou pas à tous les zooms. Aujourd'hui :

| Calque  | Contenu                                         | Zooms |
|---------|-------------------------------------------------|-------|
| `rail`  | grandes lignes (`usage=main,branch`)            | 4–8 (OpenFreeMap prend le relais) |
| `velo`  | voies des véloroutes EuroVelo (`icn`) et nationales (`ncn`) | 4–10, agrandies au-delà |
| `gares` | gares et haltes (sans métro ni tram), avec `name` | 6–10 |

## Fabriquer

```sh
nix develop .#tiles        # osmium, tippecanoe, pmtiles, python3
cd tools/tiles
./build.py                 # télécharge l'extrait puis fabrique out/reseaux-AAAA-MM.pmtiles
./build.py --skip-download # réutilise data/*.osm.pbf
```

L'Europe pèse environ 30 Go à télécharger (retéléchargée seulement si
Geofabrik a plus récent). Pour un essai, mettre `region = "europe/france"`
(environ 4,5 Go) dans `layers.toml`.

## Changer la composition

Tout est dans `layers.toml` : un `[[layer]]` par calque, avec

- `filters` : expressions `osmium tags-filter`, appliquées l'une après l'autre
  (`w/` voies, `n/` points, `r/` relations : les membres d'une relation
  retenue suivent) ;
- `exclude` (facultatif) : ce qui correspond est retiré ensuite ;
- `geometry` : `linestring` ou `point` ;
- `attributes` : les tags OSM gardés (le reste est jeté) ;
- `minzoom` / `maxzoom` (facultatifs) : sinon ceux du fichier.

Ajouter un calque, c'est ajouter un bloc ici, puis une couche qui le lit dans
les styles (`apps/vamos_cartographie/assets/map/styles/`).

## Vérifier

- `pmtiles show out/reseaux-AAAA-MM.pmtiles` : zooms, calques, emprise.
- [pmtiles.io](https://pmtiles.io) : y glisser l'archive pour la voir sur une carte.
- [Maputnik](https://maplibre.org/maputnik/) : ouvrir un style pour régler
  couleurs et épaisseurs en direct.

## Publier

Déposer l'archive sur un hébergement HTTPS qui accepte les requêtes `Range`
(bucket S3, Cloudflare R2...), **sous son nom daté**, puis pointer la source
`reseaux` des styles vers cette URL (`pmtiles://https://…/reseaux-AAAA-MM.pmtiles`).
Revenir en arrière = remettre l'ancienne URL. Les réseaux bougent peu : une
reconstruction par mois ou par trimestre suffit.
