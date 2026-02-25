# PostgreSQL Performance

Optimisation des performances PostgreSQL avec indexes et configuration.

## Indexes

### B-Tree Index (Défaut)

```sql
-- Index basique
CREATE INDEX idx_email ON users(email);

-- Index unique
CREATE UNIQUE INDEX idx_uuid ON users(uuid);

-- Index composite (ordre important)
CREATE INDEX idx_user_status ON orders(user_id, status);

-- Index partiel (PostgreSQL 8+)
CREATE INDEX idx_active_users ON users(email) WHERE active = true;
```

### GIN Index (JSONB, Arrays)

```sql
-- Pour JSONB
CREATE INDEX idx_metadata ON users USING GIN(metadata);

-- Pour Arrays
CREATE INDEX idx_tags ON posts USING GIN(tags);

-- Options
CREATE INDEX idx_metadata ON users USING GIN(metadata jsonb_path_ops);
```

### BRIN Index

```sql
-- Pour les tables très grandes (moins d'espace)
CREATE INDEX idx_created_at ON orders USING BRIN(created_at);

-- Recommandé pour:
-- Tables avec INSERT ordonné (par date)
-- Colonnes toujours utilisées avec > ou <
```

### Partial Indexes

```sql
-- Index sur un sous-ensemble de lignes
CREATE INDEX idx_active_orders
ON orders(status, created_at)
WHERE status IN ('pending', 'paid');

-- Plus efficace qu'un index complet
```

### Expression Indexes

```sql
-- Index sur une expression
CREATE INDEX idx_lower_email ON users(LOWER(email));

-- Index sur fonction
CREATE INDEX idx_date_trunc ON orders(date_trunc('day', created_at));
```

### Concurrent Index Builds

```sql
-- Sans bloquer les écritures
CREATE INDEX CONCURRENTLY idx_email ON users(email);

-- Reco mmendé pour les tables de production
```

## VACUUM et ANALYZE

### VACUUM

```sql
-- Basique: libère l'espace mort
VACUUM users;

-- FULL: libère l'espace + analyse
VACUUM FULL users;

-- ANALYZE: met à jour les stats
VACUUM ANALYZE users;

-- VERBOSE
VACUUM (VERBOSE, PARALLEL 4) users;

-- Table spécifique
VACUUM (VERBOSE, INDEX_CLEANUP) users;
```

### AUTOVACUUM

```sql
-- Configuration dans postgresql.conf
autovacuum = on
autovacuum_vacuum_scale_factor = 0.2
autovacuum_analyze_scale_factor = 0.1
autovacuum_vacuum_threshold = 1000
```

## EXPLAIN ANALYZE

### Analyser une Requête

```sql
EXPLAIN ANALYZE SELECT * FROM users WHERE email = 'john@example.com';

-- Output important:
-- Seq Scan vs Index Scan (pas d'index utilisé)
-- Index Scan (bon, utilise l'index)
-- Bitmap Index Scan (bon pour multiples conditions)
-- cost (coût estimé)
-- actual time (temps réel)
-- rows (nombre de lignes)
```

### Types de Scan

```sql
-- Seq Scan: Scan complet de la table
-- Index Scan: Scan de l'index
-- Bitmap Index Scan: Scan de l'index avec OR
-- Index Only Scan: Lit uniquement l'index (excellent)
-- Tid Scan: Par ID
```

## Configuration de Performance

### shared_buffers

```ini
# Mémoire partagée pour le cache (25% de RAM)
shared_buffers = 2GB
```

### effective_cache_size

```ini
# Mémoire disponible pour le cache OS (50-75% de RAM)
effective_cache_size = 6GB
```

### work_mem

```ini
# Mémoire pour les opérations de tri (par connexion)
work_mem = 32MB
```

### maintenance_work_mem

```ini
# Mémoire pour VACUUM, CREATE INDEX, etc.
maintenance_work_mem = 512MB
```

### random_page_cost / seq_page_cost

```sql
-- Coût des I/O (à ajuster selon le stockage)
-- SSD: peut baisser random_page_cost
random_page_cost = 1.1  -- défaut
seq_page_cost = 1.0      -- défaut

-- Pour SSD
SET random_page_cost = 1.0;
```

## Requêtes Optimisées

### Utiliser RETURNING

```sql
-- Au lieu de faire 2 requêtes
INSERT INTO users (name) VALUES ('John') RETURNING id;

-- Au lieu de:
INSERT INTO users (name) VALUES ('John');
SELECT currval('users_id_seq');
```

### CTE Materialized

