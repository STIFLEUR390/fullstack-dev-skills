# PostgreSQL Advanced Features

Fonctionnalités avancées de PostgreSQL par rapport à MySQL.

## JSONB

### Création

```sql
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255),
    metadata JSONB DEFAULT '{}'::jsonb
);
```

### Opérateurs

```sql
-- Contenu dans JSONB
metadata @> '{"key": "value"}'::jsonb

-- Contient clé (n'importe où)
metadata ? 'key'

-- Contient clé à un chemin spécifique
metadata @> '{"key": ...}' OR metadata->>'key' = 'value'

-- Contient clé et valeur
metadata ->>'key' = 'value'
```

### Extraction

```sql
-- Extraire comme JSONB
metadata->'key'           -- Retourne JSONB
metadata->>'key'          -- Retourne TEXT

-- Extraire imbriqué
metadata->'user'->>'name'

-- Extraire tableau JSON
metadata->'tags'->0        -- Premier élément du tableau
```

### Modification

```sql
-- Ajouter/UPDATE une clé
UPDATE users
SET metadata = metadata || '{"new_key": "new_value"}'
WHERE id = 1;

-- Supprimer une clé
UPDATE users
SET metadata = metadata - 'key_to_remove'
WHERE id = 1;

-- Modifier une clé
UPDATE users
SET metadata = jsonb_set(
    metadata,
    '{key}',
    '"new_value"'::jsonb
)
WHERE id = 1;
```

### Index JSONB

```sql
-- Index GIN par défaut
CREATE INDEX idx_metadata ON users USING GIN(metadata);

-- Index avec path
CREATE INDEX idx_metadata_path ON users USING GIN(metadata jsonb_path_ops);

-- Index sur une clé spécifique
CREATE INDEX idx_metadata_key ON users USING BTREE ((metadata->>'key'));
```

### Fonctions JSONB

```sql
-- Fonctions d'agrégation
jsonb_agg(metadata)              -- Agréger en JSONB
jsonb_object_agg(key, value)     -- Agréger en objet JSON

-- Fonctions de modification
jsonb_set(target, path, value)   -- Set une valeur
jsonb_insert(target, path, value) -- Insert si existe pas
jsonb_delete(target, path)        -- Supprimer

-- Fonctions de test
jsonb_array_length(metadata)     -- Taille du tableau
jsonb_typeof(metadata->'key')    -- Type de la valeur
jsonb_pretty(metadata)            -- Formater
```

## Arrays

### Création

```sql
CREATE TABLE posts (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255),
    tags TEXT[] DEFAULT ARRAY[]::TEXT[],
    categories INT[]
);
```

### Insertion

```sql
-- Array littéral
INSERT INTO posts (title, tags)
VALUES ('My Post', ARRAY['php', 'mysql', 'postgresql']);

-- Syntaxe alternative
INSERT INTO posts (title, tags)
VALUES ('My Post', '{"php", "mysql", "postgresql"}');

-- Construire un array
SELECT ARRAY[1, 2, 3];
SELECT ARRAY_AGG(id) FROM users;
```

### Query Arrays

```sql
-- Est-ce que la valeur est dans l'array
SELECT * FROM posts WHERE 'php' = ANY(tags);

-- Est-ce que l'array contient une valeur
SELECT * FROM posts WHERE tags @> ARRAY['php'];

-- Tous les éléments de l'array
SELECT * FROM posts WHERE tags = ARRAY['php', 'mysql'];

-- Intersection
SELECT * FROM posts WHERE tags && ARRAY['php', 'mysql'];

-- Longueur de l'array
SELECT title, array_length(tags, 1) as tag_count
FROM posts;

-- Étendre un array
SELECT array_append(tags, 'new_tag') FROM posts;

-- Index GIN pour les arrays
CREATE INDEX idx_tags ON posts USING GIN(tags);
```

### Fonctions Array

