# PostgreSQL 16+ Overview

Vue d'ensemble de PostgreSQL 16 avec ses fonctionnalités avancées.

## Nouveautés PostgreSQL 16

### SQL/JSON JSON_TABLE

```sql
-- Convertir JSONB en table
SELECT * FROM JSON_TABLE(
    '{"users": [{"name": "John"}, {"name": "Jane"}]}',
    '$.users[*]' COLUMNS(
        name TEXT PATH '$.name'
    )
);
```

### Enhanced Security

```sql
-- New in PostgreSQL 16: psql commands
\conninfo        -- Show connection info
\gexec           -- Execute and substitute results
\warn            -- Show warnings
```

### Performance Improvements```sql
-- Parallel VACUUM
VACUUM (VERBOSE, PARALLEL 4) users;

-- Improved statistics
ANALYZE users;
```

## Types de Données PostgreSQL

### Numériques

```sql
SMALLINT          -- 2 bytes, -32768 to +32767
INTEGER           -- 4 bytes, -2^31 to +2^31-1
BIGINT            -- 8 bytes, -2^63 to +2^63-1
DECIMAL(p, s)     -- Précision exacte
REAL              -- float (6 décimales)
DOUBLE PRECISION  -- float (15 décimales)
SERIAL            -- Auto-increment INT
BIGSERIAL         -- Auto-increment BIGINT
```

### Strings

```sqlCHAR(n)          -- Fixed length
VARCHAR(n)        -- Variable length (max = text)
TEXT              -- Variable length sans limite
BYTEA             -- Données binaires
```

### Date/Heure

```sql
DATE              -- YYYY-MM-DD
TIME              -- HH:MM:SS
TIMESTAMP         -- YYYY-MM-DD HH:MM:SS
TIMESTAMPTZ       -- Avec timezone (recommandé)
INTERVAL          -- Durée
```

### Booléen

```sqlBOOLEAN           -- TRUE, FALSE, NULL
```

### UUID (Natif)

```sql
-- Générer un UUID
uuid_generate_v1()  -- Time-based
uuid_generate_v4()  -- Random
gen_random_uuid()  -- Alias pour v4 (pgcrypto extension)
```

### JSON

```sql
JSON              -- Stocké comme texte (plus lent)
JSONB             -- Stocké en binaire (plus rapide, indexable)
```

### Arrays

```sql
TEXT[]            -- Array de text
INTEGER[]         -- Array d'entiers
```

### Types Spéciaux

```sql
-- Réseaux
INET              -- Adresse IP
CIDR              -- Réseau IP

-- Géométrie (PostGIS)
POINT             -- Point (x, y)
LINE              -- Ligne
POLYGON           -- Polygone

-- Full-text search
TSVECTOR          -- Texte pour recherche
TSQUERY           -- Requête pour recherche
```

## Extensions

### Extensions Courantes

```sql
-- Activer une extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";      -- UUIDs
CREATE EXTENSION IF NOT EXISTS "pgcrypto";       -- Cryptographie
CREATE EXTENSION IF NOT EXISTS "hstore";         -- Key-value
CREATE EXTENSION IF NOT EXISTS "pg_trgm";        -- Trigram (fuzzy search)
CREATE EXTENSION IF NOT EXISTS "unaccent";       -- Supprimer les accents
CREATE EXTENSION IF NOT EXISTS "postgis";        -- Géométrie (spatial)

-- Lister les extensions
SELECT * FROM pg_extension;
```

### pgcrypto (Cryptographie)

```sql
-- Hash
digest('hello', 'sha256');
hmac('hello', 'secret', 'sha256');

-- Cryptage
pgp_sym_encrypt('data', 'password');
pgp_sym_decrypt(data, 'password');

-- UUID
uuid_generate_v1();
uuid_generate_v4();

-- Password hash
crypt('password', gen_salt('bf'));
```

## Fonctions

### String

```sql
-- Position et extraction
POSITION('world' IN 'hello world');
SUBSTRING('hello world' FROM 1 FOR 5);
LEFT('hello', 2);
RIGHT('hello', 3);

-- Split
string_to_array('a,b,c', ',');
array_to_string(ARRAY[1, 2, 3], ',');

-- Regex
regexp_matches('hello world', 'world');
regexp_replace('hello world', 'world', 'postgres');
```

### Date/Heure

```sql
-- Current date/time
NOW();
CURRENT_DATE;
CURRENT_TIME;
CURRENT_TIMESTAMP;

