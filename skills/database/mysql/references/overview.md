# MySQL 8+ Overview

Vue d'ensemble de MySQL 8+ avec ses fonctionnalités et meilleures pratiques.

## Nouveautés MySQL 8.0

### Window Functions

```sql
-- ROW_NUMBER()
SELECT
    id,
    name,
    ROW_NUMBER() OVER (ORDER BY created_at) as row_num
FROM users;

-- RANK() avec PARTITION BY
SELECT
    user_id,
    amount,
    RANK() OVER (PARTITION BY user_id ORDER BY amount DESC) as rank
FROM orders;
```

### CTE (Common Table Expressions)

```sql
-- CTE basique
WITH user_stats AS (
    SELECT user_id, COUNT(*) as order_count
    FROM orders
    GROUP BY user_id
)
SELECT u.*, us.order_count
FROM users u
JOIN user_stats us ON u.id = us.user_id;

-- CTE récursif
WITH RECURSIVE hierarchy AS (
    -- Membre de base
    SELECT id, name, parent_id, 1 as level
    FROM categories
    WHERE parent_id IS NULL

    UNION ALL

    -- Membre récursif
    SELECT c.id, c.name, c.parent_id, h.level + 1
    FROM categories c
    JOIN hierarchy h ON c.parent_id = h.id
)
SELECT * FROM hierarchy;
```

### JSON Functions

```sql
-- Créer et manipuler du JSON
SELECT JSON_OBJECT('name', u.name, 'email', u.email) as user_json
FROM users u;

-- Extraire du JSON
SELECT
    id,
    JSON_EXTRACT(metadata, '$.key') as key_value,
    metadata->>'$.key' as key_value_unquoted
FROM items;

-- Rechercher dans du JSON
SELECT * FROM items
WHERE JSON_CONTAINS(metadata, '{"key": "value"}');

-- JSON Array functions
SELECT
    id,
    JSON_LENGTH(tags) as tag_count,
    JSON_CONTAINS(tags, '"php"') as has_php_tag
FROM posts;
```

### Generated Columns

```sql
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    full_name VARCHAR(201) GENERATED ALWAYS AS (CONCAT(first_name, ' ', last_name)) STORED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Invisible Indexes

```sql
-- Créer un index invisible (utilisé pour tester sans affecter les requêtes)
CREATE INDEX idx_test ON users(email) INVISIBLE;

-- Rendre visible
ALTER TABLE users ALTER INDEX idx_test VISIBLE;
```

## Configuration

### Charset et Collation

```sql
-- UTF8MB4 pour support Unicode complet (incluant emojis)
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Collation options
utf8mb4_unicode_ci   -- Insensible à la casse, accents
utf8mb4_general_ci   -- Plus rapide, moins précis
utf8mb4_bin          -- Sensible à la casse, comparaison binaire
```

### Engine

```sql
-- InnoDB (recommandé)
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY
) ENGINE=InnoDB;

