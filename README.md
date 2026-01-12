<<<<<<< HEAD
# 🏠 Système de gestion des problèmes résidentiels

## 📋 Prérequis

- Python 3.10+
- Docker Desktop (avec PostgreSQL)
- VS Code (recommandé)

## Installation et lancement

### 1. Préparer l'environnement virtuel Python

Ouvrir un terminal dans VS Code et exécuter :

```bash
# Créer l'environnement virtuel
python -m venv .venv

# Activer l'environnement virtuel
# Sur Windows (PowerShell) :
.venv\Scripts\Activate.ps1

# Sur Windows (CMD) :
.venv\Scripts\activate.bat

# Sur Mac/Linux :
source .venv/bin/activate
```

### 2. Installer les dépendances

```bash
pip install streamlit pandas sqlalchemy psycopg2-binary
```

### 3. Lancer la base de données PostgreSQL (Docker)

```bash
# Démarrer le conteneur PostgreSQL
docker run --name buildings_postgres -e POSTGRES_USER=admin -e POSTGRES_PASSWORD=admin -e POSTGRES_DB=buildings_db -p 5432:5432 -d postgres:13

# Vérifier que le conteneur tourne
docker ps
```

### 4. Créer le schéma de la base de données

```bash
# Exécuter le script de création des tables
Get-Content database_buildings.sql | docker exec -i buildings_postgres psql -U admin -d buildings_db
```

### 5. Insérer les données de test (seed)

```bash
# Charger les données de démonstration
Get-Content seed_buildings.sql | docker exec -i buildings_postgres psql -U admin -d buildings_db
```

### 6. Configurer la variable d'environnement

```bash
# Sur Windows (PowerShell) :
$env:DATABASE_URL="postgresql+psycopg2://admin:admin@localhost:5432/buildings_db"

# Sur Windows (CMD) :
set DATABASE_URL=postgresql+psycopg2://admin:admin@localhost:5432/buildings_db

# Sur Mac/Linux :
export DATABASE_URL="postgresql+psycopg2://admin:admin@localhost:5432/buildings_db"
```

**OU** créer un fichier `.env` à la racine du projet :

```env
DATABASE_URL=postgresql+psycopg2://admin:admin@localhost:5432/buildings_db
```

### 7. Lancer l'application Streamlit

```bash
streamlit run app.py
```

L'application s'ouvre automatiquement dans votre navigateur à l'adresse : `http://localhost:8501`

## 🔧 Commandes utiles

### Gestion du conteneur Docker

```bash
# Arrêter le conteneur
docker stop buildings_postgres

# Redémarrer le conteneur
docker start buildings_postgres

# Supprimer le conteneur (attention : supprime les données !)
docker rm -f buildings_postgres

# Se connecter au conteneur pour exécuter des commandes SQL
docker exec -it buildings_postgres psql -U admin -d buildings_db
```

### Commandes SQL utiles dans le conteneur

Une fois connecté avec `docker exec -it` :

```sql
-- Lister toutes les tables
\dt

-- Voir le contenu d'une table
SELECT * FROM tickets;

-- Compter les tickets par statut
SELECT status, COUNT(*) FROM tickets GROUP BY status;

-- Quitter psql
\q
```

### Re-seeder la base de données

Si vous voulez remettre les données à zéro :

```bash
# Recharger le seed (supprime toutes les données actuelles)
Get-Content seed_buildings.sql | docker exec -i buildings_postgres psql -U admin -d buildings_db
```

## 📁 Structure du projet

```
PROJET/
│
├── app.py                      # Application Streamlit principale
├── db.py                       # Connexion à la base de données
├── database_buildings.sql      # Schéma de la base de données
├── seed_buildings.sql          # Données de test
├── README.md                   # Ce fichier
│
└── .venv/                      # Environnement virtuel Python (ignoré par Git)
```

## 🎭 Rôles disponibles dans l'application

L'application simule 4 types d'utilisateurs :

1. **Admin** - Accès complet à tous les tickets et fonctionnalités
2. **Manager** - Accès complet à tous les tickets et fonctionnalités
3. **Locataire** - Voir uniquement ses propres tickets
4. **Entreprise** - Voir uniquement les tickets qui lui sont assignés

## 🐛 Dépannage

### Erreur "DATABASE_URL manquant"
➡️ Vérifier que la variable d'environnement `DATABASE_URL` est bien définie

### Erreur de connexion à PostgreSQL
➡️ Vérifier que Docker Desktop est lancé et que le conteneur `buildings_postgres` est actif avec `docker ps`

### Le conteneur ne démarre pas
➡️ Vérifier qu'aucun autre service n'utilise le port 5432 :
```bash
# Windows
netstat -ano | findstr :5432

# Mac/Linux
lsof 
=======
# Project_DB_buldings_issue_management
Projet Génie Logiciel + DB relationnelles
>>>>>>> c3cd53d53b67d334adf670d34fbb41de44cc3368
