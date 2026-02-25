# Docker Compose - Production

Guide pour déployer des applications Docker Compose en production.

## Principes de Production

| Principe | Dév | Prod |
|----------|-----|------|
| **Code source** | Mount local | Copié dans image |
| **Environment** | APP_DEBUG=true | APP_ENV=production |
| **Ports** | Variable | Fixe documenté |
| **Restart** | unless-stopped | always + healthchecks |
| **Logs** | stdout (dev) | Centralisés |
| **Resources** | Illimité | Limits configurés |
| **Security** | Open | Restreint |

## docker-compose.prod.yml

```yaml
version: '3.9'

# Override pour production
services:
  # Backend
  api:
    restart: always
    environment:
      - APP_ENV=production
      - APP_DEBUG=false
      - LOG_CHANNEL=daily
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
        reservations:
          cpus: '0.5'
          memory: 256M
    healthcheck:
      test: ["CMD", "php-fpm-healthcheck"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 60s
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
    networks:
      - internal
      - external

  # Frontend
  frontend:
    restart: always
    environment:
      - NUXT_ENV=production
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 256M
        reservations:
          cpus: '0.25'
          memory: 128M
    networks:
      - external

  # Database
  db:
    restart: always
    environment:
      - POSTGRES_DB=${DB_DATABASE}
      - POSTGRES_USER=${DB_USERNAME}
      - POSTGRES_PASSWORD=${DB_PASSWORD}
    volumes:
      - db_data:/var/lib/postgresql/data
    deploy:
      resources:
        limits:
          cpus: '2.0'
          memory: 1G
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USERNAME}"]
      interval: 10s
      timeout: 5s
      retries: 5
    networks:
      - internal

# Réseaux
networks:
  internal:
    internal: true  # Pas d'accès Internet
  external:
    # Avec accès Internet (si nécessaire)
```

## Multi-stage Dockerfile pour Production

```dockerfile
# docker/php/Dockerfile
ARG PHP_VERSION=8.3
FROM php:${PHP_VERSION}-fpm-alpine AS base

# Install dependencies
RUN apk add --no-cache \
    git curl zip unzip libpng-dev libzip-dev \
    postgresql-dev icu-dev oniguruma-dev

# Install PHP extensions
RUN docker-php-ext-install \
    pdo pdo_pgsql pgsql zip mbstring \
    exif pcntl bcmath gd intl opcache

# Install Redis
RUN apk add --no-cache --virtual .build-deps $PHPIZE_DEPS \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apk del .build-deps

# Optimisation pour production
RUN docker-php-ext-opcache --enable-opcache && \
    docker-php-ext-opcache --ini-opcache \
    opcache.memory_consumption=256 \
    opcache.interned_strings_buffer=16 \
    opcache.max_accelerated_files=10000 \
    opcache.revalidate_freq=60 \
    opcache.fast_shutdown=1 \
    opcache.enable_cli=0

# Composer stage
FROM composer:2.7 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install \
    --no-dev \
    --optimize-autoloader \
    --no-scripts \
    --prefer-dist \
    --no-autoloader-loader
    && rm -rf /root/.composer/

# Application stage
FROM base AS app
WORKDIR /var/www

# Copy vendor from composer stage
COPY --from=vendor --chown=www-data:www-data /app /var/www

# Copy application
COPY --chown=www-data:www-data . /var/www

# Fix permissions
RUN chmod -R 775 storage bootstrap/cache || true
RUN chown -R www-data:www-data /var/www

EXPOSE 9000

CMD ["php-fpm"]
```

## Nuxt Production Dockerfile

```dockerfile
# docker/nuxt/Dockerfile
ARG NODE_VERSION=20
FROM node:${NODE_VERSION}-alpine AS base

# Install dependencies for native modules
RUN apk add --no-cache python3 make g++

WORKDIR /app

# Dependencies stage
FROM base AS builder
COPY package*.json pnpm-lock.yaml* ./
RUN corepack enable pnpm && pnpm install --frozen-lockfile

COPY . .
RUN pnpm run build

# Production stage
FROM base AS production
ENV NUXT_HOST=0.0.0.0
ENV NUXT_PORT=3000
ENV NUXT_APP_PORT=3000
ENV NODE_ENV=production
ENV NUXT_ENV=production

RUN addgroup -g node node && \
    adduser -D -u 1000 -G node node

# Copy built files
COPY --from=builder --chown=node:node /app/.output /app/.output

USER node

EXPOSE 3000

CMD ["node", ".output/server/index.mjs"]
```