-- MyISAM (déconseillé, pas de transactions)
-- MEMORY (données volatiles, très rapide)
-- Archive (pour données d'archive compressées)
```

## Types de Données

### Entiers

| Type | Storage | Min (UNSIGNED) | Max (UNSIGNED) | Usage |
|------|---------|-----------------|----------------|-------|
| TINYINT | 1 byte | 0 | 255 | Statuts booléens |
| SMALLINT | 2 bytes | 0 | 65535 | Petits IDs |
| MEDIUMINT | 3 bytes | 0 | 16777215 | |
| INT | 4 bytes | 0 | 4294967295 | IDs standards |
| BIGINT | 4294967295 | 0 | 18446744073709551615 | IDs Laravel, timestamps |

### Strings

| Type | Max Length | Usage |
|------|------------|-------|
| CHAR(n) | 255 | Fixe, rapide (UUIDs, hashes) |
| VARCHAR(n) | 65535 | Variable, email, noms |
| TEXT | 64KB | Descriptions courtes |
| MEDIUMTEXT | 16MB | Contenus moyens |
| LONGTEXT | 4GB | Longs textes |

### Dates

| Type | Format | Usage |
|------|--------|-------|
| DATE | YYYY-MM-DD | Dates sans heure |
| TIME | HH:MM:SS | Heures sans date |
| DATETIME | YYYY-MM-DD HH:MM:SS | Dates fixes |
| TIMESTAMP | YYYY-MM-DD HH:MM:SS | Auto-tracking |
| YEAR | YYYY | Années |

### Numériques Précis

```sql
-- Pour l'argent (précision importante)
DECIMAL(10, 2)  -- 10 chiffres total, 2 après la virgule
DECIMAL(19, 4)  -- Plus de précision

-- Ne PAS utiliser FLOAT/DOUBLE pour l'argent
-- (problèmes d'arrondi)
```

## Constraints

### PRIMARY KEY

```sql
-- Auto increment
id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY

-- UUID
id CHAR(36) PRIMARY KEY
-- ou BINARY(16) pour UUID optimisé
```

### FOREIGN KEY

```sql
CREATE TABLE orders (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

Actions ON DELETE:
- `CASCADE` - Supprime les lignes liées
- `SET NULL` - Met NULL dans les lignes liées
- `RESTRICT` - Empêche la suppression (défaut)
- `NO ACTION` - Similaire à RESTRICT

### UNIQUE

```sql
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    uuid CHAR(36) NOT NULL,
    UNIQUE KEY idx_uuid (uuid)
);
```

### CHECK Constraints (MySQL 8.0.16+)

```sql
CREATE TABLE products (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    price DECIMAL(10, 2) NOT NULL,
    quantity INT NOT NULL,
    CHECK (price >= 0),
    CHECK (quantity >= 0)
);
```

## Indexes

### Types d'Index

```sql
-- B-Tree index (défaut)
CREATE INDEX idx_email ON users(email);

-- Unique index
CREATE UNIQUE INDEX idx_slug ON posts(slug);

-- Composite index
CREATE INDEX idx_user_status ON orders(user_id, status);

-- Full-text index
CREATE FULLTEXT INDEX idx_content ON articles(title, content);

-- Spatial index
CREATE SPATIAL INDEX idx_location ON places(location);
```

### Index Prefixes

```sql
-- Index sur une partie de la colonne
CREATE INDEX idx_name_prefix ON users(name(100));
```

### Functional Indexes (MySQL 8.0.13+)

```sql
-- Index sur expression
CREATE INDEX idx_lower_email ON users((LOWER(email)));
```

## Transactions

```sql
START TRANSACTION;

-- Queries
UPDATE users SET balance = balance - 100 WHERE id = 1;
UPDATE users SET balance = balance + 100 WHERE id = 2;

-- Validation
-- Si tout va bien
COMMIT;

-- En cas d'erreur
ROLLBACK;
```

### Isolation Levels

```sql
-- READ UNCOMMITTED (peut lire des données non validées)
-- READ COMMITTED (défaut, lit seulement les données validées)
-- REPEATABLE READ (défaut MySQL, même résultat si relues)
-- SERIALIZABLE (le plus strict, verrouillage complet)

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
```

## Best Practices

1. **Utilisez BIGINT UNSIGNED** pour les IDs Laravel
2. **Toujours utf8mb4_unicode_ci** pour le charset
3. **Utilisez TIMESTAMP** pour created_at/updated_at
4. **Ajoutez des indexes** sur les colonnes de recherche
5. **Utilisez InnoDB** pour le support des transactions
6. **Évitez SELECT *** dans les queries
7. **Utilisez LIMIT** pour la pagination
8. **Normalisez** jusqu'à 3NF, dénormalisez pour la performance

## Ressources

- [MySQL 8.0 Reference Manual](https://dev.mysql.com/doc/refman/8.0/en/)
- [MySQL Indexes](https://dev.mysql.com/doc/refman/8.0/en/optimization-indexes.html)
- [MySQL JSON Functions](https://dev.mysql.com/doc/refman/8.0/en/json-functions.html)
