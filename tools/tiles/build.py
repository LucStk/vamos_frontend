#!/usr/bin/env python3
"""Fabrique l'archive PMTiles décrite par layers.toml.

    ./build.py                 # tout, avec layers.toml
    ./build.py --skip-download # garde le .pbf déjà dans data/
    ./build.py --config autre.toml

Étapes : téléchargement de l'extrait Geofabrik (seulement s'il a changé),
filtres osmium par calque, export GeoJSON, attributs et zooms par calque,
puis tippecanoe. Outils : osmium, tippecanoe, curl (voir le devShell
« tiles » du flake).
"""

import argparse
import datetime
import json
import subprocess
import sys
import tomllib
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = HERE / "data"
OUT = HERE / "out"


def run(*args):
    print("+", " ".join(str(a) for a in args), flush=True)
    subprocess.run([str(a) for a in args], check=True)


def download(region):
    DATA.mkdir(exist_ok=True)
    pbf = DATA / f"{region.replace('/', '-')}-latest.osm.pbf"
    url = f"https://download.geofabrik.de/{region}-latest.osm.pbf"
    # -z : ne retélécharge que si le fichier distant est plus récent.
    run("curl", "-fL", "--retry", "3", "-z", pbf, "-o", pbf, url)
    return pbf


def extract(pbf, layer, work):
    """Applique les filtres du calque, puis l'exporte en GeoJSON."""
    name = layer["name"]
    current = pbf
    for i, f in enumerate(layer["filters"]):
        step = work / f"{name}-{i}.osm.pbf"
        run("osmium", "tags-filter", current, *f.split(), "-o", step, "--overwrite")
        current = step
    for i, f in enumerate(layer.get("exclude", [])):
        step = work / f"{name}-x{i}.osm.pbf"
        run("osmium", "tags-filter", "-i", current, *f.split(), "-o", step, "--overwrite")
        current = step
    raw = work / f"{name}.raw.geojsonseq"
    run(
        "osmium", "export", current,
        f"--geometry-types={layer['geometry']}",
        "-f", "geojsonseq",
        "--format-option", "print_record_separator=false",
        "-o", raw, "--overwrite",
    )
    return raw


def shape(raw, layer, defaults, dest):
    """Ne garde que les attributs voulus et pose les zooms du calque."""
    keep = layer.get("attributes", [])
    zooms = {
        "minzoom": layer.get("minzoom", defaults["minzoom"]),
        "maxzoom": layer.get("maxzoom", defaults["maxzoom"]),
    }
    count = 0
    with open(raw) as src, open(dest, "w") as out:
        for line in src:
            line = line.strip("\x1e\n ")
            if not line:
                continue
            feature = json.loads(line)
            props = feature.get("properties") or {}
            feature["properties"] = {k: props[k] for k in keep if k in props}
            feature["tippecanoe"] = zooms
            out.write(json.dumps(feature, ensure_ascii=False) + "\n")
            count += 1
    print(f"  {layer['name']} : {count} objets", flush=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default=HERE / "layers.toml", type=Path)
    parser.add_argument("--skip-download", action="store_true")
    args = parser.parse_args()

    config = tomllib.loads(args.config.read_text())
    region = config["region"]
    pbf = DATA / f"{region.replace('/', '-')}-latest.osm.pbf"
    if not args.skip_download:
        pbf = download(region)
    elif not pbf.exists():
        sys.exit(f"{pbf} absent : lance le build sans --skip-download")

    work = OUT / "work"
    work.mkdir(parents=True, exist_ok=True)
    sources = []
    for layer in config["layer"]:
        raw = extract(pbf, layer, work)
        dest = work / f"{layer['name']}.geojsonseq"
        shape(raw, layer, config, dest)
        sources += ["-L", f"{layer['name']}:{dest}"]

    stamp = datetime.date.today().strftime("%Y-%m")
    archive = OUT / f"{config['output']}-{stamp}.pmtiles"
    run(
        "tippecanoe", "-o", archive, "--force",
        "-Z", config["minzoom"], "-z", config["maxzoom"],
        "--drop-densest-as-needed", "--coalesce",
        *sources,
    )
    print(f"\n{archive} ({archive.stat().st_size / 1e6:.1f} Mo)")


if __name__ == "__main__":
    main()