## Secrets Management

### Environment Variables

```bash
# .env.production (NE PAS COMMIT)
DB_PASSWORD=<strong-password>
JWT_SECRET=<jwt-secret-key>
API_KEYS=<api-keys>
```

### Docker Secrets (Swarm)

```yaml
# docker-compose.yml
version: '3.8'

services:
  api:
    secrets:
      - db_password
      - jwt_secret

secrets:
  db_password:
    external: true
  jwt_secret:
    external: true
```

```bash
# Créer les secrets
echo "strong_password" | docker secret create db_password -
echo "jwt_secret_key" | docker secret create jwt_secret -
```

## SSL/TLS Configuration

```yaml
services:
  nginx:
    image: nginx:alpine
    ports:
      - "443:443"
      - "80:80"
    volumes:
      - ./docker/nginx/ssl:/etc/nginx/ssl:ro
      - ./docker/nginx/nginx.conf:/etc/nginx/nginx.conf:ro
    networks:
      - external
    command: >
      sh -c "
        if [ -f /etc/nginx/ssl/cert.pem ]; then
          nginx -g 'daemon off;'
        else
          echo 'No SSL certificate, HTTP only...'
          nginx -g 'daemon off;'
        fi
      "
```

## Log Management

### Centralised Logging

```yaml
services:
  api:
    logging:
      driver: syslog
      options:
        syslog-address: "logs.provider:514"
        tag: "api"
```

### Log Rotation

```yaml
services:
  api:
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

## Deployment Strategies

### Blue-Green Deployment

```bash
# Déployer nouvelle version
docker-compose -f docker-compose.blue.yml up -d

# Tester
# Si OK: switch trafic
# Si NOK: rollback
docker-compose -f docker-compose.green.yml up -d
```

### Rolling Update

```bash
# Update progressif
docker-compose up -d --no-deps --build api

# Wait for healthcheck
docker-compose ps
```

### Zero Downtime

```yaml
# Plusieurs instances
services:
  api:
    deploy:
      replicas: 3
      update_config:
        parallelism: 1
        delay: 10s
        order: start-first
        failure_action: rollback
```

## Backup Strategy

```yaml
# Backup script
services:
  backup:
    image: postgres:16-alpine
    volumes:
      - db_data:/data
      - ./backups:/backups
    command: >
      sh -c "
      pg_dump -h db -U postgres -d production |
      gzip > /backups/db_$$(date +%Y%m%d_%H%M%S).sql.gz
      "
    networks:
      - internal
```

## Monitoring

```yaml
services:
  # Prometheus
  prometheus:
    image: prom/prometheus:latest
    volumes:
      - ./docker/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml
    ports:
      - "9090:9090"
    networks:
      - monitoring

  # Grafana
  grafana:
    image: grafana/grafana:latest
    ports:
      - "3001:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=${GRAFANA_PASSWORD}
    volumes:
      - grafana_data:/var/lib/grafana
    networks:
      - monitoring

networks:
  monitoring:
```

## Security Checklist

- [ ] Utiliser des tags de version spécifiques (pas `latest`)
- [ ] Exécuter en non-root (`USER node`, `USER www-data`)
- [ ] Scanners de vulnérabilités (`docker scan`)
- [ ] Secrets via Docker Secrets ou env files (jamais dans git)
- [ ] Read-only filesystems pour les conteneurs si possible
- [ ] Resource limits pour éviter DoS
- [ ] Networks isolés (internal vs external)
- [ ] TLS/SSL pour les communications externes
- [ ] Logs centralisés et sécurisés
- [ ] Health checks pour tous les services

## Commandes

```bash
# Build production images
docker-compose -f docker-compose.yml -f docker-compose.prod.yml build

# Deploy
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Scale services
docker-compose -f docker-compose.prod.yml up -d --scale api=3

# Update specific service
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --no-deps --build api

# View status
docker-compose -f docker-compose.yml -f docker-compose.prod.yml ps

# View logs
docker-compose -f docker-compose.yml -f docker-compose.prod.yml logs -f api

# Down
docker-compose -f docker-compose.yml -f docker-compose.prod.yml down
```
