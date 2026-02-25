# MySQL Performance

Guide pour optimiser les performances MySQL avec les index et les requêtes.

## Indexes

### Règles pour les Indexes

**Quand indexer:**
- Colonnes utilisées dans WHERE, JOIN, ORDER BY
- Colonnes fréquemment filtrées
- Colonnes de tri

**Quand NE PAS indexer:**
- Tables petites (< 1000 lignes)
- Colonnes avec peu de valeurs (BOOL, ENUM petit)
- Colonnes souvent mises à jour
- Colonnes dans des SELECT trop fréquents

### Types d'Index

```sql
-- B-Tree Index (défaut, le plus courant)
CREATE INDEX idx_email ON users(email);

-- Unique Index
CREATE UNIQUE INDEX idx_uuid ON users(uuid);

-- Composite Index (ordre important!)
CREATE INDEX idx_user_status ON orders(user_id, status);
-- Utile pour: WHERE user_id = ? AND status = ?
-- Utile pour: WHERE user_id = ? ORDER BY status

-- Prefix Index (pour longs textes)
CREATE INDEX idx_content_prefix ON articles(content(100));

-- Full-Text Index
CREATE FULLTEXT INDEX idx_content ON articles(title, content);

-- Spatial Index
CREATE SPATIAL INDEX idx_location ON places(location);
```

### Ordre des Colonnes dans Index Composites

```sql
-- Mauvais: status avant user_id
CREATE INDEX idx_status_user ON orders(status, user_id);
-- ❌ Pas optimisé pour: WHERE user_id = ? AND status = ?

-- Bon: user_id avant status
CREATE INDEX idx_user_status ON orders(user_id, status);
-- ✅ Optimisé pour: WHERE user_id = ? AND status = ?
-- ✅ Optimisé pour: WHERE user_id = ? ORDER BY status
```

### Index de Couverture

```sql
-- Index qui couvre toutes les colonnes de la requête
CREATE INDEX idx_covering ON orders(user_id, status, created_at);

-- Requête qui utilise l'index de couverture
SELECT user_id, status, created_at
FROM orders
WHERE user_id = ? AND status = ?;
-- ✅ Peut lire uniquement depuis l'index, pas besoin de lire la table
```

### Functional Index (MySQL 8.0.13+)

```sql
-- Index sur une partie de colonne ou expression
CREATE INDEX idx_lower_email ON users((LOWER(email)));

-- Index sur colonne générée
CREATE INDEX idx_full_name ON users((CONCAT(first_name, ' ', last_name)));
```

### Invisible Indexes (MySQL 8.0+)

```sql
-- Créer un index invisible (pour tester)
CREATE INDEX idx_test ON users(email) INVISIBLE;

-- Rendre visible
ALTER TABLE users ALTER INDEX idx_test VISIBLE;

-- Supprimer si pas utile
DROP INDEX idx_test ON users;
```

### Voir les Indexes

```sql
-- Lister les indexes d'une table
SHOW INDEX FROM users;

-- Voir les indexes utilisés
EXPLAIN SELECT * FROM users WHERE email = 'john@example.com';
```

## EXPLAIN

### Analyser les Requêtes

```sql
EXPLAIN SELECT * FROM users WHERE email = 'john@example.com';

-- Output important:
-- type: ALL (mauvais), index (bon), range (ok)
-- possible_keys: indexes qui pourraient être utilisés
-- key: index réellement utilisé
-- rows: nombre estimé de lignes lues
-- Extra: Using index, Using where, Using filesort (mauvais)
```

### Types d'Access

```sql
-- type dans EXPLAIN:
-- ALL          - Scan complet (mauvais)
-- index        - Scan complet de l'index (mauvais)
-- range        - Scan d'une range (ok)
-- index_merge  - Union de plusieurs indexes
-- ref          - Accès par index avec égalité (bon)
-- eq_ref       - Comme ref mais avec UNIQUE (très bon)
-- const        - Une seule ligne (excellent)
```

### Using filesort, Using temporary

```sql
-- À éviter: Using filesort
EXPLAIN SELECT * FROM users ORDER BY name;

-- Solution: Ajouter un index sur name
CREATE INDEX idx_name ON users(name);

-- À éviter: Using temporary
EXPLAIN SELECT DISTINCT status FROM orders;

-- Solution: Ajouter un index sur status
CREATE INDEX idx_status ON orders(status);
```

## Optimisation de Requêtes

### SELECT *

```sql
-- ❌ Mauvais: lit toutes les colonnes
SELECT * FROM users;

-- ✅ Bon: sélectionne seulement les colonnes nécessaires
SELECT id, name, email FROM users;
```

### Sous-requêtes vs JOINs

```sql
-- ❌ Mauvais: sous-requête dans SELECT
SELECT
    u.*,
    (SELECT COUNT(*) FROM orders WHERE user_id = u.id) as order_count
FROM users u;

-- ✅ Bon: JOIN avec GROUP BY
SELECT
    u.*,
    COUNT(o.id) as order_count
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id;
```

### EXISTS vs COUNT

