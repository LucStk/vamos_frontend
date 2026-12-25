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

# Le tag Git qui marque le commit publié, ex. v0.2.0+3.
tag := "v" + version

_default:
    @just --list

# Construit, envoie sur Play Console, pose le tag, puis annonce la version à l'app.
android-publish track="internal": _android-check android-build (android-play track) android-tag android-announce

# Construit l'APK, l'envoie aux groupes de testeurs Firebase, puis pose le tag.
android-firebase groups $notes="": _android-check android-apk && android-tag
    firebase appdistribution:distribute "{{apk}}" \
        --app 1:739090102720:android:21b90cd8ecf5e22f0af025 \
        --groups "{{groups}}" --release-notes "$notes"

# Avant d'envoyer : le tag doit désigner exactement le code publié.
_android-check:
    #!/usr/bin/env bash
    set -euo pipefail
    git diff --quiet HEAD || {
        echo "Modifications non commitées : commite-les, sinon {{tag}} ne désignerait pas le code publié." >&2
        exit 1
    }
    tagged="$(git rev-parse -q --verify "refs/tags/{{tag}}^{commit}" || true)"
    [[ -z "$tagged" || "$tagged" == "$(git rev-parse HEAD)" ]] || {
        echo "{{tag}} marque déjà un autre commit : augmente version: dans pubspec.yaml." >&2
        exit 1
    }

# Marque le commit courant du tag de sa version et l'envoie sur GitHub.
android-tag: _android-check
    #!/usr/bin/env bash
    set -euo pipefail
    git rev-parse -q --verify "refs/tags/{{tag}}" >/dev/null || git tag -a "{{tag}}" -m "Android {{version}}"
    remote="$(git config "branch.$(git branch --show-current).remote" || echo origin)"
    git push "$remote" "refs/tags/{{tag}}"

# Construit l'AAB (Play) et l'APK arm64 (téléchargement direct).
android-build: android-apk
    cd "{{app}}" && flutter build appbundle --dart-define-from-file=env/release.env

# Construit l'APK arm64 seul.
android-apk:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{app}}"
    # Sans key.properties, Gradle signerait avec la clé de debug.
    for file in android/key.properties env/release.env; do
        [[ -f "$file" ]] || { echo "Manquant : {{app}}/$file" >&2; exit 1; }
    done
    echo "→ Version {{version}}"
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
