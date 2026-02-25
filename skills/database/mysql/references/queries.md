# MySQL Queries

Guide complet pour écrire des requêtes MySQL efficaces.

## SELECT

### Basique

```sql
-- Sélectionner toutes les colonnes
SELECT * FROM users;

-- Sélectionner des colonnes spécifiques
SELECT id, name, email FROM users;

-- Avec DISTINCT
SELECT DISTINCT status FROM orders;
```

### Filtering (WHERE)

```sql
-- Opérateurs de comparaison
SELECT * FROM users WHERE age > 18;
SELECT * FROM users WHERE name = 'John';
SELECT * FROM users WHERE email IS NULL;
SELECT * FROM users WHERE email IS NOT NULL;

-- Opérateurs logiques
SELECT * FROM users WHERE age >= 18 AND age <= 65;
SELECT * FROM users WHERE status = 'active' OR status = 'pending';
SELECT * FROM users WHERE NOT (status = 'deleted');

-- IN clause
SELECT * FROM users WHERE id IN (1, 2, 3);
SELECT * FROM users WHERE status IN ('active', 'pending');

-- BETWEEN
SELECT * FROM orders WHERE created_at BETWEEN '2024-01-01' AND '2024-12-31';

-- LIKE (attention aux performances)
SELECT * FROM users WHERE name LIKE 'John%'; -- Commence par
SELECT * FROM users WHERE name LIKE '%Smith%'; -- Contient (éviter si possible)

-- REGEXP (expressions régulières)
SELECT * FROM users WHERE name REGEXP '^John';
```

### Sorting

```sql
-- ASC (défaut)
SELECT * FROM users ORDER BY name ASC;

-- DESC
SELECT * FROM users ORDER BY created_at DESC;

-- Multiple colonnes
SELECT * FROM users
ORDER BY status ASC, created_at DESC;

-- Avec LIMIT
SELECT * FROM users
ORDER BY created_at DESC
LIMIT 10;

-- Avec OFFSET (pagination)
SELECT * FROM users
ORDER BY created_at DESC
LIMIT 10 OFFSET 20; -- Page 3 (21-30)
```

### GROUP BY et HAVING

```sql
-- GROUP BY basique
SELECT status, COUNT(*) as count
FROM users
GROUP BY status;

-- HAVING (filtrage après agrégation)
SELECT status, COUNT(*) as count
FROM users
GROUP BY status
HAVING count > 10;

-- Avec plusieurs colonnes
SELECT user_id, status, COUNT(*) as count
FROM orders
GROUP BY user_id, status
HAVING count > 5;
```

## JOINS

### INNER JOIN

```sql
-- Seulement les correspondances
SELECT u.*, o.id as order_id
FROM users u
INNER JOIN orders o ON u.id = o.user_id;
```

### LEFT JOIN

```sql
-- Tous les utilisateurs, avec ou sans commandes
SELECT u.*, o.id as order_id
FROM users u
LEFT JOIN orders o ON u.id = o.user_id;
```

### RIGHT JOIN

```sql
-- Toutes les commandes, avec ou sans utilisateur
SELECT u.*, o.id as order_id
FROM users u
RIGHT JOIN orders o ON u.id = o.user_id;
```

### CROSS JOIN

```sql
-- Produit cartésien (toutes les combinaisons)
SELECT u.name, p.name
FROM users u
CROSS JOIN products p;
```

### SELF JOIN

```sql
-- Hiérarchie (employés et managers)
SELECT
    e.name as employee,
    m.name as manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id;
```

### Multiple JOINs

```sql
SELECT
    o.id as order_id,
    u.name as user_name,
    p.name as product_name,
    oi.quantity,
    oi.price
FROM orders o
INNER JOIN users u ON o.user_id = u.id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id;
```

## Aggregation

### Fonctions d'Agrégation

```sql
-- COUNT
SELECT COUNT(*) FROM users;
SELECT COUNT(email) FROM users; -- Ignore NULL

-- SUM
SELECT SUM(amount) FROM orders;

-- AVG
SELECT AVG(amount) FROM orders;

-- MIN/MAX
SELECT MIN(price), MAX(price) FROM products;

-- GROUP_CONCAT
SELECT
    user_id,
    GROUP_CONCAT(name SEPARATOR ', ') as products
FROM order_items
GROUP BY user_id;
```

