# MySQL Schema Design

Guide pour concevoir des schémas de base de données MySQL performants et maintenables.

## Conventions de Nommage

### Tables

```sql
-- Pluriel, snake_case
users
user_profiles
order_items
```

### Colonnes

```sql
-- snake_case
created_at
updated_at
first_name
order_id
```

### Indexes

```sql
-- Préfixe idx_
idx_email
idx_user_status
idx_created_at

-- Unique: uniq_
uniq_email
uniq_slug

-- Foreign key: fk_
fk_user_id
fk_order_id
```

## Modélisation

### One-to-One

```sql
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE user_profiles (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    bio TEXT,
    avatar VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;
```

### One-to-Many

```sql
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE posts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(255) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;
```

### Many-to-Many

```sql
CREATE TABLE posts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE tags (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE post_tags (
    post_id BIGINT UNSIGNED NOT NULL,
    tag_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (post_id, tag_id),
    FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
) ENGINE=InnoDB;
```

## Patterns de Tables

### Users

```sql
CREATE TABLE users (
    -- Primary Key
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    -- Identifiants
    uuid CHAR(36) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    username VARCHAR(50) UNIQUE,

    -- Profil
    name VARCHAR(255) NOT NULL,
    avatar VARCHAR(255),

    -- Auth
    password VARCHAR(255) NOT NULL,
    remember_token VARCHAR(100),

    -- Statut
    email_verified_at TIMESTAMP NULL,
    status ENUM('active', 'inactive', 'suspended') DEFAULT 'active',

    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,

    -- Indexes
    INDEX idx_email (email),
    INDEX idx_username (username),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at),
    INDEX idx_deleted_at (deleted_at)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### Posts/Articles

```sql
CREATE TABLE posts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,

    -- Contenu
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) NOT NULL UNIQUE,
    excerpt TEXT,
    content LONGTEXT,

    -- Métadonnées
    status ENUM('draft', 'published', 'archived') DEFAULT 'draft',
    featured BOOLEAN DEFAULT FALSE,
    published_at TIMESTAMP NULL,

    -- SEO
    meta_title VARCHAR(255),
    meta_description TEXT,

    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Foreign keys
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,

    -- Indexes
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_slug (slug),
    INDEX idx_published_at (published_at),
    INDEX idx_status_published (status, published_at)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### Orders/E-commerce

