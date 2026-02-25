---
name: docker
description: This skill should be used when the user asks to "create Dockerfile", "Docker Compose", "containerize app", "Docker for Laravel", "Docker for Nuxt", "multi-stage build", "dockerize", or works with Docker containers and images. Covers Docker containers, Docker Compose, multi-stage builds, and Laravel/Nuxt development environments.
version: 1.0.0
user-invocable: true
category: devops
tags: [docker, containers, docker-compose, multi-stage, laravel-docker, nuxt-docker]
related-skills: laravel, vue-js, mysql, postgresql
references: references/overview.md, references/compose.md, references/multi-stage.md
license: MIT
---

# Docker Skill

Guidance for containerizing applications with Docker, Docker Compose, and multi-stage builds.

## Quick Start

```dockerfile
# Dockerfile for Laravel
FROM php:8.3-fpm AS base

WORKDIR /var/www/html

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git curl zip unzip

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copy application files
COPY . .

# Install dependencies
RUN composer install --no-dev --optimize-autoloader

RUN chown -R www-data:www-data /var/www/html
```

## When to Use

Activate this skill when:
- Creating or modifying Dockerfiles
- Setting up Docker Compose for development
- Containerizing Laravel or Nuxt applications
- Building production images with multi-stage builds
- User mentions "Docker", "container", "dockerize"

## Critical Rules

1. **Use multi-stage builds** - Separate build and runtime dependencies
2. **Layer caching** - Order Dockerfile instructions by change frequency
3. **Minimal base images** - Use alpine or slim variants when possible
4. **Don't run as root** - Create non-root users in containers
5. **Use .dockerignore** - Exclude unnecessary files from build context

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Docker fundamentals |
| **Compose** | [compose.md](references/compose.md) | Multi-container setups |
| **Multi-stage** | [multi-stage.md](references/multi-stage.md) | Production builds |

## Quick Reference

### Laravel Dockerfile

```dockerfile
# Multi-stage Dockerfile for Laravel

# Stage 1: Dependencies
FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --prefer-dist

# Stage 2: Build frontend
FROM node:20 AS frontend
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN corepack enable pnpm && pnpm install
COPY . .
RUN pnpm build

# Stage 3: Production image
FROM php:8.3-fpm-alpine AS production

# Install PHP extensions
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

WORKDIR /var/www/html

# Copy from previous stages
COPY --from=vendor /app/vendor ./vendor
COPY --from=frontend /app/public ./public
COPY . .

# Set permissions
RUN chown -R www-data:www-data /var/www/html

USER www-data

EXPOSE 9000
CMD ["php-fpm"]
```

### Nuxt Dockerfile

```dockerfile
# Multi-stage Dockerfile for Nuxt

# Stage 1: Dependencies
FROM node:20-alpine AS deps
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN corepack enable pnpm && pnpm install --frozen-lockfile

# Stage 2: Build
FROM node:20-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN corepack enable pnpm && pnpm build

# Stage 3: Production
FROM node:20-alpine AS runner
WORKDIR /app

ENV NUXT_HOST=0.0.0.0
ENV NUXT_PORT=3000
ENV NODE_ENV=production

RUN addgroup -g 1001 -S nodejs
RUN adduser -S nuxt -u 1001

COPY --from=builder /app/.output ./.output
COPY --from=builder /app/package.json ./package.json

USER nuxt

EXPOSE 3000
CMD ["node", ".output/server/index.mjs"]
```

### Docker Compose - Full Stack