```sql
-- ❌ Mauvais: COUNT pour vérifier l'existence
SELECT COUNT(*) FROM orders WHERE user_id = ?;
-- Puis vérifier si > 0

-- ✅ Bon: EXISTS (s'arrête à la première trouvée)
SELECT EXISTS(SELECT 1 FROM orders WHERE user_id = ?);
```

### IN vs JOIN pour petites listes

```sql
-- Pour une petite liste (< 1000)
SELECT * FROM users WHERE id IN (1, 2, 3, 4, 5);

-- Pour une grande liste, JOIN est mieux
SELECT u.* FROM users u
JOIN (SELECT 1 as id UNION ALL SELECT 2 ...) as ids ON u.id = ids.id;
```

### LIMIT avec OFFSET

```sql
-- ❌ Mauvais pour les grandes offsets
SELECT * FROM orders LIMIT 10000, 20;
-- Doit lire 10020 lignes

-- ✅ Bon: Utiliser le "seek method" (cursor pagination)
SELECT * FROM orders
WHERE id > ? -- Dernier ID de la page précédente
ORDER BY id
LIMIT 20;
```

## Optimisation de Schéma

### Types de Données Appropriés

```sql
-- ❌ Mauvais: trop grand
INT UNSIGNED               -- Jusqu'à 4 milliards (souvent trop)

-- ✅ Bon: adapter à la taille
TINYINT UNSIGNED           -- 0-255 (status, flags)
SMALLINT UNSIGNED          -- 0-65535 (petits IDs)
INT UNSIGNED               -- 0-4 milliards (IDs standards)
BIGINT UNSIGNED            -- Pour Laravel (gros IDs)

-- ❌ Mauvais: VARCHAR trop grand
VARCHAR(255) pour un email qui fait max 100 chars

-- ✅ Bon: taille appropriée
VARCHAR(255)               -- Flexible, mais index sur 100
VARCHAR(100)               -- Pour les noms courts
```

### Normalisation vs Dénormalisation

```sql
-- Normalisé (3NF) pour l'intégrité
users (id, name, email)
orders (id, user_id, status, created_at)
order_items (id, order_id, product_id, quantity, price)

-- Dénormalisé pour la performance (cache)
posts (id, user_id, title, comments_count, views_count)
-- comments_count est redondant mais évite un COUNT
```

### Partitionnement

```sql
-- Partitionner une grosse table par date
CREATE TABLE logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    message TEXT
) PARTITION BY RANGE (YEAR(created_at)) (
    PARTITION p2023 VALUES LESS THAN (2024),
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p2025 VALUES LESS THAN (2026),
    PARTITION pmax VALUES LESS THAN MAXVALUE
);
```

## Configuration

### my.cnf (MySQL Config)

```ini
[mysqld]
# Buffer Pool (70% de RAM pour les données)
innodb_buffer_pool_size = 2G

# Log Buffer
innodb_log_file_size = 512M
innodb_log_buffer_size = 64M

# Max Connections
max_connections = 200

# Query Cache (désactivé par défaut en MySQL 8.0)
# query_cache_type = 1
# query_cache_size = 128M

# Slow Query Log
slow_query_log = 1
slow_query_log_file = /var/log/mysql/slow.log
long_query_time = 2

# InnoDB Settings
innodb_flush_log_at_trx_commit = 2
innodb_flush_method = O_DIRECT
```

### Variables à Surveiller

```sql
-- Voir les connexions actives
SHOW STATUS LIKE 'Threads_connected';
SHOW STATUS LIKE 'Max_used_connections';

-- Voir le cache
SHOW STATUS LIKE 'Qcache%';
SHOW STATUS LIKE 'Innodb_buffer_pool%';

-- Voir les slow queries
SHOW STATUS LIKE 'Slow_queries';
```

## Maintenance

### ANALYZE TABLE

```sql
-- Met à jour les statistiques pour l'optimiseur
ANALYZE TABLE users;
```

### OPTIMIZE TABLE

```sql
-- Défragmente et optimise la table
OPTIMIZE TABLE users;

-- Après beaucoup de DELETE/UPDATE
```

### CHECK TABLE

```sql
-- Vérifie les erreurs
CHECK TABLE users;
```

## Slow Query Log

```sql
-- Activer le slow query log
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 2; -- secondes

-- Voir les slow queries
cat /var/log/mysql/slow.log
```

## Profiling

```sql
-- Profiler une requête
SET profiling = 1;
SELECT * FROM users WHERE email LIKE '%john%';
SHOW PROFILE;
SHOW PROFILES;
```

## Bonnes Practices

1. **Indexez les foreign keys** - Par défaut dans MySQL 5.7+
2. **Utilisez EXPLAIN** - Avant d'optimiser
3. **Évitez SELECT *** - Sélectionnez les colonnes
4. **Utilisez LIMIT** - Pour la pagination
5. **Préférez INT aux CHAR** - Pour les IDs et les jointures
6. **Utilisez DATETIME approprié** - TIMESTAMP pour auto-tracking
7. **Surveillez slow queries** - Pour identifier les problèmes
8. **Optimisez le buffer pool** - 70-80% de RAM disponible
