# Docker - Multi-Stage Builds

Guide des builds multi-stage pour optimiser les images Docker.

## Concept

### Pourquoi Multi-Stage ?

Les builds multi-stage permettent de :
- **Réduire la taille** de l'image finale
- **Séparer** les dépendances de build et de runtime
- **Améliorer** la sécurité (pas d'outils de build en production)
- **Optimiser** le cache des layers

### Structure

```dockerfile
# Stage 1: Build
FROM node:20 AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# Stage 2: Production
FROM node:20-alpine AS production
WORKDIR /app
COPY --from=builder /app/dist ./dist
CMD ["node", "dist/index.js"]
```

## Laravel Multi-Stage

### Dockerfile Complet

```dockerfile
# ==========================================
# Stage 1: Dependencies
# ==========================================
FROM composer:2 AS vendor

WORKDIR /app

COPY composer.json composer.lock ./

RUN composer install \
    --no-dev \
    --no-scripts \
    --no-autoloader \
    --prefer-dist \
    --no-progress \
    --no-interaction \
    --optimize-autoloader

# ==========================================
# Stage 2: Frontend Build
# ==========================================
FROM node:20-alpine AS frontend

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# ==========================================
# Stage 3: Production Image
# ==========================================
FROM php:8.3-fpm-alpine AS production

# Extensions PHP
RUN apk add --no-cache \
    php81-fpm \
    php81-pdo \
    php81-pdo_mysql \
    php81-mbstring \
    php81-xml \
    php81-curl \
    php81-zip \
    php81-bcmath \
    php81-opcache

# Configuration PHP
COPY docker/php/php.ini $PHP_INI_DIR/conf.d/
COPY docker/php/opcache.ini $PHP_INI_DIR/conf.d/

WORKDIR /var/www/html

# Copier depuis les stages précédents
COPY --from=vendor /app/vendor ./vendor
COPY --from=frontend /app/public/build ./public/build
COPY . .

# Permissions
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html/storage

USER www-data

EXPOSE 9000

CMD ["php-fpm"]
```

### Détails des Stages

#### Stage 1: Vendor

```dockerfile
FROM composer:2 AS vendor

WORKDIR /app

# Uniquement composer.json et composer.lock
# pour tirer parti du cache
COPY composer.json composer.lock ./

# Installation des dépendances
RUN composer install \
    --no-dev \
    --no-scripts \
    --no-autoloader \
    --prefer-dist \
    --no-progress
```

**Avantages**:
- Le cache est invalide seulement si composer.json/lock changent
- Les modifications du code ne forcent pas une réinstallation

#### Stage 2: Frontend

```dockerfile
FROM node:20-alpine AS frontend

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build
```

**Avantages**:
- Sépare les dépendances Node du runtime PHP
- Les artefacts de build restent dans cette stage

#### Stage 3: Production

```dockerfile
FROM php:8.3-fpm-alpine AS production

# Extensions minimales uniquement
RUN apk add --no-cache \
    php81-fpm \
    php81-pdo_mysql \
    php81-mbstring \
    php81-xml \
    php81-curl \
    php81-zip

WORKDIR /var/www/html

# Copier uniquement ce qui est nécessaire
COPY --from=vendor /app/vendor ./vendor
COPY --from=frontend /app/public ./public
COPY . .

# Pas de node_modules, pas de build tools
```

## Nuxt Multi-Stage

### Dockerfile Optimisé

```dockerfile
# ==========================================
# Stage 1: Dependencies
# ==========================================
FROM node:20-alpine AS deps

WORKDIR /app

# Install pnpm
RUN corepack enable pnpm

COPY package.json pnpm-lock.yaml ./

RUN pnpm install --frozen-lockfile

# ==========================================
# Stage 2: Builder
# ==========================================
FROM node:20-alpine AS builder

WORKDIR /app

RUN corepack enable pnpm

# Copy dependencies from deps stage
COPY --from=deps /app/node_modules ./node_modules

# Copy source files
COPY . .

# Build arguments
ARG NUXT_PUBLIC_API_URL
ENV NUXT_PUBLIC_API_URL=${NUXT_PUBLIC_API_URL}

# Build the application
RUN pnpm run build

# ==========================================
# Stage 3: Runner
# ==========================================
FROM node:20-alpine AS runner

WORKDIR /app

# Create non-root user
RUN addgroup -g 1001 -S nodejs
RUN adduser -S nextjs -u 1001

# Set environment
ENV NODE_ENV=production
ENV NUXT_HOST=0.0.0.0
ENV NUXT_PORT=3000

# Copy built files from builder
COPY --from=builder /app/.output ./.output
COPY --from=builder /app/package.json ./package.json

# Set permissions
RUN chown -R nextjs:nodejs /app

USER nextjs

EXPOSE 3000

# Start the application
CMD ["node", ".output/server/index.mjs"]
```

### Docker Compose pour Build

```yaml
services:
  nuxt:
    build:
      context: ./frontend
      dockerfile: Dockerfile
      args:
        - NUXT_PUBLIC_API_URL=http://nginx/api
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
```

## Optimisations

### Layer Ordering

```dockerfile
# ❌ Mauvais - Cache invalidé souvent
COPY . .
RUN composer install

# ✅ Bon - Dependencies en premier
COPY composer.json composer.lock ./
RUN composer install
COPY . .
```

### .dockerignore

```text
# .dockerignore
.git
.gitignore
README.md
.env
.env.backup
node_modules
vendor
npm-debug.log
*.log
storage/*.key
public/hot
public/storage
```

### BuildKit

```bash
# Activer BuildKit
export DOCKER_BUILDKIT=1

# Utiliser
docker build --ssh default .
```

### Cache Mounts

```dockerfile
# Utiliser le cache de montage pour les dépendances
RUN --mount=type=cache,target=/root/.npm \
    npm ci
```

## Patterns Courants

### Application + Web Server

```dockerfile
# Stage PHP-FPM
FROM php:8.3-fpm-alpine AS php
# ... configuration PHP ...

# Stage Nginx
FROM nginx:alpine AS nginx
# ... configuration Nginx ...

# Stage Final
FROM alpine:latest
COPY --from=php /var/www/html /var/www/html
COPY --from=nginx /etc/nginx /etc/nginx
```

### Base Image Commune

```dockerfile
# ==========================================
# Base Image
# ==========================================
FROM php:8.3-fpm-alpine AS base

# Install common dependencies
RUN apk add --no-cache \
    php81-fpm \
    php81-pdo_mysql \
    php81-mbstring \
    php81-xml \
    php81-curl

WORKDIR /var/www/html

# ==========================================
# Development
# ==========================================
FROM base AS development

# Install dev dependencies
RUN apk add --no-cache git

# Install Xdebug
RUN pecl install xdebug \
    && docker-php-ext-enable xdebug

# Copy source
COPY . .

RUN composer install
RUN chown -R www-data:www-data .

USER www-data

# ==========================================
# Production
# ==========================================
FROM base AS production

# Copy vendor
COPY --from=vendor /app/vendor ./vendor

# Copy application files
COPY . .

# Optimize for production
RUN composer dump-autoload --optimize --classmap-authoritative \
    && php artisan config:cache \
    && php artisan route:cache \
    && php artisan view:cache

RUN chown -R www-data:www-data .

USER www-data
```

## Comparaison de Taille

```bash
# Sans multi-stage
php:8.3-fpm           450MB
+ vendor              +150MB
+ node_modules        +300MB
= Total               ~900MB

# Avec multi-stage
php:8.3-fpm-alpine     50MB
+ vendor              +50MB
= Production           ~100MB
```

## Debug Multi-Stage

### Voir les Layers

```bash
docker history myapp:latest
```

### Explorer une Stage

```bash
# Créer un conteneur à partir d'une stage
docker create --name debug-builder myapp:latest builder

# Copier des fichiers
docker cp debug-builder:/app/node_modules ./node_modules

# Nettoyer
docker rm debug-builder
```

### Target Spécifique

```bash
# Builder seulement une stage
docker build --target builder -t myapp:builder .

# Utiliser une stage intermédiaire
docker run --rm myapp:builder bash
```

## Bonnes Pratiques

### 1. Ordre des Instructions

```dockerfile
# 1. Variables d'environnement
ENV NODE_ENV=production

# 2. Dependencies (avec cache)
COPY package*.json ./
RUN npm ci

# 3. Source (change souvent)
COPY . .

# 4. Build
RUN npm run build

# 5. Runtime
FROM node:20-alpine
COPY --from=builder /app/dist ./dist
```

### 2. Copies Spécifiques

```dockerfile
# ❌ Copier tout
COPY . .

# ✅ Copier seulement ce qui est nécessaire
COPY composer.json composer.lock ./
COPY app/ ./app
COPY config/ ./config
COPY database/ ./database
```

### 3. .dockerignore

```text
# .dockerignore
.git
.gitignore
README.md
*.md
.env
.env.*
node_modules
vendor
storage/*.key
public/build
public/hot
```

### 4. Minimiser les Layers

```dockerfile
# ❌ Plusieurs RUN
RUN apk add git
RUN apk add curl
RUN apk add zip

# ✅ Un seul RUN
RUN apk add --no-cache git curl zip
```

### 5. Utiliser Alpine

```dockerfile
# ❌ Image complète
FROM node:20        # ~900MB

# ✅ Alpine
FROM node:20-alpine # ~120MB
```

## Exemples Complets

### Laravel + Nuxt Full Stack

```dockerfile
# ==========================================
# Stage 1: PHP Vendor
# ==========================================
FROM composer:2 AS php-vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --prefer-dist --no-scripts

# ==========================================
# Stage 2: Nuxt Dependencies
# ==========================================
FROM node:20-alpine AS nuxt-deps
WORKDIR /app
RUN corepack enable pnpm
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

# ==========================================
# Stage 3: Nuxt Build
# ==========================================
FROM node:20-alpine AS nuxt-builder
WORKDIR /app
RUN corepack enable pnpm
COPY --from=nuxt-deps /app/node_modules ./node_modules
COPY . .
RUN pnpm run build

# ==========================================
# Stage 4: Laravel Application
# ==========================================
FROM php:8.3-fpm-alpine AS laravel
WORKDIR /var/www/html
RUN apk add --no-cache php81-pdo_mysql php81-mbstring php81-xml
COPY --from=php-vendor /app/vendor ./vendor
COPY . .
RUN chown -R www-data:www-data .

# ==========================================
# Stage 5: Nuxt Runtime
# ==========================================
FROM node:20-alpine AS nuxt
WORKDIR /app
RUN addgroup -g 1001 -S nodejs
RUN adduser -S nextjs -u 1001
COPY --from=nuxt-builder /app/.output ./.output
USER nextjs
ENV NODE_ENV=production
EXPOSE 3000
CMD ["node", ".output/server/index.mjs"]
```

## Checklist

### Pour les Builds Multi-Stage

- [ ] Séparer les dépendances de build
- [ ] Utiliser des images alpine pour la production
- [ ] Ordonner les instructions pour le cache
- [ ] Copier uniquement les fichiers nécessaires
- [ ] Créer un utilisateur non-root
- [ ] Nettoyer les fichiers temporaires
- [ ] Utiliser .dockerignore
- [ ] Tester la taille de l'image finale

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les fondamentaux Docker
- Voir [compose.md](compose.md) pour Docker Compose
