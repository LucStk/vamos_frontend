# Publication Android. Préparation (clés, comptes) :
# apps/vamos_cartographie/docs/publier-beta-android.md

app := justfile_directory() / "apps/vamos_cartographie"
aab := app / "build/app/outputs/bundle/release/app-release.aab"
apk := app / "build/app/outputs/flutter-apk/app-release.apk"

# Dépôt vamos_backend, dont le `.env` désigne le bucket où va l'annonce.
backend := env("VAMOS_BACKEND", justfile_directory() / "../vamos_backend")

# Compte de service Google Play (jamais commité).
play_key := env("SUPPLY_JSON_KEY", app / "android/play-service-account.json")

# `version: 0.2.0+3` dans pubspec.yaml : nom 0.2.0, build 3.
version := `sed -n 's/^version: *//p' apps/vamos_cartographie/pubspec.yaml`
version_name := replace_regex(version, '\+.*', '')
version_build := replace_regex(version, '.*\+', '')

_default:
    @just --list

# Construit, envoie sur Play Console, puis annonce la version à l'app.
android-publish track="internal": android-build (android-play track) android-announce

# Construit l'AAB (Play) et l'APK arm64 (téléchargement direct).
android-build:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{app}}"
    # Sans key.properties, Gradle signerait avec la clé de debug.
    for file in android/key.properties env/release.env; do
        [[ -f "$file" ]] || { echo "Manquant : {{app}}/$file" >&2; exit 1; }
    done
    echo "→ Version {{version}}"
    flutter build appbundle --dart-define-from-file=env/release.env
    # Pas de --split-per-abi : il ajoute 2000 au numéro de build arm64, et
    # l'app ne verrait plus jamais de version plus récente que la sienne.
    flutter build apk --target-platform android-arm64 --dart-define-from-file=env/release.env

# Envoie l'AAB déjà construit sur une piste Play : internal, alpha, beta, production.
android-play track="internal":
    fastlane supply --aab "{{aab}}" --track "{{track}}" \
        --package_name com.OTRA.app --json_key "{{play_key}}" \
        --skip_upload_metadata true --skip_upload_changelogs true \
        --skip_upload_images true --skip_upload_screenshots true

# Envoie l'APK déjà construit dans le bucket et met à jour ce que lit RELEASE_URL.
android-announce:
    #!/usr/bin/env bash
    set -euo pipefail
    url="$(sed -n 's/^RELEASE_URL=//p' "{{app}}/env/release.env")"
    [[ -n "$url" ]] || { echo "RELEASE_URL absent de env/release.env" >&2; exit 1; }
    cd "{{backend}}"
    nix develop -c just android-release "{{apk}}" "{{version_build}}" "{{version_name}}"
    # Le `.env` du backend peut viser un autre bucket (le S3 local) que l'app.
    curl -fsS "$url" | grep -q '"build": {{version_build}},' || {
        echo "$url n'annonce pas le build {{version_build}} : le .env de {{backend}} vise-t-il le bucket de prod ?" >&2
        exit 1
    }
    echo "→ $url annonce {{version}}"
