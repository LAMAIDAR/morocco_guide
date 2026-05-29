# Morocco Guide

Application Flutter pour guide touristique du Maroc, maintenant branchée sur un backend Express local.

## Architecture

- Flutter UI dans `lib/`
- Backend Express dans `server/`
- Stockage local des données dans `server/data/db.json`
- Uploads fichiers dans `server/uploads/`

## Prérequis

- Flutter SDK 3.10+ 
- Node.js 20+ (pour le backend Express)
- Android Studio / VS Code

## Lancement local

### 1. Démarrer le backend Express

```bat
cd /d C:\Users\info\Documents\morocco_guide\server
copy .env.example .env
npm install
npm run start
```

Le serveur doit afficher :

```text
Express API listening on http://localhost:8080
```

### 2. Démarrer l’app Flutter

Dans un autre terminal :

```bat
cd /d C:\Users\info\Documents\morocco_guide
flutter pub get
flutter run -d chrome
```

### 3. Charger les données de démonstration

Dans le terminal du backend :

```bat
cd /d C:\Users\info\Documents\morocco_guide\server
npm run seed
```

Comptes de test :

- Admin: `admin@morocco.guide` / `Admin123!`
- Utilisateur: `salma@example.com` / `User123!`

## Variables d’environnement backend

Fichier `server/.env` :

```env
PORT=8080
BASE_URL=http://localhost:8080
JWT_SECRET=change-this-in-production
ALLOWED_ORIGINS=http://localhost:8080,http://localhost:58999
SMTP_HOST=smtp.example.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your-smtp-user@example.com
SMTP_PASS=your-smtp-password
SMTP_FROM=Morocco Guide <no-reply@morocco.guide>
```

Les emails de réinitialisation et de confirmation de mot de passe nécessitent un vrai serveur SMTP. Sans ces variables, le backend renverra une erreur au lieu de simuler un envoi.

### Configuration SMTP rapide

#### Gmail

1. Active la validation en 2 étapes sur ton compte Google.
2. Crée un mot de passe d'application Gmail.
3. Renseigne le `server/.env` comme ceci :

```env
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=tonadresse@gmail.com
SMTP_PASS=mot_de_passe_application_gmail
SMTP_FROM=Morocco Guide <tonadresse@gmail.com>
```

#### Outlook / Microsoft 365

```env
SMTP_HOST=smtp.office365.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=tonadresse@outlook.com
SMTP_PASS=ton_mot_de_passe_smtp
SMTP_FROM=Morocco Guide <tonadresse@outlook.com>
```

Après modification de `server/.env`, redémarre le backend puis teste "mot de passe oublié" depuis l’écran de connexion.

## Commandes utiles

Vérifier le code Flutter :

```bat
flutter analyze
```

Lancer les tests Flutter :

```bat
flutter test
```

Construire la version web :

```bat
flutter build web --release
```

## Backend Express

Le backend fournit :

- `POST /auth/register`, `POST /auth/login`, `POST /auth/logout`
- `GET /me`, `PATCH /me`, `PATCH /me/change-password`, `POST /me/verify-email`
- `GET /cities`, `GET /places`, `GET /reviews`
- `POST /admin/cities`, `PUT /admin/cities/:id`, `DELETE /admin/cities/:id`
- `POST /admin/places`, `PUT /admin/places/:id`, `DELETE /admin/places/:id`
- `GET /admin/users`, `PATCH /admin/users/:id/role`, `DELETE /admin/users/:id`
- `POST /uploads` pour les images

## Structure du projet

- `lib/screens/` - écrans UI
- `lib/services/` - client API et logique métier
- `lib/models/` - modèles Dart
- `lib/routes/` - routage de l’application
- `server/` - backend Express
- `test/` - tests Flutter
