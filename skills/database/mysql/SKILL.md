---
name: mysql
description: This skill should be used when the user asks to "create a MySQL table", "MySQL query optimization", "MySQL indexes", "database schema design", "MySQL migration", or works with MySQL 8+ databases. Covers schema design, indexes, queries, joins, optimization, transactions, and Laravel integration.
version: 1.0.0
user-invocable: true
category: database
tags: [mysql, database, sql, optimization, schema]
related-skills: laravel, php, postgresql, api
references: references/overview.md, references/schema.md, references/queries.md, references/performance.md
versions:
  mysql: "8.0"
license: MIT
---

# MySQL 8+ Database Skill

Progressive guidance for MySQL 8+ development with schema design, optimization, and best practices.

## Quick Start

```sql
-- Create table with proper constraints
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    uuid CHAR(36) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

## When to Use

Activate this skill when:
- Creating or modifying database tables/schemas
- Writing SQL queries (SELECT, INSERT, UPDATE, DELETE)
- Optimizing queries with indexes
- Designing database relationships
- Working with transactions
- Using MySQL with Laravel or PHP
- User mentions "MySQL", "database", "SQL", "query", "table"

## Critical Rules

1. **Use InnoDB** - Always use InnoDB engine for ACID compliance and foreign keys
2. **UTF8MB4** - Use `utf8mb4_unicode_ci` for full Unicode support (including emojis)
3. **Unsigned integers** - Use `UNSIGNED` for IDs and positive numbers
4. **Indexes** - Add indexes on columns used in WHERE, JOIN, and ORDER BY clauses
5. **DATETIME vs TIMESTAMP** - Use TIMESTAMP for automatic time tracking, DATETIME for fixed values

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | MySQL 8+ features and basics |
| **Schema Design** | [schema.md](references/schema.md) | Designing tables and relationships |
| **Queries** | [queries.md](references/queries.md) | Writing SQL queries |
| **Performance** | [performance.md](references/performance.md) | Optimization and indexing |

## Quick Reference

### Data Types

```sql
-- Integers
TINYINT UNSIGNED   -- 0 to 255
SMALLINT UNSIGNED  -- 0 to 65535
INT UNSIGNED       -- 0 to 4294967295
BIGINT UNSIGNED    -- 0 to 18446744073709551615

-- Strings
VARCHAR(255)       -- Variable length string
TEXT               -- Up to 65KB
MEDIUMTEXT         -- Up to 16MB
LONGTEXT           -- Up to 4GB
CHAR(36)           -- Fixed length (UUIDs)

-- Boolean
TINYINT(1)         -- MySQL doesn't have native bool

-- Dates
DATE               -- YYYY-MM-DD
TIME               -- HH:MM:SS
DATETIME           -- YYYY-MM-DD HH:MM:SS
TIMESTAMP          -- Auto-updating timestamp
YEAR               -- YYYY

-- Decimal
DECIMAL(10, 2)     -- Exact decimal (money)

-- JSON
JSON               -- MySQL 5.7+ native JSON support
```

### Common Queries

```sql
-- SELECT with JOIN
SELECT u.*, o.id as order_id
FROM users u
INNER JOIN orders o ON u.id = o.user_id
WHERE u.created_at >= '2024-01-01'
ORDER BY u.created_at DESC
LIMIT 20;

-- INSERT with ON DUPLICATE KEY
INSERT INTO stats (user_id, count)
VALUES (123, 1)
ON DUPLICATE KEY UPDATE count = count + 1;

-- UPDATE with JOIN
UPDATE users u
INNER JOIN profiles p ON u.id = p.user_id
SET u.status = 'active'
WHERE p.completed = true;

-- DELETE with JOIN
DELETE u
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
WHERE o.id IS NULL AND u.created_at < '2023-01-01';
```

### Indexes

```sql
-- Basic index
CREATE INDEX idx_email ON users(email);

-- Composite index
CREATE INDEX idx_user_status ON orders(user_id, status);

-- Unique index
CREATE UNIQUE INDEX idx_uuid ON users(uuid);

-- Full-text search
CREATE FULLTEXT INDEX idx_content ON articles(content);

-- Drop index
DROP INDEX idx_email ON users;
```

## Related Skills

- **laravel**: Laravel migrations and Eloquent
- **php**: PHP database connections
- **postgresql**: PostgreSQL alternative
- **api**: REST API design
