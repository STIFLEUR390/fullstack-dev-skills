# Docker - Vue d'Ensemble

Guide des conteneurs Docker pour le développement et la production.

## Concepts de Base

### Qu'est-ce qu'un Conteneur ?

Un conteneur est une unité légère de logiciel qui empaquette :
- Le code
- Les dépendances
- La configuration
- Les commandes système

```
┌─────────────────────────────────────┐
│          Conteneur Docker            │
│  ┌───────────────────────────────┐  │
│  │    Application (Laravel/Nuxt)  │  │
│  ├───────────────────────────────┤  │
│  │    Runtime (PHP/Node.js)      │  │
│  ├───────────────────────────────┤  │
│  │    System Libraries (OS)      │  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
          ↑                ↑
    Docker Engine    Host OS (Linux/Windows/macOS)
```

### Image vs Conteneur

```bash
# Image = Template (read-only)
# Conteneur = Instance d'une image (running)

# Image
docker pull php:8.3-fpm          # Télécharger une image
docker build -t myapp:latest .    # Construire une image

# Conteneur
docker run php:8.3-fpm php -v    # Créer et exécuter
docker ps                        # Lister les conteneurs actifs
docker stop <container-id>       # Arrêter un conteneur
```

## Dockerfile

### Structure de Base

```dockerfile
# Image de base
FROM php:8.3-fpm-alpine AS base

# Métadonnées
LABEL maintainer="your-email@example.com"
LABEL version="1.0.0"

# Répertoire de travail
WORKDIR /var/www/html

# Variables d'environnement
ENV APP_ENV=production
ENV PHP_OPCACHE_VALIDATE_TIMESTAMPS=0

# Installer les dépendances système
RUN apk add --no-cache \
    git \
    curl \
    libpng-dev \
    libzip-dev \
    zip

# Copier et installer les dépendances PHP
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --prefer-dist

# Copier le code de l'application
COPY . .

# Permissions
RUN chown -R www-data:www-data /var/www/html

# Utilisateur
USER www-data

# Ports exposés
EXPOSE 9000

# Commande par défaut
CMD ["php-fpm"]
```

### Instructions Principales

| Instruction | Description | Exemple |
|-------------|-------------|---------|
| `FROM` | Image de base | `FROM php:8.3-fpm` |
| `WORKDIR` | Répertoire de travail | `WORKDIR /app` |
| `COPY` | Copier des fichiers | `COPY . .` |
| `ADD` | Ajouter (avec URLs/tar) | `ADD file.tar.gz /app` |
| `RUN` | Exécuter des commandes | `RUN apk add git` |
| `CMD` | Commande par défaut | `CMD ["nginx"]` |
| `ENTRYPOINT` | Point d'entrée | `ENTRYPOINT ["nginx"]` |
| `ENV` | Variables d'environnement | `ENV NODE_ENV=production` |
| `EXPOSE` | Ports à exposer | `EXPOSE 80` |
| `VOLUME` | Volumes à monter | `VOLUME /app/data` |
| `USER` | Utilisateur pour exécution | `USER www-data` |

## Multi-Stage Builds

Séparer les dépendances de build et de runtime.

```dockerfile
# Stage 1: Build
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
ENV NODE_ENV=production
RUN addgroup -g 1001 -S nodejs && adduser -S nextjs -u 1001
COPY --from=builder /app/.output ./.output
USER nextjs
EXPOSE 3000
CMD ["node", ".output/server/index.mjs"]
```

### Avantages des Multi-Stage

- **Images plus petites** - Seul le nécessaire est inclus
- **Sécurité** - Pas d'outils de build en production
- **Caching** - Les dépendances sont en cache séparément

## Docker Compose

### Configuration de Base

```yaml
version: '3.8'

services:
  # Service PHP
  app:
    build:
      context: ./backend
      dockerfile: Dockerfile
    container_name: laravel-app
    restart: unless-stopped
    working_dir: /var/www/html
    volumes:
      - ./backend:/var/www/html
    networks:
      - app-network

  # Service Nginx
  nginx:
    image: nginx:alpine
    container_name: nginx-server
    restart: unless-stopped
    ports:
      - "80:80"
    volumes:
      - ./backend:/var/www/html
      - ./docker/nginx/conf.d:/etc/nginx/conf.d
    depends_on:
      - app
    networks:
      - app-network

  # Service MySQL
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
    networks:
      - app-network

  # Service Redis
  redis:
    image: redis:alpine
    container_name: redis-cache
    restart: unless-stopped
    networks:
      - app-network

networks:
  app-network:
    driver: bridge

volumes:
  mysql-data:
    driver: local
```

