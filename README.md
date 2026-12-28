# Bakko mobile

Application Flutter (Android, iOS) branchée sur `bakko-api`. Pensée pour les téléphones modestes et les réseaux instables : 6 dépendances, aucune police ni ressource à charger au démarrage.

## Lancer en local (Windows)

Prérequis : Flutter 3.47+, PostgreSQL et `bakko-api` configurés (voir `bakko-api/README.md`).

Copier `config\dev.example.json` en `config\dev.json` et y mettre le `BAKKO_MERCHANT_PREFIX` de `bakko-api\.env`.

Terminal 1, l'API :

```powershell
cd D:\Bakko\bakko-api
.venv\Scripts\python.exe manage.py runserver 127.0.0.1:8000
```

Terminal 2, l'app sur un téléphone USB ou un émulateur :

```powershell
cd D:\Bakko\bakko-mobile
adb reverse tcp:8000 tcp:8000
flutter run --dart-define-from-file=config/dev.json
```

`adb reverse` fait pointer le `127.0.0.1:8000` du téléphone vers le PC : rien à changer dans `DJANGO_ALLOWED_HOSTS`. À refaire après chaque rebranchement.

Si le port 8000 est déjà pris par un autre projet, utiliser 8010 aux trois endroits (runserver, `adb reverse`, `config\dev.json`).

QR de test à afficher à l'écran (générer un QR avec ce texte) :

```
bakko://scan?m=tonton&c=2048&s=test_signature_0001
```

## Tests

```powershell
flutter analyze
flutter test
```

Contre une vraie API locale (écrit dans la base visée : développement seulement) :

```powershell
flutter test test/api_contract_test.dart --dart-define-from-file=config/dev.json
```

## Build release

### 1. Clé de signature (une seule fois)

```powershell
keytool -genkeypair -v -keystore D:\cles\bakko-upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000
```

Puis `android\key.properties` (ignoré par git) :

```
storeFile=D:/cles/bakko-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Sans ce fichier, le bundle sort **non signé** : jamais de repli sur la clé de debug.

### 2. Bundle obfusqué

Copier `config\prod.example.json` en `config\prod.json`, le remplir, puis :

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols --dart-define-from-file=config/prod.json
```

Équivalent sans fichier de config :

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols --dart-define=BAKKO_API_URL=https://VOTRE-API --dart-define=BAKKO_MERCHANT_PREFIX=VOTRE-PREFIXE
```

Résultat : `build\app\outputs\bundle\release\app-release.aab`.

**Archiver `build\symbols` et `build\app\outputs\mapping\release\mapping.txt` pour chaque version publiée** : sans eux, les traces d'erreur sont illisibles (`flutter symbolize -i trace.txt -d build/symbols/app.android-arm64.symbols`).

## Configuration (`--dart-define`)

| Clé | Rôle |
| --- | --- |
| `BAKKO_API_URL` | Adresse de l'API. Obligatoire ; `https://` exigé en release |
| `BAKKO_MERCHANT_PREFIX` | Même valeur que côté API. Vide : l'onglet Boutique n'apparaît pas |
| `BAKKO_CERT_PINS` | Empreintes SHA-256 séparées par des virgules. Vide : pinning désactivé |

Ces valeurs restent lisibles dans le binaire : l'obfuscation renomme le code, elle ne chiffre pas les textes. Le préfixe commerçant n'est donc **pas un secret** ; ce qui protège l'espace boutique, c'est le contrôle du rôle par l'API à chaque appel.

## Architecture

```
lib/main.dart            runApp, rien d'autre
lib/core/config/         variables de build, vérifiées au lancement
lib/core/network/        client dio, intercepteur JWT, session, erreurs, pinning
lib/core/storage/        stockage chiffré (Keystore / Keychain)
lib/core/offline/        file persistante des scans
lib/core/lifecycle/      rafraîchissement coupé en arrière-plan
lib/core/security/       FLAG_SECURE
lib/features/            auth, scan, wallet, payout, merchant, account, catalog
```

### Session

- Accès et refresh dans `flutter_secure_storage` uniquement. Déconnexion : tout le stockage chiffré est vidé, puis le refresh est révoqué côté serveur si le réseau le permet.
- Renouvellement anticipé et unique : bakko-api met en liste noire chaque refresh utilisé, et les routes commerçant répondent 404 (pas 401) à un jeton expiré.
- Refresh refusé : retour à la connexion. Réseau coupé, 429 ou 5xx : session gardée.

### File hors ligne

- Chaque achat est écrit (chiffré) **avant** le premier envoi, avec son `client_uuid`. Les renvois gardent le même : jamais de doublon.
- Reprise au lancement, au retour au premier plan, puis après 5 s, 15 s, 30 s, 1, 2 et 5 min, en respectant le `retry_after` de l'API. **Rien ne part quand l'app est fermée.**
- Refus définitif (scan trop vieux, boutique inconnue…) : affiché dans Gains, à retirer ou réessayer.
- Session expirée : les achats restent, liés à leur compte ; un autre compte qui se connecte les efface sans les envoyer. Déconnexion volontaire : effacés, après avertissement.
- Seuls les scans sont renvoyés automatiquement. Un forfait ou un retrait ne l'est jamais (l'API n'a pas de clé d'idempotence pour eux).

### Certificate pinning

Emplacement unique : `lib/core/network/certificate_pinning.dart`. Pour l'activer, calculer l'empreinte (Git Bash) :

```bash
openssl s_client -connect VOTRE-API:443 -servername VOTRE-API </dev/null | openssl x509 -outform DER | openssl dgst -sha256
```

L'empreinte est celle du certificat du serveur : elle change à **chaque renouvellement** (90 jours ou moins avec Let's Encrypt). Une app publiée sans la nouvelle empreinte ne se connecte plus. N'activer qu'avec un certificat dont le renouvellement est maîtrisé, et toujours publier l'empreinte suivante à l'avance.