-- Conversions
NOW()::DATE;
NOW()::TIME;
DATE_TRUNC('day', NOW());  -- Tronque à la journée

-- Calculs
NOW() + INTERVAL '1 day';
NOW() - INTERVAL '1 hour';
AGE(timestamp1, timestamp2);  -- Intervalle entre deux dates

-- Extraction
EXTRACT(YEAR FROM NOW());
EXTRACT(MONTH FROM NOW());
```

### Aggregate

```sql
COUNT(*)
COUNT(column)
SUM(column)
AVG(column)
MIN(column)
MAX(column)

-- DISTINCT
COUNT(DISTINCT column)
ARRAY_AGG(DISTINCT column)  -- Agréger en array
STRING_AGG(column, ',')     -- Agréger en string
```

## Connexions

### psql Commands

```bash
# Se connecter
psql -U username -d database

# Exécuter un fichier
psql -U username -d database -f file.sql

# Commandes psql
\l                    -- Lister les bases de données
\dt                   -- Lister les tables
\d table_name         -- Décrire une table
\du                   -- Lister les utilisateurs
\dn                   -- Lister les schémas
\df                   -- Lister les fonctions
\dv                   -- Lister les vues
\i file.sql           -- Exécuter un fichier
\o output.txt         -- Sauvegarder le résultat
\a                    -- Alignement
\x                    -- Affichage étendu
\q                    -- Quitter
```

### Configuration

```ini
# postgresql.conf
listen_addresses = '*'
max_connections = 100
shared_buffers = 256MB
effective_cache_size = 1GB
work_mem = 16MB
maintenance_work_mem = 256MB

# Logging
logging_collector = on
log_destination = 'stderr'
log_line_prefix = '%t [%p]: [%l-1] user=%u,db=%d,app=%a,client=%h '
log_statement = mod  # none, ddl, mod, all
```

## Schémas

### Public vs Custom Schemas

```sql
-- Par défaut, tables vont dans 'public'
CREATE TABLE users (...);

-- Créer un schéma
CREATE SCHEMA app;

-- Créer une table dans un schéma
CREATE TABLE app.users (...);

-- Recherche de schéma
SET search_path TO app, public;

-- Cross-schema query
SELECT * FROM app.users;
```

## Privileges

### GRANT

```sql
-- Privilèges basiques
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE users TO user;
GRANT ALL PRIVILEGES ON TABLE users TO admin;

-- Privilèges schéma
GRANT ALL ON SCHEMA public TO user;

-- Privilèges base de données
GRANT ALL PRIVILEGES ON DATABASE mydb TO user;
```

### Rôles

```sql
-- Créer un rôle
CREATE ROLE app_user WITH LOGIN PASSWORD 'password';

-- Accorder des privilèges
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_user;

-- Rôles de groupe
CREATE ROLE app_admin;
GRANT app_admin TO user1;
```

## Transactions

```sql
-- Transaction basique
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;

-- En cas d'erreur
ROLLBACK;

-- Isolation levels
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
```

## Backup et Restore

### pg_dump

```bash
# Toutes les bases
pg_dumpall > backup.sql

# Une base de données
pg_dump mydb > backup.sql

# Schéma seulement
pg_dump -s mydb > schema.sql

# Données seulement
pg_dump -a mydb > data.sql

# Format custom
pg_dump -Fc mydb > mydb.dump

# Restore
psql mydb < backup.sql
pg_restore -d mydb mydb.dump
```

## Monitoring

### vues Système

```sql
-- Activité des requêtes
SELECT * FROM pg_stat_activity WHERE state = 'active';

-- Statistiques des tables
SELECT * FROM pg_stat_user_tables;

-- Taille des tables
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Replication
SELECT * FROM pg_stat_replication;
```

## Best Practices

1. **TIMESTAMPTZ** pour les dates (timezone-aware)
2. **JSONB** pour le JSON (indexable)
3. **VARCHAR sans limite** (PostgreSQL optimise comme TEXT)
4. **BIGSERIAL** pour les IDs
5. **Extensions** pour les fonctionnalités spéciales
6. **VACUUM** régulier pour les tables modifiées
7. **EXPLAIN ANALYZE** pour analyser les requêtes
8. **CONTRIBUT** extensions pour les fonctionnalités avancées