```sql
CREATE TABLE orders (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,

    -- Numéro de commande
    number VARCHAR(255) NOT NULL UNIQUE,

    -- Montants
    subtotal DECIMAL(10, 2) NOT NULL,
    tax DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total DECIMAL(10, 2) NOT NULL,
    currency CHAR(3) DEFAULT 'USD',

    -- Statut
    status ENUM('pending', 'paid', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending',

    -- Notes
    notes TEXT,

    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Foreign keys
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,

    -- Indexes
    INDEX idx_user_id (user_id),
    INDEX idx_number (number),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_items (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT UNSIGNED NOT NULL,
    product_id BIGINT UNSIGNED NOT NULL,

    -- Produit
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    quantity INT UNSIGNED NOT NULL,

    -- Sous-total
    subtotal DECIMAL(10, 2) NOT NULL,

    -- Foreign keys
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT,

    -- Indexes
    INDEX idx_order_id (order_id),
    INDEX idx_product_id (product_id)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### Comments/Discussions

```sql
CREATE TABLE comments (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    commentable_id BIGINT UNSIGNED NOT NULL,
    commentable_type VARCHAR(50) NOT NULL,
    parent_id BIGINT UNSIGNED NULL,

    -- Contenu
    content TEXT NOT NULL,

    -- Statut
    status ENUM('pending', 'approved', 'spam') DEFAULT 'pending',

    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,

    -- Foreign keys
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (parent_id) REFERENCES comments(id) ON DELETE CASCADE,

    -- Indexes
    INDEX idx_commentable (commentable_type, commentable_id),
    INDEX idx_user_id (user_id),
    INDEX idx_parent_id (parent_id),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

## Soft Deletes

```sql
-- Ajoutez deleted_at pour soft delete
ALTER TABLE users ADD COLUMN deleted_at TIMESTAMP NULL;

-- Index pour exclure les soft deletes
CREATE INDEX idx_deleted_at ON users(deleted_at);

-- Query sans soft deletes
SELECT * FROM users WHERE deleted_at IS NULL;

-- Query avec soft deletes inclus
SELECT * FROM users;
```

## UUID vs Auto Increment

### Auto Increment (Recommandé)

```sql
-- Avantages: Plus rapide, plus compact, séquentiel
-- Inconvénients: Prévisible, exposition du nombre d'utilisateurs

id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY
```

### UUID

```sql
-- Avantages: Unique global, pas prévisible, sécurisé
-- Inconvénients: Plus lent, plus grand, non séquentiel (fragmentation)

-- Stockage CHAR(36)
uuid CHAR(36) NOT NULL UNIQUE

-- Stockage BINARY(16) optimisé
uuid BINARY(16) NOT NULL UNIQUE

-- Générer un UUID
SELECT UUID();
```

## Timestamps

### created_at / updated_at

```sql
-- Pattern Laravel
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP

-- Pour l'édition manuelle
UPDATE users SET updated_at = NOW() WHERE id = 1;
```

### published_at / deleted_at

```sql
-- Date de publication (peut être NULL)
published_at TIMESTAMP NULL

-- Soft delete
deleted_at TIMESTAMP NULL
```

### Date Ranges

```sql
-- Pour les réservations, events, etc.
start_date DATE NOT NULL,
end_date DATE NOT NULL,

-- Vérifier les chevauchements
SELECT * FROM reservations
WHERE room_id = 1
AND (
    (start_date <= '2024-01-10' AND end_date >= '2024-01-01')
    OR (start_date >= '2024-01-01' AND end_date <= '2024-01-10')
);
```

## Metadata/JSON

```sql
-- Pour les données flexibles
metadata JSON,

-- Extraire du JSON
SELECT metadata->>'$.key' as value
FROM items;

-- Rechercher dans du JSON
SELECT * FROM items
WHERE JSON_CONTAINS(metadata, '{"key": "value"}');

-- Index sur JSON (MySQL 8.0.17+)
CREATE INDEX idx_metadata ON users((CAST(metadata->>'$.key' AS CHAR(50))));
```

## Enums vs Strings

```sql
-- ENUM: Rapide, valeurs connues
status ENUM('pending', 'paid', 'shipped', 'cancelled') DEFAULT 'pending',

-- VARCHAR: Flexible, plus lent
status VARCHAR(50) DEFAULT 'pending',

-- Decision: ENUM si < 10 valeurs fixes, VARCHAR sinon
```

## Normalisation

### 1NF (First Normal Form)

```sql
-- Éviter les valeurs multiples
-- ❌ Mauvais
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255),
    tags VARCHAR(255) -- "php,mysql,javascript"
);

-- ✅ Bon
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255)
);

CREATE TABLE tags (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE user_tags (
    user_id BIGINT UNSIGNED NOT NULL,
    tag_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (user_id, tag_id)
);
```

### 2NF (Second Normal Form)

```sql
-- Éviter les dépendances partielles
-- ❌ Mauvais
CREATE TABLE orders (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(255), -- Dépend du produit
    product_price DECIMAL(10, 2), -- Dépend du produit
    quantity INT,
    user_id BIGINT UNSIGNED
);

-- ✅ Bon
CREATE TABLE products (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255),
    price DECIMAL(10, 2)
);

CREATE TABLE order_items (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT UNSIGNED NOT NULL,
    product_id BIGINT UNSIGNED NOT NULL,
    quantity INT,
    price DECIMAL(10, 2), -- Snapshot du prix au moment de la commande
    FOREIGN KEY (product_id) REFERENCES products(id)
);
```

### 3NF (Third Normal Form)

```sql
-- Éviter les dépendances transitives
-- ❌ Mauvais
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    zip VARCHAR(20)
    -- city, state, zip dépendent du code postal
);

-- ✅ Bon
CREATE TABLE locations (
    zip VARCHAR(20) PRIMARY KEY,
    city VARCHAR(100),
    state VARCHAR(100)
);

CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255),
    zip VARCHAR(20),
    FOREIGN KEY (zip) REFERENCES locations(zip)
);
```

## Dénormalisation (Performance)

### Cache des valeurs calculées

```sql
-- Éviter les JOINs coûteux
CREATE TABLE posts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(255),
    content LONGTEXT,
    comments_count INT UNSIGNED DEFAULT 0, -- Cache
    views_count INT UNSIGNED DEFAULT 0, -- Cache
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Mettre à jour le cache
UPDATE posts
SET comments_count = (
    SELECT COUNT(*)
    FROM comments
    WHERE post_id = posts.id
)
WHERE id = 1;
```

## Migration Script

```sql
-- Créer une table
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Modifier une table
ALTER TABLE users
ADD COLUMN phone VARCHAR(20),
ADD INDEX idx_phone (phone);

-- Renommer une colonne
ALTER TABLE users
CHANGE COLUMN name full_name VARCHAR(255);

-- Supprimer une colonne
ALTER TABLE users
DROP COLUMN phone;

-- Supprimer une table
DROP TABLE IF EXISTS users;
```

## Best Practices

1. **Toujours BIGINT UNSIGNED** pour les IDs
2. **VARCHAR(255)** pour les strings variables
3. **TEXT/MEDIUMTEXT** pour les longs textes
4. **DECIMAL** pour l'argent, pas FLOAT
5. **TIMESTAMP** pour auto-tracking
6. **INDEX** sur les foreign keys
7. **UTF8MB4** pour Unicode complet
8. **ENGINE=InnoDB** pour les transactions
