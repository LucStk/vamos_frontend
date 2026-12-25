# vamos_frontend

Monorepo Flutter du projet **Vamos** — application de planification et de
visualisation de voyages itinérants, construite autour d'une carte
interactive.

---

## Structure

C'est un **workspace Dart** (`workspace:` dans le `pubspec.yaml` racine) : un
seul `pub get` à la racine résout tous les paquets, et un seul
`.dart_tool/package_config.json` les sert tous.

```
vamos_frontend/
├── apps/
│   └── vamos_cartographie/   # l'application (seul exécutable)
├── packages/
│   ├── domain_core/          # identifiants, Failure, géométrie, primitives
│   ├── user_profile_application/
│   ├── stored_file_application/
│   ├── path_editor/          # noyau de l'éditeur : tracés, calques, historique
│   ├── trip_application/     # modèles et cas d'usage du voyage
│   ├── discovery_application/ # découvrir les voyages : carte, atlas, fil
│   ├── tile_analysis/        # recalage et altitude depuis les tuiles
│   ├── map_engine/           # modes, gestes, caméra, objets de carte
│   ├── trip_map_modes/       # les modes de la carte du voyage
│   └── map_canvas/           # rendu : scène, items, peinture
└── third_party/
    └── device_preview/       # copie patchée, voir pubspec.yaml racine
```

### Dépendances entre paquets

```
vamos_cartographie
├── map_canvas ──────────→ map_engine, trip_application, domain_core
├── trip_map_modes ──────→ map_engine, trip_application, path_editor,
│                          user_profile_application, domain_core
├── discovery_application → trip_application, path_editor,
│                          user_profile_application, domain_core
├── trip_application ────→ path_editor, stored_file_application,
│                          user_profile_application, domain_core
├── path_editor ─────────→ domain_core
├── map_engine ──────────→ domain_core
├── stored_file_application → domain_core
├── user_profile_application → domain_core
├── tile_analysis              (aucune dépendance locale)
└── domain_core                (aucune dépendance locale)
```

Les paquets `*_application` ne dépendent ni de Flutter ni du réseau : ils
portent les modèles et les cas d'usage. `map_engine` porte la machine à modes
(ce que fait un geste selon le contexte) et reste lui aussi sans Flutter.
`map_canvas` dessine. L'application assemble, branche GraphQL et Supabase, et
fournit toute l'UI.

### À l'intérieur de l'application

```
apps/vamos_cartographie/lib/
├── main.dart              # téléphone
├── main_preview.dart      # PC, avec aperçu smartphone (device_preview)
├── bootstrap.dart         # Supabase, ProviderContainer, ErrorHandler
├── app.dart               # MaterialApp.router
├── core/                  # réseau (Ferry), erreurs, config, injection
│   ├── l10n/              # traductions (.arb) et AppLocalizations
│   └── services/          # notifications, localisation, mises à jour…
├── data/                  # dépôts et providers, rangés comme les paquets
│   ├── trip/              # trip, day, route, waypoint, pin, annotation, content
│   ├── discovery/         # découverte, atlas, fil
│   ├── account/           # auth, user_profile
│   └── shared/            # geosearch, stored_file
├── screens/
│   ├── account/           # connexion, inscription, profils, recherche
│   ├── shared/            # widgets métier partagés : voyage, contenu, étape…
│   ├── map/
│   │   ├── engine/        # machine à modes, gestes, hit-test (côté app)
│   │   ├── modes/         # une vue et une UI par mode
│   │   ├── objects/       # items de scène, par entité
│   │   ├── entities/      # fiches (voyage, étape, jour, route)
│   │   ├── camera/ rendering/ scene/ layers/
│   │   └── ui/            # dock, panneaux, dialogs, contrôles
│   ├── atlas/
│   ├── discover/
│   └── dev/
├── routing/               # go_router + MapShell
└── ui_kit/                # thème, boutons, champs, dialogs génériques
```

---

## Prérequis