```yaml
# docker-compose.yml
version: '3.8'

services:
  # Laravel/FPM Application
  app:
    build:
      context: ./backend
      dockerfile: Dockerfile
      target: production
    container_name: laravel-app
    restart: unless-stopped
    working_dir: /var/www/html
    volumes:
      - ./backend:/var/www/html
    environment:
      - APP_ENV=local
      - DB_HOST=mysql
      - REDIS_HOST=redis
    networks:
      - app-network

  # Nginx
  nginx:
    image: nginx:alpine
    container_name: nginx-server
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./backend:/var/www/html
      - ./docker/nginx/conf.d:/etc/nginx/conf.d
    depends_on:
      - app
    networks:
      - app-network

  # Nuxt Frontend
  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
    container_name: nuxt-frontend
    restart: unless-stopped
    ports:
      - "3000:3000"
    environment:
      - NUXT_PUBLIC_API_URL=http://nginx/api
    networks:
      - app-network

  # MySQL Database
  mysql:
    image: mysql:8.0
    container_name: mysql-db
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: ${DB_ROOT_PASSWORD}
      MYSQL_DATABASE: ${DB_DATABASE}
      MYSQL_USER: ${DB_USERNAME}
      MYSQL_PASSWORD: ${DB_PASSWORD}
    volumes:
      - mysql-data:/var/lib/mysql
    ports:
      - "3306:3306"
    networks:
      - app-network

  # Redis Cache
  redis:
    image: redis:alpine
    container_name: redis-cache
    restart: unless-stopped
    networks:
      - app-network

  # Mailhog for email testing
  mailhog:
    image: mailhog/mailhog
    container_name: mailhog
    ports:
      - "1025:1025"  # SMTP
      - "8025:8025"  # Web UI
    networks:
      - app-network

networks:
  app-network:
    driver: bridge

volumes:
  mysql-data:
    driver: local
```

### Docker Compose - Development

```yaml
# docker-compose.dev.yml
version: '3.8'

services:
  app:
    build:
      context: ./backend
      dockerfile: Dockerfile
      target: development
    volumes:
      - ./backend:/var/www/html
    environment:
      - APP_DEBUG=true
      - XDEBUG_MODE=develop,debug
      - XDEBUG_CONFIG=client_host=host.docker.internal
    ports:
      - "9003:9003"  # Xdebug

  mysql:
    ports:
      - "3306:3306"

  # Adminer for database management
  adminer:
    image: adminer
    ports:
      - "8080:8080"
```

### .dockerignore

```text
# .dockerignore for Laravel
.git
.gitignore
README.md
.env
.env.backup
.phpunit.result.cache

node_modules
npm-debug.log
yarn-error.log

# Build artifacts
public/hot
public/storage
storage/*.key

# IDE
.idea
.vscode
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Tests
tests
phpunit.xml
.phpunit.cache
```

### Common Docker Commands

```bash
# Build images
docker-compose build                    # Build all services
docker-compose build app               # Build specific service
docker-compose build --no-cache        # Rebuild without cache

# Start containers
docker-compose up                      # Start in foreground
docker-compose up -d                   # Start in background
docker-compose up app mysql            # Start specific services

# Stop containers
docker-compose down                    # Stop and remove containers
docker-compose stop                    # Stop (keep containers)

# View logs
docker-compose logs                    # All logs
docker-compose logs -f app             # Follow logs for app
docker-compose logs --tail=100 mysql   # Last 100 lines

# Execute commands
docker-compose exec app bash           # Shell in container
docker-compose exec app php artisan migrate
docker-compose exec mysql mysql -u root -p

# Cleanup
docker system prune -f                 # Remove unused data
docker volume prune -f                 # Remove unused volumes
docker image prune -f                  # Remove unused images

# View info
docker-compose ps                      # List containers
docker images                          # List images
docker volume ls                       # List volumes
```

### Nginx Configuration

```nginx
# docker/nginx/conf.d/app.conf
server {
    listen 80;
    server_name localhost;
    root /var/www/html/public;
    index index.php index.html;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        fastcgi_pass app:9000;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }

    # Gzip compression
    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
}
```

## Related Skills

- **laravel**: Laravel application structure
- **vue-js**: Vue/Nuxt frontend
- **mysql**: MySQL database
- **postgresql**: PostgreSQL database
