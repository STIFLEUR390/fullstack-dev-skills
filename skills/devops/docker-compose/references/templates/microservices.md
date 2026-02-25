# Template Docker Compose: Microservices

Template pour une architecture microservices avec Docker Compose.

## Architecture

```
                    ┌─────────────────┐
                    │   API Gateway   │
                    │   (Nginx/Kong)   │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
┌───────▼────────┐  ┌───────▼────────┐  ┌───────▼────────┐
│   Auth Service │  │  User Service  │  │  Order Service │
│   (Laravel)    │  │   (Laravel)    │  │   (Laravel)    │
└───────┬────────┘  └───────┬────────┘  └───────┬────────┘
        │                    │                    │
┌───────▼────────────────────────▼────────────────▼────────┐
│              Shared Services Layer                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐             │
│  │  Postgres │  │  Redis   │  │ RabbitMQ │             │
│  └──────────┘  └──────────┘  └──────────┘             │
└───────────────────────────────────────────────────────────┘
```

## docker-compose.yml

```yaml
version: '3.9'

services:
  # ============================================
  # API Gateway
  # ============================================
  gateway:
    image: nginx:alpine
    container_name: microservices_gateway
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./docker/nginx/gateway.conf:/etc/nginx/conf.d/default.conf:ro
      - ./docker/nginx/ssl:/etc/nginx/ssl:ro
    networks:
      - gateway
      - services
    depends_on:
      - auth-api
      - users-api
      - orders-api

  # ============================================
  # Auth Service
  # ============================================
  auth-api:
    build:
      context: ./services/auth
      dockerfile: Dockerfile
    container_name: auth_service
    restart: unless-stopped
    environment:
      - SERVICE_NAME=auth
      - DB_HOST=auth-db
      - DB_PORT=5432
      - DB_DATABASE=${AUTH_DB}
      - DB_USERNAME=${AUTH_DB_USER}
      - DB_PASSWORD=${AUTH_DB_PASS}
      - REDIS_HOST=redis
      - JWT_SECRET=${JWT_SECRET}
    networks:
      - services
    depends_on:
      - auth-db
      - redis

  auth-db:
    image: postgres:16-alpine
    container_name: auth_db
    restart: unless-stopped
    environment:
      - POSTGRES_DB=${AUTH_DB}
      - POSTGRES_USER=${AUTH_DB_USER}
      - POSTGRES_PASSWORD=${AUTH_DB_PASS}
    volumes:
      - auth_db_data:/var/lib/postgresql/data
    networks:
      - services

  auth-queue:
    build:
      context: ./services/auth
      dockerfile: Dockerfile
    container_name: auth_queue_worker
    restart: unless-stopped
    command: php artisan queue:work --sleep=3 --tries=3
    environment:
      - SERVICE_NAME=auth
      - DB_HOST=auth-db
      - REDIS_HOST=redis
    networks:
      - services
    depends_on:
      - auth-db
      - redis

  # ============================================
  # Users Service
  # ============================================
  users-api:
    build:
      context: ./services/users
      dockerfile: Dockerfile
    container_name: users_service
    restart: unless-stopped
    environment:
      - SERVICE_NAME=users
      - DB_HOST=users-db
      - DB_PORT=5432
      - DB_DATABASE=${USERS_DB}
      - DB_USERNAME=${USERS_DB_USER}
      - DB_PASSWORD=${USERS_DB_PASS}
      - REDIS_HOST=redis
      - AUTH_API_URL=http://auth-api:80
    networks:
      - services
    depends_on:
      - users-db
      - redis
      - auth-api

  users-db:
    image: postgres:16-alpine
    container_name: users_db
    restart: unless-stopped
    environment:
      - POSTGRES_DB=${USERS_DB}
      - POSTGRES_USER=${USERS_DB_USER}
      - POSTGRES_PASSWORD=${USERS_DB_PASS}
    volumes:
      - users_db_data:/var/lib/postgresql/data
    networks:
      - services

  users-queue:
    build:
      context: ./services/users
      dockerfile: Dockerfile
    container_name: users_queue_worker
    restart: unless-stopped
    command: php artisan queue:work
    environment:
      - SERVICE_NAME=users
      - DB_HOST=users-db
      - REDIS_HOST=redis
    networks:
      - services
    depends_on:
      - users-db
      - redis

  # ============================================
  # Orders Service
  # ============================================
  orders-api:
    build:
      context: ./services/orders
      dockerfile: Dockerfile
    container_name: orders_service
    restart: unless-stopped
    environment:
      - SERVICE_NAME=orders
      - DB_HOST=orders-db
      - DB_PORT=5432
      - DB_DATABASE=${ORDERS_DB}
      - DB_USERNAME=${ORDERS_DB_USER}
      - DB_PASSWORD=${ORDERS_DB_PASS}
      - REDIS_HOST=redis
      - RABBITMQ_HOST=rabbitmq
      - USERS_API_URL=http://users-api:80
      - AUTH_API_URL=http://auth-api:80
    networks:
      - services
    depends_on:
      - orders-db
      - redis
      - rabbitmq
      - users-api
      - auth-api

  orders-db:
    image: postgres:16-alpine
    container_name: orders_db
    restart: unless-stopped
    environment:
      - POSTGRES_DB=${ORDERS_DB}
      - POSTGRES_USER=${ORDERS_DB_USER}
      - POSTGRES_PASSWORD=${ORDERS_DB_PASS}
    volumes:
      - orders_db_data:/var/lib/postgresql/data
    networks:
      - services

  orders-queue:
    build:
      context: ./services/orders
      dockerfile: Dockerfile
    container_name: orders_queue_worker
    restart: unless-stopped
    command: php artisan queue:work
    environment:
      - SERVICE_NAME=orders
      - DB_HOST=orders-db
      - RABBITMQ_HOST=rabbitmq
    networks:
      - services
    depends_on:
      - orders-db
      - rabbitmq

  # ============================================
  # Frontend (Nuxt)
  # ============================================
  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
    container_name: microservices_frontend
    restart: unless-stopped
    ports:
      - "3000:3000"
    environment:
      - NUXT_HOST=0.0.0.0
      - NUXT_PORT=3000
      - NUXT_PUBLIC_API_URL=http://gateway
    networks:
      - gateway
    depends_on:
      - gateway

  # ============================================
  # Shared Infrastructure
  # ============================================
  redis:
    image: redis:7-alpine
    container_name: microservices_redis
    restart: unless-stopped
    command: redis-server --appendonly yes
    volumes:
      - redis_data:/data
    networks:
      - services

  rabbitmq:
    image: rabbitmq:3-management-alpine
    container_name: microservices_rabbitmq
    restart: unless-stopped
    environment:
      - RABBITMQ_DEFAULT_USER=${RABBITMQ_USER}
      - RABBITMQ_DEFAULT_PASS=${RABBITMQ_PASS}
    ports:
      - "5672:5672"
      - "15672:15672"
    volumes:
      - rabbitmq_data:/var/lib/rabbitmq
    networks:
      - services

  # ============================================
  # Monitoring
  # ============================================
  prometheus:
    image: prom/prometheus:latest
    container_name: prometheus
    restart: unless-stopped
    ports:
      - "9090:9090"
    volumes:
      - ./docker/prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - prometheus_data:/prometheus
    networks:
      - monitoring

  grafana:
    image: grafana/grafana:latest
    container_name: grafana
    restart: unless-stopped
    ports:
      - "3001:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=${GRAFANA_PASSWORD}
    volumes:
      - grafana_data:/var/lib/grafana
    networks:
      - monitoring

networks:
  gateway:
    driver: bridge
  services:
    driver: bridge
    internal: true
  monitoring:
    driver: bridge

volumes:
  auth_db_data:
  users_db_data:
  orders_db_data:
  redis_data:
  rabbitmq_data:
  prometheus_data:
  grafana_data:
```

