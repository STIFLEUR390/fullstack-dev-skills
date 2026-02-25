# Docker Compose

Guide pour les environnements multi-conteneurs avec Docker Compose.

## Configuration de Base

### Structure de Projet

```
project/
├── docker/
│   ├── php/
│   │   └── Dockerfile
│   ├── nginx/
│   │   └── nginx.conf
│   └── mysql/
│       └── my.cnf
├── backend/          # Laravel
├── frontend/         # Nuxt
└── docker-compose.yml
```

### docker-compose.yml Complet

```yaml
version: '3.8'

services:
  # Application PHP
  app:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
      target: app
    container_name: laravel-app
    restart: unless-stopped
    working_dir: /var/www/html
    volumes:
      - ./backend:/var/www/html
      - ./docker/php/local.ini:/usr/local/etc/php/conf.d/local.ini
    networks:
      - app-network
    environment:
      - APP_ENV=${APP_ENV:-local}
      - DB_HOST=mysql
      - REDIS_HOST=redis
      - BROADCAST_DRIVER=redis
      - CACHE_DRIVER=redis
      - SESSION_DRIVER=redis

  # Nginx
  nginx:
    image: nginx:alpine
    container_name: nginx-server
    restart: unless-stopped
    ports:
      - "${NGINX_PORT:-80}:80"
    volumes:
      - ./backend:/var/www/html
      - ./docker/nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./docker/nginx/conf.d:/etc/nginx/conf.d:ro
    depends_on:
      - app
    networks:
      - app-network

  # Nuxt Frontend (dev)
  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
    container_name: nuxt-frontend
    restart: unless-stopped
    ports:
      - "${NUXT_PORT:-3000}:3000"
    volumes:
      - ./frontend:/app
      - /app/node_modules
      - /app/.nuxt
    networks:
      - app-network
    environment:
      - NUXT_PUBLIC_API_URL=http://nginx/api
    command: pnpm dev

  # MySQL
  mysql:
    image: mysql:8.0
    container_name: mysql-db
    restart: unless-stopped
    ports:
      - "${MYSQL_PORT:-3306}:3306"
    environment:
      MYSQL_ROOT_PASSWORD: ${DB_ROOT_PASSWORD}
      MYSQL_DATABASE: ${DB_DATABASE}
      MYSQL_USER: ${DB_USERNAME}
      MYSQL_PASSWORD: ${DB_PASSWORD}
    volumes:
      - mysql-data:/var/lib/mysql
      - ./docker/mysql/my.cnf:/etc/mysql/conf.d/my.cnf:ro
    networks:
      - app-network
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5

  # Redis
  redis:
    image: redis:7-alpine
    container_name: redis-cache
    restart: unless-stopped
    ports:
      - "${REDIS_PORT:-6379}:6379}"
    volumes:
      - redis-data:/data
    networks:
      - app-network
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

  # Laravel Queue Worker
  queue:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
      target: app
    container_name: laravel-queue
    restart: unless-stopped
    working_dir: /var/www/html
    volumes:
      - ./backend:/var/www/html
    command: php artisan queue:work --sleep=3 --tries=3
    depends_on:
      - redis
      - mysql
    networks:
      - app-network
    environment:
      - APP_ENV=${APP_ENV:-local}
      - DB_HOST=mysql
      - REDIS_HOST=redis

  # Laravel Scheduler
  scheduler:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
      target: app
    container_name: laravel-scheduler
    restart: unless-stopped
    working_dir: /var/www/html
    volumes:
      - ./backend:/var/www/html
    command: php artisan schedule:work
    depends_on:
      - mysql
    networks:
      - app-network

  # Mailhog (dev uniquement)
  mailhog:
    image: mailhog/mailhog
    container_name: mailhog
    restart: unless-stopped
    ports:
      - "${MAILHOG_SMTP_PORT:-1025}:1025"
      - "${MAILHOG_UI_PORT:-8025}:8025}"
    networks:
      - app-network
    profiles:
      - dev

networks:
  app-network:
    driver: bridge

volumes:
  mysql-data:
    driver: local
  redis-data:
    driver: local
```

## Services Courants

### PHP-FPM

```yaml
app:
  build:
    context: ./docker/php
    dockerfile: Dockerfile
  working_dir: /var/www/html
  volumes:
    - ./backend:/var/www/html
```

### Nginx

```yaml
nginx:
  image: nginx:alpine
  ports:
    - "80:80"
  volumes:
    - ./backend:/var/www/html
    - ./docker/nginx/conf.d:/etc/nginx/conf.d
  depends_on:
    - app
```

### MySQL

```yaml
mysql:
  image: mysql:8.0
  environment:
    MYSQL_ROOT_PASSWORD: secret
    MYSQL_DATABASE: app
    MYSQL_USER: app
    MYSQL_PASSWORD: secret
  volumes:
    - mysql-data:/var/lib/mysql
```

### PostgreSQL

```yaml
postgres:
  image: postgres:16-alpine
  environment:
    POSTGRES_DB: app
    POSTGRES_USER: app
    POSTGRES_PASSWORD: secret
  volumes:
    - postgres-data:/var/lib/postgresql/data
```

### Redis

```yaml
redis:
  image: redis:7-alpine
  command: redis-server --appendonly yes
  volumes:
    - redis-data:/data
```

### Adminer

```yaml
adminer:
  image: adminer
  ports:
    - "8080:8080"
  depends_on:
    - mysql
```

## Commandes

### Démarrage