### Commandes Compose

```bash
# Démarrer les services
docker-compose up              # Foreground
docker-compose up -d           # Background

# Arrêter les services
docker-compose down            # Arrêter et supprimer conteneurs
docker-compose stop            # Arrêter seulement

# Voir les logs
docker-compose logs            # Tous les logs
docker-compose logs -f app     # Follow logs pour un service

# Exécuter des commandes
docker-compose exec app bash
docker-compose exec app php artisan migrate
docker-compose exec mysql mysql -u root -p

# Reconstruire
docker-compose build           # Reconstruire tous
docker-compose build app       # Reconstruire un service
docker-compose up -d --build   # Reconstruire et démarrer
```

## Volumes

### Types de Volumes

```bash
# Named volume (persistant)
docker volume create my-volume
docker run -v my-volume:/data app

# Bind mount (local → conteneur)
docker run -v /local/path:/container/path app

# Anonymous volume (temporaire)
docker run -v /data app

# Read-only
docker run -v /local:/container:ro app
```

### Dans Docker Compose

```yaml
services:
  app:
    volumes:
      # Named volume
      - app-data:/var/www/html/storage

      # Bind mount
      - ./backend:/var/www/html

      # Anonymous volume
      - /var/www/html/vendor

      # Read-only
      - ./config:/etc/app:ro

volumes:
  app-data:
    driver: local
```

## Réseaux

### Types de Réseaux

```bash
# Bridge (par défaut)
docker network create my-network
docker run --network my-network app

# Host (pas d'isolation)
docker run --network host app

# None (pas de réseau)
docker run --network none app

# Container (réseau d'un autre conteneur)
docker run --network container:other-container app
```

### Configuration Compose

```yaml
services:
  app:
    networks:
      - frontend
      - backend

  db:
    networks:
      - backend

networks:
  frontend:
    driver: bridge
  backend:
    driver: bridge
    internal: true  # Pas d'accès internet
```

## Variables d'Environnement

### Dans Dockerfile

```dockerfile
# Variables statiques
ENV NODE_ENV=production
ENV APP_PORT=3000

# Variables depuis args
ARG BUILD_TIME
ENV BUILD_TIME=$BUILD_TIME
```

### Dans Compose

```yaml
services:
  app:
    build:
      args:
        - NODE_ENV=production
    environment:
      - APP_ENV=${APP_ENV:-production}
      - DB_HOST=mysql
    env_file:
      - .env
```

### .env File

```bash
# .env
APP_NAME=MyApp
APP_ENV=development
DB_HOST=mysql
DB_PORT=3306
```

## Optimisations

### Layer Caching

```dockerfile
# ❌ Mauvais - Copie tout, cache invalide souvent
COPY . .
RUN composer install

# ✅ Bon - Copie d'abord les dépendances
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
npm-debug.log
vendor
*.log
```

### Alpine vs Slim vs Full

| Type | Taille | Usage |
|------|--------|------|
| Alpine | ~5MB (PHP) | Production, minimaliste |
| Slim | ~50MB (PHP) | Balance taille/fonctionnalités |
| Full | ~400MB (PHP) | Développement, débogage |

## Commandes Utiles

```bash
# Images
docker images                    # Lister les images
docker rmi <image-id>           # Supprimer une image
docker system prune -a          # Supprimer tout (unused)

# Conteneurs
docker ps                       # Conteneurs actifs
docker ps -a                    # Tous les conteneurs
docker logs <container-id>      # Logs d'un conteneur
docker exec -it <container-id> sh  # Shell dans conteneur
docker stop <container-id>      # Arrêter
docker rm <container-id>        # Supprimer

# Système
docker system df                # Espace disque utilisé
docker system prune             # Nettoyer
docker stats                    # Statistiques en temps réel

# Debug
docker run -it --rm php:8.3-fpm sh  # Shell temporaire
docker logs --tail 100 -f <container-id>  # Dernières lignes
```

## Bonnes Pratiques

1. **Utiliser Alpine** pour les images de production
2. **Multi-stage builds** pour réduire la taille
3. **Ne pas exécuter en root** - Créer un utilisateur
4. **.dockerignore** pour exclure les fichiers inutiles
5. **Layer caching** en ordonnant les instructions
6. **Variables d'environnement** pour la configuration
7. **Health checks** pour les conteneurs

```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD php-fpm-healthcheck || exit 1
```

## Prochaines Étapes

- Voir [compose.md](compose.md) pour Docker Compose avancé
- Voir [multi-stage.md](multi-stage.md) pour les builds multi-stage