### With ROLLUP

```sql
-- Sous-totaux
SELECT
    YEAR(created_at) as year,
    MONTH(created_at) as month,
    COUNT(*) as count
FROM orders
GROUP BY YEAR(created_at), MONTH(created_at) WITH ROLLUP;
```

## Subqueries

### Dans le WHERE

```sql
-- IN avec subquery
SELECT * FROM users
WHERE id IN (SELECT user_id FROM orders);

-- EXISTS
SELECT * FROM users u
WHERE EXISTS (
    SELECT 1 FROM orders o
    WHERE o.user_id = u.id
    AND o.status = 'pending'
);
```

### Dans le SELECT

```sql
-- Subquery scalaire
SELECT
    name,
    (SELECT COUNT(*) FROM orders WHERE user_id = users.id) as order_count
FROM users;
```

### Dans le FROM

```sql
-- Dérivée table
SELECT avg_orders
FROM (
    SELECT COUNT(*) as avg_orders
    FROM orders
    GROUP BY user_id
) as counts;
```

## UNION

```sql
-- Combine les résultats (élimine les doublons)
SELECT name FROM admins
UNION
SELECT name FROM users;

-- Inclut les doublons
SELECT name FROM admins
UNION ALL
SELECT name FROM users;
```

## INSERT

### Basique

```sql
-- Insérer des valeurs
INSERT INTO users (name, email)
VALUES ('John', 'john@example.com');

-- Multiple lignes
INSERT INTO users (name, email)
VALUES
    ('John', 'john@example.com'),
    ('Jane', 'jane@example.com'),
    ('Bob', 'bob@example.com');
```

### INSERT SELECT

```sql
-- Insérer depuis une requête
INSERT INTO archived_users
SELECT * FROM users WHERE created_at < '2020-01-01';
```

### INSERT IGNORE

```sql
-- Ignore les doublons (pas d'erreur)
INSERT IGNORE INTO users (name, email)
VALUES ('John', 'john@example.com');
```

### ON DUPLICATE KEY

```sql
-- Mise à jour si doublon
INSERT INTO stats (user_id, count)
VALUES (123, 1)
ON DUPLICATE KEY UPDATE count = count + 1;
```

## UPDATE

### Basique

```sql
-- Update simple
UPDATE users
SET name = 'John Doe'
WHERE id = 1;
```

### Multiple Colonnes

```sql
UPDATE users
SET
    name = 'John Doe',
    email = 'john.doe@example.com',
    updated_at = NOW()
WHERE id = 1;
```

### Avec JOIN

```sql
UPDATE users u
INNER JOIN profiles p ON u.id = p.user_id
SET u.status = 'active'
WHERE p.completed = TRUE;
```

### Avec Subquery

```sql
UPDATE users
SET status = 'inactive'
WHERE id NOT IN (SELECT DISTINCT user_id FROM orders);
```

### UPDATE LIMIT

```sql
-- MySQL ne supporte pas UPDATE avec LIMIT directement
-- Utiliser ORDER BY et subquery
UPDATE users
SET status = 'active'
WHERE id IN (
    SELECT id FROM (
        SELECT id FROM users
        ORDER BY created_at ASC
        LIMIT 10
    ) as tmp
);
```

## DELETE

### Basique

```sql
DELETE FROM users WHERE id = 1;
```

### Avec Conditions

```sql
DELETE FROM users
WHERE status = 'deleted'
AND created_at < '2023-01-01';
```

### Avec JOIN

```sql
DELETE users
FROM users
INNER JOIN orders ON users.id = orders.user_id
WHERE orders.id IS NULL
AND users.created_at < '2023-01-01';
```

### TRUNCATE (rapide)

```sql
-- Vide la table (reset auto increment)
TRUNCATE TABLE users;

-- Équivalent à
DELETE FROM users;
ALTER TABLE users AUTO_INCREMENT = 1;
```

## Upsert (INSERT + UPDATE)

### REPLACE

```sql
-- Supprime et réinsère (attention aux foreign keys)
REPLACE INTO users (id, name, email)
VALUES (1, 'John', 'john@example.com');
```

### INSERT ON DUPLICATE KEY

```sql
INSERT INTO counters (id, count)
VALUES (1, 1)
ON DUPLICATE KEY UPDATE count = count + 1;
```

