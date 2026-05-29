# Morocco Guide Express backend

Ce backend fournit la couche serveur de l application via une API Express locale.
Il stocke les données dans `server/data/db.json` et les fichiers uploadés dans `server/uploads/`.

## Installation

1. Copier les variables d’environnement :

```bat
copy .env.example .env
```

2. Installer les dépendances :

```bat
npm install
```

3. Démarrer le serveur :

```bat
npm run start
```

Le serveur doit afficher :

```text
Express API listening on http://localhost:8080
```

## Seed des données de démo

Pour remplir la base locale avec un admin, un utilisateur et des villes/lieux de démonstration :

```bat
npm run seed
```

Pour remplacer les données existantes :

```bat
npm run seed -- --overwrite
```

Comptes de test :

- Admin: `admin@morocco.guide` / `Admin123!`
- Utilisateur: `salma@example.com` / `User123!`

## Variables d’environnement

```env
PORT=8080
BASE_URL=http://localhost:8080
JWT_SECRET=change-this-in-production
ALLOWED_ORIGINS=http://localhost:8080,http://localhost:58999
```

## Exemple d’upload

```bash
curl -X POST http://localhost:8080/uploads \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "file=@/path/to/photo.jpg" \
  -F "folder=profiles/USERID"
```

Réponse attendue :

```json
{ "url": "http://localhost:8080/uploads/profiles/...jpg", "path": "profiles/...jpg" }
```

## Sécurité

- En production, remplace la base JSON locale par PostgreSQL.
- Restreins `ALLOWED_ORIGINS`.
- Protège les tokens JWT et n’expose jamais `JWT_SECRET` côté client.
