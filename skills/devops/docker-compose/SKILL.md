---
name: docker-compose
description: This skill should be used when the user asks to "create docker-compose", "generate docker compose", "docker environment", "containerize app", "docker setup", or needs to create Docker Compose files for projects. Supports Laravel, Nuxt, PostgreSQL, MySQL, Redis, and multi-service applications with optional Dockerfiles. Generates optimized, production-ready docker-compose.yml with proper networking, volumes, and environment variables.
version: 1.0.0
user-invocable: true
category: devops
tags: [docker, docker-compose, containers, orchestration, devops, deployment]
related-skills: laravel, nuxt-ui, mysql, postgresql, docker
references: references/overview.md, references/templates/laravel-nuxt.md, references/templates/microservices.md, references/patterns.md, references/production.md
license: MIT
---

# Docker Compose Generator

Génère des fichiers Docker Compose optimisés pour vos projets.

## Quick Start

`/compose:laravel` - Génére un Docker Compose pour Laravel

`/compose:nuxt` - Génére un Docker Compose pour Nuxt

`/compose:fullstack` - Génére un Docker Compose complet (Laravel + Nuxt + DB)

## When to Use

Activez ce skill quand :
- Vous créez un nouveau projet
- Vous voulez dockeriser une application existante
- Vous avez besoin d'un environnement de développement
- Vous préparez le déploiement

## Templates Disponibles

| Template | Services | Usage |
|----------|----------|-------|
| `laravel` | PHP, Nginx, PostgreSQL/MySQL | Apps Laravel |
| `nuxt` | Node, Nuxt | Apps Nuxt |
| `fullstack` | Laravel, Nuxt, DB, Redis | Apps complètes |
| `microservices` | Multiple services | Architecture microservices |
| `production` | Optimisé prod | Déploiement |

## Structure Générée

```
project/
├── docker-compose.yml        # Compose principal
├── docker-compose.dev.yml    # Override développement
├── docker-compose.prod.yml   # Override production
├── Dockerfile                # Application Dockerfile
├── .dockerignore             # Fichiers ignorés
├── php/
│   ├── Dockerfile            # PHP-FPM Dockerfile
│   └── php.ini               # Configuration PHP
├── nginx/
│   ├── Dockerfile            # Nginx Dockerfile
│   └── default.conf          # Configuration Nginx
└── docker/
    ├── entrypoint.sh         # Script d'entrée
    └── cron/                 # Tâches cron
```

## Quick Reference

### Laravel Docker Compose

```yaml
version: '3.9'

services:
  app:
    build:
      context: ./php
      dockerfile: Dockerfile
    container_name: laravel-app
    restart: unless-stopped
    working_dir: /var/www
    volumes:
      - ../:/var/www
    networks:
      - laravel

  nginx:
    image: nginx:alpine
    container_name: laravel-nginx
    restart: unless-stopped
    ports:
      - "80:80"
    volumes:
      - ../:/var/www
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf
    networks:
      - laravel

  db:
    image: postgres:16-alpine
    container_name: laravel-db
    restart: unless-stopped
    environment:
      POSTGRES_DB: ${DB_DATABASE}
      POSTGRES_USER: ${DB_USERNAME}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - db_data:/var/lib/postgresql/data
    networks:
      - laravel

  redis:
    image: redis:alpine
    container_name: laravel-redis
    restart: unless-stopped
    networks:
      - laravel

networks:
  laravel:
    driver: bridge

volumes:
  db_data:
```

### Nuxt Docker Compose

```yaml
version: '3.9'

services:
  nuxt:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: nuxt-app
    restart: unless-stopped
    ports:
      - "3000:3000"
    environment:
      - NUXT_HOST=0.0.0.0
      - NUXT_PORT=3000
    volumes:
      - .:/app
      - /app/node_modules
    networks:
      - nuxt

networks:
  nuxt:
    driver: bridge
```

### Fullstack (Laravel + Nuxt)

```yaml
version: '3.9'

services:
  # Backend Laravel
  api:
    build: ./docker/php
    container_name: fullstack-api
    restart: unless-stopped
    volumes:
      - ./backend:/var/www
    networks:
      - fullstack

  api-nginx:
    image: nginx:alpine
    container_name: fullstack-api-nginx
    restart: unless-stopped
    ports:
      - "8000:80"
    volumes:
      - ./backend:/var/www
      - ./docker/nginx/api.conf:/etc/nginx/conf.d/default.conf
    networks:
      - fullstack

  # Frontend Nuxt
  frontend:
    build: ./docker/nuxt
    container_name: fullstack-frontend
    restart: unless-stopped
    ports:
      - "3000:3000"
    volumes:
      - ./frontend:/app
      - /app/node_modules
    networks:
      - fullstack

  # Database
  db:
    image: postgres:16-alpine
    container_name: fullstack-db
    restart: unless-stopped
    environment:
      POSTGRES_DB: ${DB_DATABASE}
      POSTGRES_USER: ${DB_USERNAME}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - db_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"
    networks:
      - fullstack

  # Redis
  redis:
    image: redis:alpine
    container_name: fullstack-redis
    restart: unless-stopped
    ports:
      - "6379:6379"
    networks:
      - fullstack

networks:
  fullstack:
    driver: bridge

volumes:
  db_data:
```

## Variables d'Environnement

```bash
# .env
DB_CONNECTION=pgsql
DB_HOST=db
DB_PORT=5432
DB_DATABASE=app
DB_USERNAME=app
DB_PASSWORD=secret

REDIS_HOST=redis
REDIS_PORT=6379

CACHE_DRIVER=redis
SESSION_DRIVER=redis
QUEUE_CONNECTION=redis
```

## Commandes Utiles

```bash
# Démarrer tous les services
docker-compose up -d

# Démarrer en mode dev
docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d

# Voir les logs
docker-compose logs -f app
docker-compose logs -f --tail=100

# Exécuter une commande dans le conteneur
docker-compose exec app php artisan migrate
docker-compose exec npm run dev

# Arrêter tous les services
docker-compose down

# Arrêter et supprimer les volumes
docker-compose down -v

# Reconstruire les images
docker-compose build --no-cache
```

## Patterns Recommandés

### Multi-stage Build

```dockerfile
# PHP Multi-stage
FROM composer:2 as vendor
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader

FROM php:8.3-fpm
COPY --from=vendor /app/vendor /var/www/vendor
COPY . /var/www
```

### Named Volumes

```yaml
volumes:
  # Persistance des données DB
  db_data:
  # Cache Composer
  vendor:
  # Cache node_modules
  node_modules:
```

### Override Dev/Prod

```yaml
# docker-compose.dev.yml
services:
  app:
    volumes:
      - ./backend:/var/www   # Mount local source
    environment:
      - APP_ENV=local
      - APP_DEBUG=true
```

```yaml
# docker-compose.prod.yml
services:
  app:
    volumes:
      - ./backend:/var/www   # Copié lors du build
    environment:
      - APP_ENV=production
      - APP_DEBUG=false
```

## Healthchecks

```yaml
services:
  app:
    healthcheck:
      test: ["CMD", "php-fpm-healthcheck"]
      interval: 10s
      timeout: 5s
      retries: 3
      start_period: 30s

  db:
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USERNAME}"]
      interval: 10s
      timeout: 5s
      retries: 5
```