```sql
unnest(ARRAY[1, 2, 3])           -- Convertit en rows
array_append(array, element)      -- Ajoute un élément
array_prepend(array, element)     -- Ajoute au début
array_cat(array1, array2)         -- Concatène
array_position(array, element)    -- Position d'un élément
array_remove(array, element)      -- Supprime un élément
array_replace(array, old, new)    -- Remplace
array_to_string(array, delimiter) -- Convertit en string
string_to_array(string, delimiter) -- Convertit string en array
```

## HSTORE (Key-Value)

### Installation

```sql
CREATE EXTENSION hstore;
```

### Utilisation

```sql
CREATE TABLE products (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255),
    attributes HSTORE
);

-- Insert
INSERT INTO products (name, attributes)
VALUES ('Product', '"color"=>"red", "size"=>"large"');

-- Query
SELECT name, attributes->'color' as color
FROM products
WHERE attributes ? 'color';

-- Update
UPDATE products
SET attributes = attributes || hstore('new_key', 'new_value');

-- Index GIN
CREATE INDEX idx_attributes ON products USING GIN(attributes);
```

## Full-Text Search

### tsvector et tsquery

```sql
CREATE TABLE articles (
    id BIGSERIAL PRIMARY KEY,
    title TEXT,
    body TEXT,
    search_vector tsvector
);

-- Créer le tsvector
UPDATE articles
SET search_vector = to_tsvector('english', title || ' ' || body);

-- Index GIN
CREATE INDEX idx_search ON articles USING GIN(search_vector);

-- Query
SELECT * FROM articles
WHERE search_vector @@ to_tsquery('english', 'mysql & postgresql');

-- Avec ranking
SELECT
    title,
    ts_rank(search_vector, query) as rank
FROM articles, to_tsquery('english', 'mysql') as query
WHERE search_vector @@ query
ORDER BY rank DESC;
```

### Triggers pour mise à jour automatique

```sql
CREATE OR REPLACE FUNCTION articles_search_vector_update()
RETURNS TRIGGER AS $$
BEGIN
    NEW.search_vector :=
        setweight(to_tsvector('english', coalesce(NEW.title, '')), 'A') ||
        setweight(to_tsvector('english', coalesce(NEW.body, '')), 'B');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER articles_search_vector_trigger
BEFORE INSERT OR UPDATE ON articles
FOR EACH ROW
EXECUTE FUNCTION articles_search_vector_update();
```

## Window Functions

### ROW_NUMBER

```sql
-- Numérotation des lignes
SELECT
    id,
    name,
    ROW_NUMBER() OVER (ORDER BY created_at) as row_num
FROM users;
```

### RANK / DENSE_RANK

```sql
-- Classement avec sauts de rang
SELECT
    product_id,
    sales,
    RANK() OVER (ORDER BY sales DESC) as rank
FROM products;

-- Classement sans sauts
SELECT
    product_id,
    sales,
    DENSE_RANK() OVER (ORDER BY sales DESC) as rank
FROM products;
```

### LAG / LEAD

```sql
-- Valeur précédente/suivante
SELECT
    id,
    value,
    LAG(value) OVER (ORDER BY created_at) as prev_value,
    LEAD(value) OVER (ORDER BY created_at) as next_value
FROM metrics;
```

### Partition By

```sql
-- Numérotation par groupe
SELECT
    user_id,
    order_id,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY created_at) as order_num
FROM orders;
```

## CTE (Common Table Expressions)

### WITH Recursive

```sql
-- Hiérarchie (categories)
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

### WITH Insert

```sql
-- INSERT avec CTE
WITH new_user AS (
    INSERT INTO users (name, email)
    VALUES ('John', 'john@example.com')
    RETURNING *
)
SELECT * FROM new_user;
```

### Materialized CTE

```sql
-- CTE matérialisé (optimisé pour les gros volumes)
WITH users_with_orders AS MATERIALIZED (
    SELECT u.*, COUNT(o.id) as order_count
    FROM users u
    LEFT JOIN orders o ON u.id = o.user_id
    GROUP BY u.id
)
SELECT * FROM users_with_orders;
```

## Triggers

### BEFORE INSERT

```sql
CREATE OR REPLACE FUNCTION before_user_insert()
RETURNS TRIGGER AS $$
BEGIN
    -- Générer un UUID
    NEW.uuid := uuid_generate_v4();

    -- Valider l'email
    IF NEW.email !~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$' THEN
        RAISE EXCEPTION 'Invalid email format';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER before_user_insert_trigger
