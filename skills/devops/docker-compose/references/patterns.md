# Docker Compose Patterns

Patterns et bonnes pratiques pour Docker Compose.

## Structure de Projet

```
project/
├── docker-compose.yml            # Configuration principale
├── docker-compose.dev.yml        # Override développement
├── docker-compose.prod.yml       # Override production
├── docker-compose.test.yml       # Override tests
├── .env                          # Variables locales
├── .env.example                  # Template variables
├── docker/
│   ├── php/
│   │   ├── Dockerfile
│   │   └── php.ini
│   ├── nginx/
│   │   ├── Dockerfile
│   │   └── default.conf
│   ├── nuxt/
│   │   └── Dockerfile
│   └── entrypoint.sh
└── scripts/
    ├── docker-build.sh
    ├── docker-up.sh
    └── docker-down.sh
```

## Patterns

### 1. Override Files

Séparer configuration dev/prod :

```yaml
# docker-compose.yml - Base
services:
  app:
    build: ./docker/php
    environment:
      - APP_ENV=${APP_ENV}
```

```yaml
# docker-compose.dev.yml - Override dev
services:
  app:
    volumes:
      - ./backend:/var/www  # Mount local source
    environment:
      - APP_DEBUG=true
```

```yaml
# docker-compose.prod.yml - Override prod
services:
  app:
    # Pas de volume mount (code copié dans image)
    environment:
      - APP_DEBUG=false
      - APP_ENV=production
```

Usage :
```bash
# Dev
docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d

# Prod
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
```

### 2. Named Volumes

Utiliser des volumes nommés pour persister les données :

```yaml
volumes:
  # Vendor/cache partagé
  php_vendor:
    driver: local
  nuxt_node_modules:
    driver: local

  # Données persistantes
  db_data:
    driver: local
  redis_data:
    driver: local
```

### 3. Health Checks

Définir des health checks pour les dépendances :

```yaml
services:
  app:
    depends_on:
      db:
        condition: service_healthy

  db:
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s
```

### 4. Multi-stage Build

Optimiser la taille des images :

```dockerfile
# Builder stage
FROM composer:2 as vendor
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader --no-scripts

# App stage
FROM php:8.3-fpm-alpine
COPY --from=vendor /app/vendor /app/vendor
COPY . /app
```

### 5. Init Containers

Utiliser des conteneurs d'initialisation :

```yaml
services:
  app:
    depends_on:
      - db-init

  db-init:
    image: postgres:16-alpine
    depends_on:
      - db
    command: >
      sh -c "
        until pg_isready -U postgres; do sleep 1; done &&
        psql -U postgres -c 'CREATE DATABASE IF NOT EXISTS myapp;'
      "
```

### 6. Sidecar Pattern

Conteneur auxiliaire pour le logging :

```yaml
services:
  app:
    build: ./docker/php

  log-rotate:
    image: blacklabelops/logrotate
    volumes:
      - ./logs:/logs
      - /var/lib/docker/containers:/var/lib/docker/containers:ro
```

### 7. Service Discovery

Utiliser les noms de service comme DNS :

```yaml
services:
  api:
    environment:
      - DB_HOST=db  # Résout vers le conteneur db
      - REDIS_HOST=redis

  db:
    image: postgres:16
```

### 8. Environment Variables Substitution

Substitution intelligente des variables :

```yaml
services:
  app:
    environment:
      # Variable du système hôte
      - UID=${UID:-1000}
      - GID=${GID:-1000}
      # Variable par défaut
      - APP_ENV=${APP_ENV:-local}
      # Variable obligatoire (erreur si manquante)
      - APP_KEY=${APP_KEY}
```

### 9. Volume Caching

Cache des dépendances avec volumes :

```dockerfile
# Dans Dockerfile
VOLUME ["/var/www/vendor"]
VOLUME ["/app/node_modules"]
```

```yaml
# Dans docker-compose.yml
volumes:
  # Garde le cache entre rebuilds
  php_vendor:
  nuxt_node_modules:
```

### 10. Restart Policies

Politiques de restart appropriées :

```yaml
services:
  # Services critiques : toujours redémarrer
  app:
    restart: unless-stopped

  # Services de dev : ne pas redémarrer en prod
  mailhog:
    restart: "no"
    profiles:
      - dev

  # Background jobs : redémarrer avec délai
  queue:
    restart: always
    deploy:
      restart_policy:
        delay: 5s
        max_attempts: 3
```

## Anti-Patterns

### 1. Latest Tag

```yaml
# ❌ Mauvais
image: postgres:latest

# ✅ Bon
image: postgres:16-alpine
```

### 2. Root User

```yaml
# ❌ Mauvais
user: root

# ✅ Bon
user: "1000:1000"  # UID:GID
```

### 3. Secrets en Clair

```yaml
# ❌ Mauvais
environment:
  - PASSWORD=secret123

# ✅ Bon ( utiliser Docker Secrets ou .env)
environment:
  - PASSWORD=${PASSWORD}
```

### 4. Ports Différents

```yaml
# ❌ Mauvais (conflit en prod)
ports:
  - "80:80"
  - "8000:80"

# ✅ Bon
ports:
  - "${API_PORT:-8000}:80"
```

### 5. Images Lourdes

```dockerfile
# ❌ Mauvais
FROM ubuntu:latest
RUN apt-get install php-cli

# ✅ Bon
FROM php:8.3-cli-alpine
```

## Optimisations

### Build Context

```yaml
# ❌ Mauvais (envoie tout le contexte)
services:
  app:
    build: .

# ✅ Bon (contexte ciblé)
services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
      target: production
```

### Cache Mounts

```yaml
services:
  app:
    build:
      cache_from:
        - myapp:cache
      target: builder
    volumes:
      - /var/www/app/node_modules
```

### Parallel Builds

```bash
# Build en parallèle
docker-compose build --parallel app frontend
```

## Scripts Utiles

```bash
#!/bin/bash
# scripts/docker-up.sh

echo "Starting Docker environment..."

# Créer les réseaux si nécessaires
docker network create app_network 2>/dev/null || true

# Démarrer les services
docker-compose up -d

# Attendre que la DB soit prête
echo "Waiting for database..."
docker-compose exec -T db pg_isready -U postgres --timeout=30

# Exécuter les migrations
echo "Running migrations..."
docker-compose exec -T app php artisan migrate --force

echo "Environment ready!"
```

## Ressources

- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Production Examples](https://github.com/docker/awesome-compose)
