---
name: postgresql
description: This skill should be used when the user asks to "create a PostgreSQL table", "PostgreSQL query", "PostgreSQL JSONB", "PostgreSQL array", or works with PostgreSQL 16+ databases. Covers schema design, advanced features (JSONB, arrays, hstore), indexes, performance optimization, and Laravel integration.
version: 1.0.0
user-invocable: true
category: database
tags: [postgresql, postgres, database, sql, jsonb, performance]
related-skills: laravel, php, mysql, api
references: references/overview.md, references/advanced.md, references/performance.md
versions:
  postgresql: "16.0"
license: MIT
---

# PostgreSQL 16+ Database Skill

Progressive guidance for PostgreSQL 16+ with advanced features and optimization.

## Quick Start

```sql
-- Create table with PostgreSQL features
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    uuid UUID DEFAULT gen_random_uuid() NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    metadata JSONB DEFAULT '{}'::jsonb,
    tags TEXT[] DEFAULT ARRAY[]::TEXT[],
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_metadata ON users USING GIN(metadata);
CREATE INDEX idx_users_tags ON users USING GIN(tags);
```

## When to Use

Activate this skill when:
- Creating or modifying PostgreSQL tables/schemas
- Using PostgreSQL-specific features (JSONB, arrays, hstore)
- Writing complex SQL queries with CTEs and window functions
- Optimizing PostgreSQL queries
- Working with PostGIS or pgcrypto extensions
- Using PostgreSQL with Laravel or PHP
- User mentions "PostgreSQL", "postgres", "JSONB", "array"

## Critical Rules

1. **TIMESTAMPTZ over TIMESTAMP** - Use timezone-aware timestamps
2. **JSONB over JSON** - Use JSONB for binary JSON with indexing
3. **VARCHAR without length** - PostgreSQL treats VARCHAR(n) same as TEXT
4. **BIGSERIAL for IDs** - Use BIGSERIAL for auto-incrementing IDs
5. **GIN indexes** - For JSONB and array columns

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | PostgreSQL 16+ basics |
| **Advanced** | [advanced.md](references/advanced.md) | JSONB, arrays, hstore, etc. |
| **Performance** | [performance.md](references/performance.md) | Optimization and indexes |

## Quick Reference

### PostgreSQL-Specific Types

```sql
-- Auto-increment
BIGSERIAL          -- BIGINT AUTO_INCREMENT (PostgreSQL)
UUID                -- Native UUID type
JSONB               -- Binary JSON with indexing
TEXT[]              -- Arrays
HSTORE              -- Key-value pairs (extension)
INET                -- IP addresses
CIDR                -- IP networks
TSQUERY             -- Full-text search
POINT, LINE, POLYGON -- Geometry types
```

### JSONB Queries

```sql
-- Select from JSONB
SELECT metadata->>'name' as name
FROM users;

-- Query JSONB
SELECT * FROM users
WHERE metadata @> '{"status": "active"}';

-- Index JSONB
CREATE INDEX idx_metadata ON users USING GIN(metadata);
```

### Arrays

```sql
-- Insert array
INSERT INTO users (tags) VALUES ('{php,mysql,linux}');

-- Query array
SELECT * FROM users WHERE 'php' = ANY(tags);

-- Index array
CREATE INDEX idx_tags ON users USING GIN(tags);
```

### Window Functions

```sql
-- ROW_NUMBER()
SELECT
    id,
    ROW_NUMBER() OVER (ORDER BY created_at) as row_num
FROM users;
```

### CTE (WITH)

```sql
-- CTE avec INSERT
WITH new_user AS (
    INSERT INTO users (name) VALUES ('John') RETURNING *
)
SELECT * FROM new_user;
```

## Related Skills

- **laravel**: Laravel with PostgreSQL
- **mysql**: MySQL alternative
- **php**: PHP with PostgreSQL
- **api**: REST API design