BEFORE INSERT ON users
FOR EACH ROW
EXECUTE FUNCTION before_user_insert();
```

### AFTER UPDATE

```sql
CREATE OR REPLACE FUNCTION after_order_update()
RETURNS TRIGGER AS $$
BEGIN
    -- Log le changement
    INSERT INTO order_logs (order_id, old_status, new_status)
    VALUES (OLD.id, OLD.status, NEW.status);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_order_update_trigger
AFTER UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION after_order_update();
```

## Views

### Vue Basique

```sql
CREATE VIEW user_orders AS
SELECT
    u.id as user_id,
    u.name as user_name,
    o.id as order_id,
    o.total,
    o.status
FROM users u
JOIN orders o ON u.id = o.user_id;

SELECT * FROM user_orders;
```

### Vue Matérialisée

```sql
CREATE MATERIALIZED VIEW user_stats AS
SELECT
    u.id,
    u.name,
    COUNT(o.id) as order_count,
    COALESCE(SUM(o.total), 0) as total_spent
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name;

-- Rafraîchir
REFRESH MATERIALIZED VIEW user_stats;
```

## Functions PL/pgSQL

### Fonction Simple

```sql
CREATE OR REPLACE FUNCTION get_user_count()
RETURNS INTEGER AS $$
BEGIN
    RETURN (SELECT COUNT(*) FROM users);
END;
$$ LANGUAGE plpgsql;

SELECT get_user_count();
```

### Fonction avec Paramètres

```sql
CREATE OR REPLACE FUNCTION get_user_email(user_id INTEGER)
RETURNS VARCHAR AS $$
DECLARE
    user_email VARCHAR;
BEGIN
    SELECT email INTO user_email
    FROM users
    WHERE id = user_id;

    RETURN user_email;
END;
$$ LANGUAGE plpgsql;

SELECT get_user_email(1);
```

### RETURN TABLE

```sql
CREATE OR REPLACE FUNCTION get_user_orders(user_id INTEGER)
RETURNS TABLE (
    order_id INTEGER,
    total NUMERIC,
    status VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT id, total, status
    FROM orders
    WHERE user_id = $1;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM get_user_orders(1);
```

## Types Personnalisés

### CREATE TYPE

```sql
-- Enum type
CREATE TYPE order_status AS ENUM (
    'pending',
    'paid',
    'shipped',
    'delivered',
    'cancelled'
);

CREATE TYPE money AS NUMERIC(10, 2);

-- Utilisation
CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    status order_status DEFAULT 'pending',
    total money
);
```

## Partitioning

### Range Partitioning

```sql
CREATE TABLE orders (
    id BIGSERIAL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    total NUMERIC
) PARTITION BY RANGE (created_at);

-- Créer les partitions
CREATE TABLE orders_2024 PARTITION OF orders
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE orders_2025 PARTITION OF orders
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
```

## Copy (Import/Export Rapide)

### COPY FROM

```sql
-- Import depuis CSV
COPY users(name, email)
FROM '/path/to/users.csv'
WITH (FORMAT csv, HEADER);

-- Import depuis stdin
COPY users(name, email) FROM STDIN WITH CSV;
```

### COPY TO

```sql
-- Export vers CSV
COPY (SELECT * FROM users WHERE active = true)
TO '/path/to/users.csv'
WITH (FORMAT csv, HEADER);
```

## Best Practices

1. **JSONB** pour les données JSON (pas JSON)
2. **GIN** pour JSONB et arrays
3. **TIMESTAMPTZ** pour les dates (timezone-aware)
4. **Extensions** pour les fonctionnalités spéciales
5. **TRIGGERS** pour la logique de base de données
6. **MATERIALIZED VIEWS** pour les requêtes lourdes
7. **EXPLAIN ANALYZE** pour analyser les requêtes
8. **COPY** pour les imports/exports massifs
