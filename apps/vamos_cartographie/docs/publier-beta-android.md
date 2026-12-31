# Publier la bêta Android

Ce que le dépôt fait déjà : `applicationId` `com.OTRA.app`, nom « OTRA »,
version `0.1.0+1`, permission `INTERNET` en release, signature lue dans
`android/key.properties` (non commité), modèle de configuration
`env/example.env`.

Ce qui te revient : la clé de signature, le `env/release.env`, les comptes.

## 1. Une seule fois : la clé de signature

```bash
keytool -genkey -v -keystore ~/vamos-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Puis `apps/vamos_cartographie/android/key.properties` :

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/home/toi/vamos-upload.jks
```

Sauvegarde le `.jks` et ses mots de passe hors de la machine (gestionnaire de
mots de passe). Avec Play App Signing (par défaut), c'est une clé d'envoi :
perdue, Google peut la réinitialiser. Pour un APK distribué hors Play, elle
est irremplaçable : sans elle, plus de mise à jour possible.

`key.properties`, `*.jks` et `*.keystore` sont déjà dans `android/.gitignore`.

## 2. À chaque version : construire

```bash
cd apps/vamos_cartographie
# Une fois : cp env/example.env env/release.env, puis remplir (BACKEND_URL,
# SUPABASE_*, TERRITORIES_URL, RELEASE_URL de prod).
flutter build appbundle --dart-define-from-file=env/release.env            # Play Console -> build/app/outputs/bundle/release/app-release.aab
flutter build apk --split-per-abi --dart-define-from-file=env/release.env  # APK direct   -> build/app/outputs/flutter-apk/
```

Avant chaque nouvel envoi, augmente le nombre après le `+` dans
`pubspec.yaml` (`0.1.0+2`, `+3`…) : Play refuse deux fois le même.

À vérifier une fois :

- `TERRITORIES_URL` s'ouvre dans un navigateur (le bucket doit être public
  et `just territories` lancé sur le serveur).
- Supabase › Authentication › URL Configuration : le « Site URL » n'est pas
  `localhost`, sinon le lien de confirmation d'e-mail des testeurs mène nulle
  part. Ou désactive la confirmation d'e-mail le temps de la bêta.
- L'icône vient de `assets/icon/`. Après avoir changé une image, lance
  `dart run flutter_launcher_icons` et commite les fichiers générés dans
  `android/app/src/main/res/` : `flutter build` ne le fait pas.

## 3. Voie recommandée : Play Console, test interne

1. Crée un compte sur <https://play.google.com/console> (25 $ une fois,
   vérification d'identité de quelques jours).
2. « Créer une application » : nom OTRA, application, gratuite.
3. Tester › Tests internes › Testeurs : une liste d'adresses Gmail (jusqu'à
   100).
4. Créer une release › envoyer `app-release.aab` › publier. Pas d'examen
   long : disponible en quelques minutes.
5. Envoie aux testeurs le lien d'adhésion affiché sur la page : ils
   l'acceptent, puis installent depuis le Play Store, avec les mises à jour
   automatiques.

Play demande aussi, avant la première release : une politique de
confidentialité (URL publique), la fiche « Sécurité des données » (l'app
collecte e-mail, position, photos) et la classification du contenu.

**Plus tard, vers la production** : un compte personnel récent doit d'abord
faire tourner un **test fermé** avec au moins 12 testeurs inscrits pendant
14 jours d'affilée avant de pouvoir demander l'accès à la production. Le test
interne ne compte pas : lance le test fermé dès que tu as tes 12 personnes.

### Publier en une commande

À faire une fois :

1. Envoie le tout premier AAB à la main (étapes ci-dessus) : l'API de Play
   refuse une app qui n'a encore jamais rien reçu.
2. Dans Google Cloud, active « Google Play Android Developer API », crée un
   compte de service et télécharge sa clé JSON dans
   `android/play-service-account.json` (ignoré par Git).
3. Play Console › Utilisateurs et autorisations : invite l'adresse du compte
   de service, avec le droit de publier sur les pistes de test.
4. `RELEASE_URL` est rempli dans `env/release.env`, et `vamos_backend` est
   cloné à côté de ce dépôt (sinon `VAMOS_BACKEND=<chemin>`), avec un `.env`
   dont les `S3_*` visent le bucket de prod.

Puis, à chaque version, augmente `version:` dans `pubspec.yaml`, commite et
lance, à la racine du dépôt :

```bash
just android-publish          # piste internal ; sinon : just android-publish beta
```

La recette construit l'AAB et l'APK, envoie l'AAB sur Play, marque le commit
publié d'un tag Git (`v0.1.2+7`) poussé sur GitHub, puis envoie l'APK dans le
bucket et vérifie que `RELEASE_URL` annonce bien le nouveau build. Si une étape
échoue, reprends à celle-ci : `just android-play`, `just android-tag`,
`just android-announce`.

Tant que l'app est en brouillon sur Play, il faut
`SUPPLY_RELEASE_STATUS=draft just android-publish`, puis valider la release
dans la console.

## 4. Alternatives sans Play

**Firebase App Distribution** (gratuit) : crée un projet Firebase, ajoute une
app Android `com.OTRA.app`, puis Console › App Distribution › glisse
l'APK ou l'AAB et invite par e-mail. Les testeurs installent l'app « App
Tester » qui gère les mises à jour. Pratique pour aller vite, sans compte
Play.

**APK direct** : envoie `app-arm64-v8a-release.apk` (la quasi-totalité des
téléphones récents) par lien. Le testeur doit autoriser « Installer des
applis inconnues ». Pas de mise à jour automatique. Google impose
progressivement la vérification des développeurs même hors Play (d'abord
Brésil, Indonésie, Singapour, Thaïlande à partir de septembre 2026, ailleurs
en 2027) : cette voie est un dépannage, pas une solution durable.