Le dépôt fournit un **flake Nix** avec Flutter, le SDK Android, le NDK et
melos. Avec [direnv](https://direnv.net) :

```sh
direnv allow     # lit .envrc, qui fait « use flake »
```

Sans direnv : `nix develop`.

Sans Nix, il faut Flutter ≥ 3.50 (SDK Dart ^3.9) et un SDK Android 35/36, et
installer melos soi-même (`dart pub global activate melos`).

---

## Installation

```sh
flutter pub get          # à la racine : résout tout le workspace
```

---

## Configuration

La configuration (adresse du backend, projet Supabase…) est **fixée à la
compilation** : on passe un fichier de `apps/vamos_cartographie/env/` à
Flutter avec `--dart-define-from-file`, et l'app lit les valeurs par
`String.fromEnvironment`. Seul le modèle `env/example.env` est commité ; les
vrais fichiers (`env/dev.env`, `env/release.env`…) restent locaux.

```sh
cd apps/vamos_cartographie
cp env/example.env env/dev.env   # puis remplir
```

Trois clés sont requises :

```
BACKEND_URL=http://localhost:8000/graphql/
SUPABASE_URL=https://<projet>.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

- `BACKEND_URL` pointe le endpoint GraphQL du backend
  ([`vamos_backend`](https://github.com/LucStk/vamos_backend)), à faire
  tourner chez soi. Depuis un émulateur Android, `localhost` désigne
  l'émulateur : utiliser `10.0.2.2`. Depuis un téléphone en USB, garder
  `localhost` et rediriger les ports avec `adb reverse` (ce que fait
  `run-phone`, voir `Lancement`). Côté backend, la bascule vers le réseau
  local est `just django-run-lan`.
- `SUPABASE_URL` et `SUPABASE_PUBLISHABLE_KEY` : un projet Supabase sert à
  l'authentification (Settings › API). Ces valeurs sont embarquées dans
  l'app et ne sont pas secrètes ; la sécurité repose sur les règles RLS.

Le reste est facultatif et décrit dans `env/example.env` : `TERRITORIES_URL`
(arbre des territoires de l'Atlas, déduit par défaut de `BACKEND_URL`, port
8333), `RELEASE_URL` (annonce de nouvelle version Android, idem) et
`ELEVATION_TILES_*` (tuiles d'élévation, AWS Terrain Tiles par défaut). Les
fonds de carte viennent d'OpenFreeMap, sans clé.

La configuration Firebase (`lib/firebase_options.dart`,
`android/app/google-services.json`) n'est pas commitée non plus. L'app se
compile sans ; pour la générer : `flutterfire configure --project=otra-cf5c0`.

Il n'y a **pas** de mode mock : l'application a besoin du backend et de
Supabase. Sans `--dart-define-from-file`, elle ne démarre pas et signale
« SUPABASE_URL is not configured ».

---

## Lancement

```sh
cd apps/vamos_cartographie

flutter run --dart-define-from-file=env/dev.env      # téléphone ou émulateur
flutter run -d linux -t lib/main_preview.dart \
  --dart-define-from-file=env/dev.env                # PC, aperçu smartphone (F2)

# Une valeur ponctuelle, sans toucher au fichier : --dart-define l'emporte
flutter run --dart-define-from-file=env/dev.env \
  --dart-define=BACKEND_URL=http://192.168.1.25:8000/graphql/
```

Avec le flake, `run-phone` (téléphone USB, avec `adb reverse` des ports 8000
et 8333) et `run-preview` (aperçu Linux) passent `env/dev.env` d'eux-mêmes.
`run-preview` vise en plus toujours le backend local
(`http://localhost:8000/graphql/`, territoires sur le port 8333), quel que
soit `BACKEND_URL` dans `env/dev.env` ; un `--dart-define` en argument
l'emporte.
Les configurations de `.vscode/launch.json` aussi.

### Build de release

```sh
cd apps/vamos_cartographie
cp env/example.env env/release.env   # une fois, avec les adresses de prod
flutter build apk --release --target-platform android-arm64 --dart-define-from-file=env/release.env
```

Pas de `--split-per-abi` : il gonfle le numéro de build (2005 au lieu de 5),
et le bandeau de mise à jour ne s'affiche plus.

### Envoyer une version sur Firebase App Distribution

Augmente `version:` dans `pubspec.yaml` (le nombre après le `+`), commite, puis :

```sh
firebase login   # une fois
just android-firebase <alias-du-groupe> "Ce qui change"
```

La recette construit l'APK, l'envoie aux testeurs, puis pose sur le commit
publié un tag Git `v<version>` (ex. `v0.1.2+7`) et le pousse sur GitHub.
`git tag` liste les versions publiées, `git checkout v0.1.2+7` revient au code
de l'une d'elles. Après un envoi fait à la main : `just android-tag`.

L'alias du groupe se lit dans la console Firebase › App Distribution ›
Testeurs et groupes. `firebase` et `just` sont fournis par le flake.

Publication de la bêta Android (signature, Play Console) :
`apps/vamos_cartographie/docs/publier-beta-android.md`.

---

## Scripts melos

Définis dans le `pubspec.yaml` racine (il n'y a pas de `melos.yaml`), à lancer
depuis la racine :

```sh
melos run analyze        # dart analyze sur tous les paquets
melos run test           # dart test là où un test/ existe
melos run generate:all   # build_runner sur tous les paquets éligibles
melos run generate       # build_runner sur un paquet, choisi dans une liste
melos run clean:build    # build_runner clean
```

### Code généré

Trois générateurs tournent ensemble : **ferry_generator2** (GraphQL),
**riverpod_generator** (providers), **freezed** + **json_serializable**
(modèles), **go_router_builder** (routes). Tout ce qui est en `__generated__/`,
`*.g.dart` ou `*.freezed.dart` est produit par eux et ne se modifie pas à la
main : après un changement de requête GraphQL, de provider annoté ou de modèle
freezed, relancer `melos run generate:all`.

Pour rafraîchir le schéma GraphQL depuis un backend qui tourne en local :

```sh
melos run get-graphql-schema
```

---

## Conventions

- `always_use_package_imports` : les imports entre fichiers de la même
  bibliothèque passent par `package:` (voir `analysis_options.yaml`).
- `riverpod_lint` est actif comme plugin de l'analyzer.
- Commentaires et libellés en français, identifiants en anglais.
- Un commit par paquet quand c'est possible ; `git log --oneline -- packages/map_engine/`
  reste alors lisible.
