# Docker Compose Generator

Générateur de fichiers Docker Compose pour vos projets.

## Templates Disponibles

| Template | Services | Technologies |
|----------|----------|---------------|
| `laravel` | PHP-FPM, Nginx, PostgreSQL/MySQL | Laravel 12 |
| `nuxt` | Node.js, Nuxt 4 | Nuxt/Vue |
| `fullstack` | Laravel, Nuxt, DB, Redis | Applications complètes |
| `microservices` | Services multiples | Architecture distribuée |

## Utilisation

```bash
# Générer un docker-compose
/docker-compose:laravel

# Avec options spécifiques
/docker-compose:fullstack --db=postgresql --cache=redis
```

## Structure Générée

```
project/
├── docker-compose.yml           # Configuration principale
├── docker-compose.dev.yml       # Override développement
├── docker-compose.prod.yml      # Override production
├── .env.example                 # Variables d'environnement
├── docker/
│   ├── php/
│   │   ├── Dockerfile           # PHP-FPM
│   │   └── php.ini              # Configuration PHP
│   ├── nginx/
│   │   ├── Dockerfile           # Nginx
│   │   └── default.conf         # Configuration vhost
│   └── nuxt/
│       └── Dockerfile           # Nuxt
```

## Services Inclus

### Backend (Laravel)

- **app** : Conteneur PHP-FPM
- **nginx** : Serveur web
- **queue** : Worker Laravel
- **scheduler** : Planificateur de tâches

### Frontend (Nuxt)

- **frontend** : Application Nuxt avec hot reload

### Infrastructure

- **db** : PostgreSQL ou MySQL
- **redis** : Cache et queue broker
- **mailhog** : Email testing (dev)
- **adminer** : Admin DB (dev)

## Configuration

### Variables d'Environnement

```bash
# Application
APP_NAME=MyApp
APP_ENV=local
APP_DEBUG=true

# Ports
API_PORT=8000
FRONTEND_PORT=3000
DB_PORT=5432

# Database
DB_CONNECTION=pgsql
DB_DATABASE=myapp
DB_USERNAME=myapp
DB_PASSWORD=secret

# Redis
REDIS_HOST=redis
REDIS_PORT=6379
```

### Networks

Tous les services sont connectés via un bridge network :

```yaml
networks:
  fullstack:
    driver: bridge
    ipam:
      config:
        - subnet: 172.20.0.0/16
```

### Volumes

Volumes nommés pour la persistance :

```yaml
volumes:
  php_vendor:     # Vendor PHP
  nuxt_node_modules:  # node_modules Nuxt
  db_data:        # Données DB
  redis_data:     # Données Redis
```

## Commandes

```bash
# Démarrer tous les services
docker-compose up -d

# Voir les logs
docker-compose logs -f app

# Exécuter une commande
docker-compose exec app php artisan migrate

# Reconstruire
docker-compose build --no-cache

# Arrêter
docker-compose down

# Arrêter + supprimer volumes
docker-compose down -v
```

## Production

Pour la production, utiliser `docker-compose.prod.yml` :

```bash
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
```

Différences production :
- Pas de volumes de source (code copié)
- Variables APP_ENV=production
- Pas de mailhog/adminer
- Health checks activés