## Configuration Nginx Gateway

```nginx
# docker/nginx/gateway.conf
upstream auth_service {
    server auth-api:80;
}

upstream users_service {
    server users-api:80;
}

upstream orders_service {
    server orders-api:80;
}

server {
    listen 80;
    server_name _;

    # Auth service
    location /api/auth/ {
        rewrite ^/api/auth/(.*) /$1 break;
        proxy_pass http://auth_service;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Users service
    location /api/users/ {
        rewrite ^/api/users/(.*) /$1 break;
        proxy_pass http://users_service;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Orders service
    location /api/orders/ {
        rewrite ^/api/orders/(.*) /$1 break;
        proxy_pass http://orders_service;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Frontend
    location / {
        proxy_pass http://frontend:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

## .env.example

```bash
# Gateway
GATEWAY_PORT=80
FRONTEND_PORT=3000

# Auth Service
AUTH_DB=auth_db
AUTH_DB_USER=auth_user
AUTH_DB_PASS=secret_auth
JWT_SECRET=your-jwt-secret-key-here

# Users Service
USERS_DB=users_db
USERS_DB_USER=users_user
USERS_DB_PASS=secret_users

# Orders Service
ORDERS_DB=orders_db
ORDERS_DB_USER=orders_user
ORDERS_DB_PASS=secret_orders

# Infrastructure
RABBITMQ_USER=admin
RABBITMQ_PASS=secret_rabbitmq

# Monitoring
GRAFANA_PASSWORD=admin
```

## Communication entre Services

### HTTP REST

```php
// Service A → Service B
use Illuminate\Support\Facades\Http;

$response = Http::withToken($token)
    ->get('http://users-api:80/users/' . $userId);
```

### Message Queue (RabbitMQ)

```php
// Publishing
use PhpAmqpLib\Connection;
use PhpAmqpLib\Message;

$connection = new Connection('rabbitmq', 5672, 'user', 'pass');
$channel = $connection->channel();

$channel->basic_publish(
    new AMQPMessage(json_encode(['event' => 'order_created', 'data' => $order])),
    '',
    'orders_events'
);
```

### Redis Pub/Sub

```php
// Publishing
Redis::publish('users_updated', json_encode($user));

// Subscribing (queue worker)
Redis::subscribe('users_updated', function ($message) {
    $data = json_decode($message, true);
    // Handle event
});
```

## Health Checks

```php
// routes/api.php dans chaque service
Route::get('/health', function () {
    return response()->json([
        'service' => config('app.name'),
        'status' => 'healthy',
        'timestamp' => now()->toIso8601String(),
    ]);
});
```

## Deployment

```bash
# Deploy all services
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Scale services
docker-compose up -d --scale orders-api=3 --orders-queue=3

# Update specific service
docker-compose up -d --build orders-api

# View logs
docker-compose logs -f orders-api

# Monitor
docker-compose exec auth-api php artisan queue:monitor
```

## Patterns

### Service Discovery

Utiliser des noms de service Docker comme DNS :
- `auth-api` résout vers le conteneur auth
- Pas besoin de configuration IP

### Configuration Per Service

Chaque service a sa propre base de données :
- Isolation des données
- Scalabilité indépendante
- Déploiements indépendants

### Shared Infrastructure

Redis et RabbitMQ partagés :
- Communication inter-services
- Queue distribuée
- Cache partagé
