# Docker Compose Template: Laravel + Nuxt

Template complet pour une application fullstack avec Laravel (API) et Nuxt (Frontend).

## docker-compose.yml

```yaml
version: '3.9'

services:
  # ============================================
  # BACKEND - Laravel
  # ============================================
  api:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
      args:
        PHP_VERSION: 8.3
    container_name: ${APP_NAME:-fullstack}_api
    restart: unless-stopped
    working_dir: /var/www
    volumes:
      - ./backend:/var/www
      - php_vendor:/var/www/vendor
    environment:
      - APP_NAME=${APP_NAME}
      - APP_ENV=${APP_ENV:-local}
      - APP_KEY=${APP_KEY}
      - APP_DEBUG=${APP_DEBUG:-true}
      - APP_URL=${APP_URL:-http://localhost}
      - LOG_CHANNEL=stack
      - DB_CONNECTION=pgsql
      - DB_HOST=db
      -DB_PORT=5432
      - DB_DATABASE=${DB_DATABASE}
      - DB_USERNAME=${DB_USERNAME}
      - DB_PASSWORD=${DB_PASSWORD}
      - CACHE_DRIVER=redis
      - SESSION_DRIVER=redis
      - QUEUE_CONNECTION=redis
      - REDIS_HOST=redis
      - REDIS_PORT=6379
      - SANCTUM_STATEFUL_DOMAINS=${APP_URL}
    networks:
      - fullstack
    depends_on:
      db:
        condition: service_healthy
      redis:
        condition: service_started

  api-nginx:
    image: nginx:1.25-alpine
    container_name: ${APP_NAME:-fullstack}_api_nginx
    restart: unless-stopped
    ports:
      - "${API_PORT:-8000}:80"
    volumes:
      - ./backend:/var/www
      - ./docker/nginx/api.conf:/etc/nginx/conf.d/default.conf:ro
    networks:
      - fullstack
    depends_on:
      - api

  api-queue:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
    container_name: ${APP_NAME:-fullstack}_api_queue
    restart: unless-stopped
    working_dir: /var/www
    command: php artisan queue:work --sleep=3 --tries=3 --max-time=3600
    volumes:
      - ./backend:/var/www
      - php_vendor:/var/www/vendor
    environment:
      - APP_NAME=${APP_NAME}
      - APP_ENV=${APP_ENV:-local}
      - DB_CONNECTION=pgsql
      - DB_HOST=db
      - DB_DATABASE=${DB_DATABASE}
      - DB_USERNAME=${DB_USERNAME}
      - DB_PASSWORD=${DB_PASSWORD}
      - CACHE_DRIVER=redis
      - QUEUE_CONNECTION=redis
      - REDIS_HOST=redis
      - REDIS_PORT=6379
    networks:
      - fullstack
    depends_on:
      - db
      - redis

  api-scheduler:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
    container_name: ${APP_NAME:-fullstack}_api_scheduler
    restart: unless-stopped
    working_dir: /var/www
    command: php artisan schedule:work
    volumes:
      - ./backend:/var/www
      - php_vendor:/var/www/vendor
    environment:
      - APP_NAME=${APP_NAME}
      - APP_ENV=${APP_ENV:-local}
      - DB_CONNECTION=pgsql
      - DB_HOST=db
      - DB_DATABASE=${DB_DATABASE}
      - DB_USERNAME=${DB_USERNAME}
      - DB_PASSWORD=${DB_PASSWORD}
    networks:
      - fullstack
    depends_on:
      - db

  # ============================================
  # FRONTEND - Nuxt
  # ============================================
  frontend:
    build:
      context: ./docker/nuxt
      dockerfile: Dockerfile
      args:
        NODE_VERSION: 20
    container_name: ${APP_NAME:-fullstack}_frontend
    restart: unless-stopped
    ports:
      - "${FRONTEND_PORT:-3000}:3000"
    environment:
      - NUXT_HOST=0.0.0.0
      - NUXT_PORT=3000
      - NUXT_API_BASE_URL=http://api-nginx:80
      - NUXT_PUBLIC_API_BASE_URL=http://localhost:${API_PORT:-8000}
    volumes:
      - ./frontend:/app
      - nuxt_node_modules:/app/node_modules
      - nuxt_nuxt:/app/.nuxt
    networks:
      - fullstack
    depends_on:
      - api-nginx

  # ============================================
  # DATABASES
  # ============================================
  db:
    image: postgres:16-alpine
    container_name: ${APP_NAME:-fullstack}_db
    restart: unless-stopped
    environment:
      - POSTGRES_DB=${DB_DATABASE}
      - POSTGRES_USER=${DB_USERNAME}
      - POSTGRES_PASSWORD=${DB_PASSWORD}
      - POSTGRES_INITDB_ARGS=--encoding=UTF8
      - TZ=${TZ:-UTC}
    volumes:
      - db_data:/var/lib/postgresql/data
    ports:
      - "${DB_PORT:-5432}:5432"
    networks:
      - fullstack
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USERNAME} -d ${DB_DATABASE}"]
      interval: 10s
      timeout: 5s
      retries: 5

  # ============================================
  # CACHE & QUEUE
  # ============================================
  redis:
    image: redis:7-alpine
    container_name: ${APP_NAME:-fullstack}_redis
    restart: unless-stopped
    command: redis-server --appendonly yes --requirepass ${REDIS_PASSWORD:-}
    volumes:
      - redis_data:/data
    ports:
      - "${REDIS_PORT:-6379}:6379"
    networks:
      - fullstack

  # ============================================
  # ADMIN TOOLS
  # ============================================
  mailhog:
    image: mailhog/mailhog:latest
    container_name: ${APP_NAME:-fullstack}_mailhog
    restart: unless-stopped
    ports:
      - "${MAILHOG_PORT:-8025}:8025"
    networks:
      - fullstack

  adminer:
    image: adminer:latest
    container_name: ${APP_NAME:-fullstack}_adminer
    restart: unless-stopped
    ports:
      - "${ADMINER_PORT:-8080}:8080"
    environment:
      - ADMINER_DEFAULT_SERVER=db
      - ADMINER_DESIGN=nette
    networks:
      - fullstack

networks:
  fullstack:
    driver: bridge
    ipam:
      config:
        - subnet: ${SUBNET:-172.20.0.0/16}

volumes:
  php_vendor:
    driver: local
  nuxt_node_modules:
    driver: local
  nuxt_nuxt:
    driver: local
  db_data:
    driver: local
  redis_data:
    driver: local
```