```bash
# Démarrer tous les services
docker-compose up

# Démarrer en background
docker-compose up -d

# Démarrer des services spécifiques
docker-compose up app mysql

# Forcer la reconstruction
docker-compose up -d --build

# Recréer les conteneurs
docker-compose up -d --force-recreate
```

### Arrêt

```bash
# Arrêter les services
docker-compose stop

# Arrêter et supprimer les conteneurs
docker-compose down

# Arrêter et supprimer conteneurs + volumes
docker-compose down -v

# Arrêter un service spécifique
docker-compose stop app
```

### Logs

```bash
# Voir tous les logs
docker-compose logs

# Suivre les logs
docker-compose logs -f

# Logs d'un service
docker-compose logs -f app

# Dernières lignes
docker-compose logs --tail=100 app
```

### Exécution

```bash
# Exécuter une commande
docker-compose exec app php artisan migrate

# Exécuter en mode interactif
docker-compose exec app bash

# Exécuter dans un nouveau conteneur
docker-compose run --rm composer install

# Exécuter en mode detached
docker-compose exec -d app php artisan queue:work
```

## Profils

```yaml
services:
  # Services de développement uniquement
  mailhog:
    image: mailhog/mailhog
    profiles:
      - dev

  # Services de test uniquement
  selenium:
    image: selenium/standalone-chrome
    profiles:
      - test

# Utilisation
docker-compose --profile dev up
docker-compose --profile test up
```

## Variables d'Environnement

### .env File

```bash
# .env
APP_ENV=local
NGINX_PORT=80
MYSQL_PORT=3306
REDIS_PORT=6379

DB_ROOT_PASSWORD=secret
DB_DATABASE=app
DB_USERNAME=app
DB_PASSWORD=secret
```

### Utilisation dans Compose

```yaml
services:
  app:
    environment:
      - APP_ENV=${APP_ENV:-local}
      - DB_HOST=mysql
    env_file:
      - .env
```

## Réseaux

```yaml
services:
  app:
    networks:
      - frontend
      - backend

networks:
  frontend:
    driver: bridge
  backend:
    driver: bridge
    internal: true  # Pas d'accès internet
```

## Health Checks

```yaml
services:
  mysql:
    image: mysql:8.0
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 30s

  app:
    depends_on:
      mysql:
        condition: service_healthy
```

## Volumes

```yaml
services:
  app:
    volumes:
      # Named volume
      - app-storage:/var/www/html/storage/app

      # Bind mount
      - ./backend:/var/www/html

      # Anonymous volume
      - /var/www/html/vendor

      # Read-only
      - ./config:/etc/app:ro

volumes:
  app-storage:
    driver: local
```

## Overrides

### docker-compose.override.yml

```yaml
# docker-compose.override.yml (développement uniquement)
version: '3.8'

services:
  app:
    volumes:
      - ./docker/php/xdebug.ini:/usr/local/etc/php/conf.d/xdebug.ini:ro
    environment:
      - XDEBUG_MODE=develop,debug
      - XDEBUG_CONFIG=client_host=host.docker.internal

  mailhog:
    image: mailhog/mailhog
    ports:
      - "1025:1025"
      - "8025:8025"

  adminer:
    image: adminer
    ports:
      - "8080:8080"
```

### Utilisation

```bash
# Développement (avec override)
docker-compose up

# Production (sans override)
docker-compose -f docker-compose.yml up
```

## Production

### docker-compose.prod.yml

```yaml
version: '3.8'

services:
  app:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
      target: production
    restart: always
    environment:
      - APP_ENV=production
      - APP_DEBUG=false
    # Pas de volumes bind mount en production!

  nginx:
    image: nginx:alpine
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/ssl:/etc/nginx/ssl:ro
```

### Utilisation

```bash
# Production
docker-compose -f docker-compose.prod.yml up -d

# Avec override pour le build local
docker-compose -f docker-compose.yml -f docker-compose.override.yml up
```

## Debug

### Xdebug

```yaml
services:
  app:
    environment:
      - XDEBUG_MODE=develop,debug
      - XDEBUG_CONFIG=client_host=host.docker.internal
    volumes:
      - ./docker/php/xdebug.ini:/usr/local/etc/php/conf.d/xdebug.ini:ro
```

### Voir les logs

```bash
# Tous les logs
docker-compose logs

# Logs en temps réel
docker-compose logs -f app

# Dernières lignes
docker-compose logs --tail=50 app
```

### Entrer dans un conteneur

```bash
# Bash
docker-compose exec app bash

# Sh (Alpine)
docker-compose exec nginx sh

# Commande unique
docker-compose exec app php artisan tinker
```

## Patterns Courants

### Laravel + Nuxt

```yaml
services:
  backend:
    build: ./docker/php
    volumes:
      - ./backend:/var/www/html
    networks:
      - app-network

  frontend:
    build: ./docker/node
    volumes:
      - ./frontend:/app
    ports:
      - "3000:3000"
    networks:
      - app-network

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
    volumes:
      - ./docker/nginx/conf.d:/etc/nginx/conf.d
    depends_on:
      - backend
      - frontend
    networks:
      - app-network
```

### Multi-Environment

```bash
# Développement
docker-compose up

# Tests
docker-compose -f docker-compose.yml -f docker-compose.test.yml up

# Production
docker-compose -f docker-compose.prod.yml up
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les fondamentaux Docker
- Voir [multi-stage.md](multi-stage.md) pour les builds multi-stage