## Pagination

### OFFSET / LIMIT

```sql
-- Page 1 (1-20)
SELECT * FROM users
ORDER BY id
LIMIT 20 OFFSET 0;

-- Page 2 (21-40)
SELECT * FROM users
ORDER BY id
LIMIT 20 OFFSET 20;

-- Page n
SELECT * FROM users
ORDER BY id
LIMIT 20 OFFSET ?;
```

### Cursor Pagination (Plus performant)

```sql
-- Première page
SELECT * FROM users
WHERE id > 0
ORDER BY id ASC
LIMIT 20;

-- Page suivante (avec dernier ID de la page précédente)
SELECT * FROM users
WHERE id > ? -- Dernier ID vu
ORDER BY id ASC
LIMIT 20;
```

## Conditional Logic

### CASE

```sql
SELECT
    name,
    CASE
        WHEN age < 18 THEN 'minor'
        WHEN age < 65 THEN 'adult'
        ELSE 'senior'
    END as age_group
FROM users;
```

### IF

```sql
SELECT
    name,
    IF(age >= 18, 'adult', 'minor') as status
FROM users;
```

### IFNULL / COALESCE

```sql
-- IFNULL (MySQL spécifique)
SELECT IFNULL(phone, 'N/A') FROM users;

-- COALESCE (standard SQL)
SELECT COALESCE(phone, mobile, 'N/A') FROM users;
```

## Window Functions (MySQL 8.0+)

### ROW_NUMBER

```sql
SELECT
    id,
    name,
    ROW_NUMBER() OVER (ORDER BY created_at) as row_num
FROM users;
```

### RANK / DENSE_RANK

```sql
SELECT
    user_id,
    amount,
    RANK() OVER (ORDER BY amount DESC) as rank
FROM orders;
```

### LAG / LEAD

```sql
SELECT
    id,
    amount,
    LAG(amount) OVER (ORDER BY created_at) as prev_amount,
    LEAD(amount) OVER (ORDER BY created_at) as next_amount
FROM transactions;
```

### Partitions

```sql
SELECT
    user_id,
    amount,
    ROW_NUMBER() OVER (
        PARTITION BY user_id
        ORDER BY created_at DESC
    ) as row_num
FROM orders;
```

## CTE (Common Table Expressions)

### Basique

```sql
WITH user_counts AS (
    SELECT user_id, COUNT(*) as count
    FROM orders
    GROUP BY user_id
)
SELECT u.*, uc.count
FROM users u
JOIN user_counts uc ON u.id = uc.user_id;
```

### Multiple CTE

```sql
WITH
active_users AS (
    SELECT * FROM users WHERE status = 'active'
),
user_orders AS (
    SELECT * FROM orders
    WHERE user_id IN (SELECT id FROM active_users)
)
SELECT * FROM user_orders;
```

### Recursive CTE

```sql
WITH RECURSIVE category_tree AS (
    -- Base: catégories racines
    SELECT id, name, parent_id, 1 as level
    FROM categories
    WHERE parent_id IS NULL

    UNION ALL

    -- Récursif: sous-catégories
    SELECT c.id, c.name, c.parent_id, ct.level + 1
    FROM categories c
    JOIN category_tree ct ON c.parent_id = ct.id
)
SELECT * FROM category_tree;
```

## Performance Tips

1. **Évitez SELECT *** - Sélectionnez seulement les colonnes nécessaires
2. **Utilisez LIMIT** pour limiter les résultats
3. **Ajoutez des INDEXES** sur les colonnes de recherche
4. **Évitez LIKE '%...%'** - Utilisez FULLTEXT si possible
5. **Utilisez EXPLAIN** pour analyser les requêtes
6. **Évitez les sous-requêtes** dans les SELECT - Préférez JOIN
7. **Utilisez EXISTS** au lieu de COUNT(*) pour vérifier l'existence
8. **Préférez UNION ALL** à UNION (pas de déduplication)

## EXPLAIN

```sql
-- Analysez le plan d'exécution
EXPLAIN SELECT * FROM users WHERE email = 'john@example.com';

-- Format JSON
EXPLAIN FORMAT=JSON SELECT * FROM users WHERE email = 'john@example.com';

-- Analyser avec détails
EXPLAIN SELECT
    u.name,
    COUNT(o.id) as order_count
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id;
```