## Dockerfile PHP

```dockerfile
# docker/php/Dockerfile
ARG PHP_VERSION=8.3
FROM php:${PHP_VERSION}-fpm-alpine AS base

# Install system dependencies
RUN apk add --no-cache \
    git \
    curl \
    libpng-dev \
    libzip-dev \
    zip \
    unzip \
    postgresql-dev \
    icu-dev \
    oniguruma-dev

# Install PHP extensions
RUN docker-php-ext-configure pgsql -with-pgsql=/usr/local/pgsql \
    && docker-php-ext-install \
    pdo \
    pdo_pgsql \
    pgsql \
    zip \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    intl \
    opcache

# Install Redis extension
RUN apk add --no-cache --virtual .build-deps $PHPIZE_DEPS \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apk del .build-deps

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www

# Copy application
COPY --chown=www-data:www-data . /var/www

# Fix permissions
RUN chown -R www-data:www-data /var/www \
    && chmod -R 755 /var/www/storage

# Expose port
EXPOSE 9000

CMD ["php-fpm"]
```

## Dockerfile Nuxt

```dockerfile
# docker/nuxt/Dockerfile
ARG NODE_VERSION=20
FROM node:${NODE_VERSION}-alpine

# Set working directory
WORKDIR /app

# Copy package files
COPY package*.json ./
COPY pnpm-lock.yaml* ./

# Install pnpm and dependencies
RUN npm install -g pnpm && pnpm install --frozen-lockfile

# Copy source
COPY . .

# Build
RUN pnpm build

# Expose port
EXPOSE 3000

# Start
CMD ["pnpm", "start"]
```

## Nginx Configuration

```nginx
# docker/nginx/api.conf
server {
    listen 80;
    server_name localhost;
    root /var/www/public;
    index index.php index.html;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        fastcgi_pass api:9000;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }

    # Laravel Horizon
    location /horizon {
        try_files $uri $uri/ /index.php?$query_string;
    }
}
```

## .env.example

```bash
# Application
APP_NAME=MyApp
APP_ENV=local
APP_KEY=base64:generated-key
APP_DEBUG=true
APP_URL=http://localhost

# Ports
API_PORT=8000
FRONTEND_PORT=3000
DB_PORT=5432
REDIS_PORT=6379
MAILHOG_PORT=8025
ADMINER_PORT=8080

# Database
DB_CONNECTION=pgsql
DB_HOST=db
DB_PORT=5432
DB_DATABASE=myapp
DB_USERNAME=myapp
DB_PASSWORD=secret

# Redis
REDIS_HOST=redis
REDIS_PASSWORD=
```