```sql
-- Éviter les évaluations multiples
WITH user_counts AS MATERIALIZED (
    SELECT user_id, COUNT(*) as count
    FROM orders
    GROUP BY user_id
)
SELECT u.*, uc.count
FROM users u
JOIN user_counts uc ON u.id = uc.user_id;
```

### UNION ALL vs UNION

```sql
-- UNION ALL (plus rapide, pas de déduplication)
SELECT name FROM admins
UNION ALL
SELECT name FROM users;

-- UNION (plus lent, déduplique)
SELECT name FROM admins
UNION
SELECT name FROM users;
```

### LIMIT avec curseur

```sql
-- Pagination sans OFFSET pour les grandes tables
SELECT *
FROM orders
WHERE id > :last_seen_id
ORDER BY id
LIMIT 20;
```

## Connection Pooling

### pgBouncer

```ini
# pgbouncer.ini
[databases]
mydb = host=localhost port=5432 dbname=mydb

[pgbouncer]
pool_mode = transaction
max_client_conn = 1000
default_pool_size = 25
```

## Partitioning

### Déterminer quand partitionner

```sql
-- Tables > 10GB
-- Tables avec beaucoup de DELETE/UPDATE sur une plage de temps
-- Tables où les requêtes parcourent toujours une partition

-- Inconvénients:
-- Plus complexe à gérer
-- Pas toujours plus performant
-- À éviter pour les tables < 10GB
```

## Parallel Queries

```sql
-- Activer les requêtes parallèles
SET max_parallel_workers_per_gather = 4;
SET parallel_setup_cost = 100;
SET parallel_tuple_cost = 0.1;

-- Parallel seq scan
SET max_parallel_workers_per_gather = 2;
```

## Monitoring

### pg_stat_activity

```sql
-- Requêtes en cours
SELECT
    pid,
    now() - query_start as duration,
    state,
    query
FROM pg_stat_activity
WHERE state != 'idle'
ORDER BY query_start;

-- Tuer une requête (attention!)
SELECT pg_cancel_backend(pid);
SELECT pg_terminate_backend(pid);
```

### pg_stat_statements

```sql
-- Activer l'extension
CREATE EXTENSION pg_stat_statements;

-- Requêtes les plus lentes
SELECT
    calls,
    total_time,
    mean_time,
    query
FROM pg_stat_statements
ORDER BY mean_time DESC
LIMIT 10;
```

### Table Sizes

```sql
-- Taille des tables
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size,
    pg_total_relation_size(schemaname||'.'||tablename) as bytes
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Taille des indexes
SELECT
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid::regclass)) as size
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY pg_relation_size(indexrelid::regclass) DESC;
```

## Index Usage

```sql
-- Indexes inutilisés
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan as scans
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
AND idx_scan = 0
ORDER BY pg_relation_size(indexrelid::regclass) DESC;

-- Indexes souvent utilisés
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan as scans,
    idx_tup_read as tuples_read,
    idx_tup_fetch as tuples_fetched
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY scans DESC;
```

## Query Optimization

### covering Index

```sql
-- Index qui couvre toutes les colonnes nécessaires
CREATE INDEX idx_covering ON orders(user_id, status, total);

-- Requête qui utilise l'index de couverture
EXPLAIN ANALYZE
SELECT user_id, status, total
FROM orders
WHERE user_id = 1 AND status = 'paid';
```

### Partial Indexes

```sql
-- Pour les requêtes fréquentes sur un sous-ensemble
CREATE INDEX idx_active_users
ON users(email)
WHERE active = true;

-- Plus petit et plus rapide
```

## Slow Query Log

### pg_stat_statements

```sql
-- Configurer
shared_preload_libraries = 'pg_stat_statements'
pg_stat_statements.track = all
```

## Replication

### Streaming Replication

```sql
-- Sur le master
ALTER SYSTEM SET wal_level = replica;
CREATE ROLE replication WITH REPLICATION LOGIN PASSWORD 'password';
ALTER ROLE replication WITH REPLICATION;

-- Sur le standby
standby_mode = 'on'
primary_conninfo = 'host=master port=5432 user=replication'
```

## Best Practices

1. **GIN indexes** pour JSONB/arrays
2. **CONCURRENT** pour créer des indexes en production
3. **VACUUM ANALYZE** régulièrement
4. **EXPLAIN ANALYZE** avant d'optimiser
5. **RETURNING clause** pour éviter les requêtes supplémentaires
6. **Connection pooling** avec pgBouncer
7. **Partitioning** seulement pour les très grandes tables
8. **effective_cache_size** doit être réaliste
9. **work_mem** ajusté selon les besoins (pas trop haut)
10. **autovacuum** activé et configuré
