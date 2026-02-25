---
name: redis
description: This skill should be used when the user asks to "use Redis", "configure Redis", "setup Redis cache", "Laravel Redis", "Redis queues", "Redis pub/sub", "Redis sessions", "Redis with Laravel", "Redis with Nuxt", or needs to implement caching, queues, or pub/sub messaging with Redis. Covers Redis data types, Laravel Redis integration, queue workers, pub/sub, caching strategies, and Docker Redis setup.
version: 1.0.0
user-invocable: true
category: backend
tags: [redis, cache, queue, pub-sub, sessions, laravel, php, caching]
related-skills: laravel, docker, docker-compose, php
references: references/overview.md, references/laravel-redis.md, references/queue.md, references/cache.md, references/pubsub.md
---

# Redis - Fast Data Store

Cache, queues et pub/sub avec Redis pour Laravel et PHP.

## Quick Start

Active ce skill pour :
- Configurer Redis comme cache Laravel
- Utiliser Redis pour les queues Laravel
- Implémenter du pub/sub pour le real-time
- Stocker des sessions Redis

## When to Use

- Configuration de `config/cache.php`, `config/queue.php`, `config/database.php`
- Utilisation de `Cache::`, `Redis::`, `Queue::` facades
- Mise en place de queue workers
- Implémentation de notifications real-time
- Docker Compose avec Redis

## Critical Rules

1. **Ne jamais stocker** de données sensibles en clair dans Redis
2. **Utiliser des préfixes** pour éviter les collisions de clés
3. **Serializer les données** complexes (objets, tableaux)
4. **Gérer les expirations** (TTL) pour éviter la mémoire pleine
5. **Redis est in-memory** : données perdues au redémarrage sans persistance

## Redis Data Types

### String

```php
use Illuminate\Support\Facades\Redis;

// Set
Redis::set('key', 'value');
Redis::setex('key', 3600, 'value');  // avec TTL en secondes

// Get
$value = Redis::get('key');

// Incrément
Redis::incr('counter');
Redis::incrby('counter', 10);
Redis::decr('counter');
```

### Hash

```php
// HSET
Redis::hset('user:1', 'name', 'John');
Redis::hset('user:1', 'email', 'john@example.com');

// HGET
$name = Redis::hget('user:1', 'name');

// HGETALL
$user = Redis::hgetall('user:1');
// ['name' => 'John', 'email' => 'john@example.com']

// HEXISTS
if (Redis::hexists('user:1', 'email')) {
    // ...
}

// HDEL
Redis::hdel('user:1', 'email');
```

### List

```php
// LPUSH (à gauche)
Redis::lpush('tasks', 'task1');
Redis::lpush('tasks', 'task2');

// RPUSH (à droite)
Redis::rpush('tasks', 'task3');

// LPOP (à gauche)
$task = Redis::lpop('tasks');

// LRANGE
$tasks = Redis::lrange('tasks', 0, -1);  // tous

// LLEN
$count = Redis::llen('tasks');
```

### Set

```php
// SADD
Redis::sadd('tags', 'php', 'laravel', 'redis');

// SMEMBERS
$tags = Redis::smembers('tags');

// SISMEMBER
if (Redis::sismember('tags', 'php')) {
    // ...
}

// SREM
Redis::srem('tags', 'php');
```

### Sorted Set

```php
// ZADD
Redis::zadd('leaderboard', 100, 'player1');
Redis::zadd('leaderboard', 150, 'player2');

// ZRANGE (asc)
$leaders = Redis::zrange('leaderboard', 0, -1);

// ZREVRANGE (desc)
$top = Redis::zrevrange('leaderboard', 0, 9);  // top 10

// ZSCORE
$score = Redis::zscore('leaderboard', 'player1');
```

## Laravel Redis Configuration

### config/database.php

```php
return [
    'redis' => [
        'client' => env('REDIS_CLIENT', 'phpredis'),

        'options' => [
            'prefix' => env('REDIS_PREFIX', 'laravel_'),
        ],

        'default' => [
            'url' => env('REDIS_URL'),
            'host' => env('REDIS_HOST', '127.0.0.1'),
            'password' => env('REDIS_PASSWORD'),
            'port' => env('REDIS_PORT', '6379'),
            'database' => env('REDIS_DB', '0'),
        ],

        'cache' => [
            'url' => env('REDIS_URL'),
            'host' => env('REDIS_HOST', '127.0.0.1'),
            'password' => env('REDIS_PASSWORD'),
            'port' => env('REDIS_PORT', '6379'),
            'database' => env('REDIS_CACHE_DB', '1'),
        ],

        'sessions' => [
            'url' => env('REDIS_URL'),
            'host' => env('REDIS_HOST', '127.0.0.1'),
            'password' => env('REDIS_PASSWORD'),
            'port' => env('REDIS_PORT', '6379'),
            'database' => env('REDIS_SESSION_DB', '2'),
        ],
    ],
];
```

### .env

```env
REDIS_CLIENT=phpredis
REDIS_HOST=127.0.0.1
REDIS_PASSWORD=null
REDIS_PORT=6379

REDIS_DB=0
REDIS_CACHE_DB=1
REDIS_SESSION_DB=2
```

## Cache avec Redis

### Configuration

```php
// config/cache.php
return [
    'default' => env('CACHE_DRIVER', 'redis'),

    'stores' => [
        'redis' => [
            'driver' => 'redis',
            'connection' => 'cache',
            'lock_connection' => 'default',
        ],
    ],
];
```

### Utilisation

```php
use Illuminate\Support\Facades\Cache;

// Remember (avec callback)
$users = Cache::remember('users', 3600, function () {
    return User::all();
});

// Remember forever
$settings = Cache::rememberForever('settings', function () {
    return Setting::all();
});

// Put
Cache::put('key', 'value', 3600);

// Get
$value = Cache::get('key', 'default');

// Has
if (Cache::has('key')) {
    // ...
}

// Forget
Cache::forget('key');

// Flush
Cache::flush();

// Tags (pour invalidation groupée)
Cache::tags(['users', $user->id])->put('user.' . $user->id, $user, 3600);
Cache::tags(['users'])->flush();
```

## Model Caching

```php
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Cache;

class User extends Model
{
    protected static function boot()
    {
        parent::boot();

        // Clear cache on update/delete
        static::saved(function () {
            Cache::tags(['users'])->flush();
        });

        static::deleted(function () {
            Cache::tags(['users'])->flush();
        });
    }
}

// Repository pattern avec cache
class UserRepository
{
    public function find(int $id): ?User
    {
        return Cache::remember("user.{$id}", 3600, function () use ($id) {
            return User::find($id);
        });
    }

    public function findByEmail(string $email): ?User
    {
        return Cache::remember("user.email.{$email}", 3600, function () use ($email) {
            return User::where('email', $email)->first();
        });
    }
}
```

## Queues avec Redis

### Configuration

```php
// config/queue.php
return [
    'default' => env('QUEUE_CONNECTION', 'redis'),

    'connections' => [
        'redis' => [
            'driver' => 'redis',
            'connection' => 'default',
            'queue' => env('REDIS_QUEUE', 'default'),
            'retry_after' => 90,
            'block_for' => null,
        ],
    ],
];
```

### Job

```php
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Queue\InteractsWithQueue;

class SendEmailJob implements ShouldQueue
{
    use Queueable, InteractsWithQueue;

    public function __construct(
        public User $user
    ) {}

    public function handle(): void
    {
        Mail::to($this->user)->send(new WelcomeEmail());
    }

    public function failed(Throwable $exception): void
    {
        Log::error('Failed to send email', [
            'user_id' => $this->user->id,
            'error' => $exception->getMessage(),
        ]);
    }
}

// Dispatch
SendEmailJob::dispatch($user);
```

### Queue Workers

```bash
# Local
php artisan queue:work --tries=3 --timeout=90

# Production (supervisord)
[program:laravel-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /var/www/app/artisan queue:work --sleep=3 --tries=3 --max-time=3600
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=www-data
numprocs=4
redirect_stderr=true
stdout_logfile=/var/www/app/storage/logs/worker.log
stopwaitsecs=3600
```

### Queues avec Priorité

```php
// Dispatch sur une queue spécifique
SendEmailJob::dispatch($user)->onQueue('emails');

// High priority
ImportUsersJob::dispatch($data)->onQueue('high');

// Worker avec priorité
php artisan queue:work --queue=high,default,low
```

## Sessions avec Redis

### Configuration

```php
// config/session.php
return [
    'driver' => env('SESSION_DRIVER', 'redis'),

    'connection' => 'sessions',
];
```

### Utilisation

```php
// Standard session usage
session(['key' => 'value']);
$value = session('key');
```

## Pub/Sub

### Laravel Event Broadcasting

```php
// config/broadcasting.php
return [
    'connections' => [
        'redis' => [
            'driver' => 'redis',
            'connection' => 'default',
        ],
    ],
];
```

### Event

```php
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithBroadcasting;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;

class UserUpdated implements ShouldBroadcast
{
    use InteractsWithBroadcasting;

    public function __construct(
        public User $user
    ) {}

    public function broadcastOn(): Channel
    {
        return new Channel('users');
    }

    public function broadcastWith(): array
    {
        return ['user' => $this->user->toArray()];
    }
}

// Broadcast
UserUpdated::dispatch($user);
```

### Direct Redis Pub/Sub

```php
use Illuminate\Support\Facades\Redis;

// Publisher
Redis::publish('channel', json_encode([
    'event' => 'user.created',
    'data' => ['id' => 1, 'name' => 'John'],
]));

// Subscriber (via artisan command ou worker)
Redis::subscribe(['channel'], function ($message) {
    $data = json_decode($message, true);
    // Handle message
});
```

## Docker Redis

### docker-compose.yml

```yaml
services:
  redis:
    image: redis:7-alpine
    command: redis-server --appendonly yes
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    restart: unless-stopped

volumes:
  redis_data:
```

### Avec Persistance

```yaml
services:
  redis:
    image: redis:7-alpine
    command: >
      redis-server
      --appendonly yes
      --appendfsync everysec
      --maxmemory 256mb
      --maxmemory-policy allkeys-lru
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    restart: unless-stopped
```

### Redis Insight (GUI)

```yaml
services:
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

  redis-insight:
    image: redislabs/redisinsight:latest
    ports:
      - "8001:8001"
    volumes:
      - redis_insight:/db
```

## Patterns Avancés

### Cache-Aside

```php
function getUser(int $id): ?User
{
    $cacheKey = "user:{$id}";

    // 1. Essayer le cache
    $user = Cache::get($cacheKey);
    if ($user !== null) {
        return $user;
    }

    // 2. Charger depuis DB
    $user = User::find($id);
    if ($user === null) {
        return null;
    }

    // 3. Mettre en cache
    Cache::put($cacheKey, $user, 3600);

    return $user;
}
```

### Write-Through

```php
function updateUser(int $id, array $data): User
{
    $user = User::findOrFail($id);
    $user->update($data);

    // Mettre à jour le cache immédiatement
    Cache::put("user:{$id}", $user, 3600);

    return $user;
}
```

### Rate Limiting

```php
use Illuminate\Support\Facades\RateLimiter;

// Tentatives de login
$executed = RateLimiter::attempt(
    'login:'.$request->ip(),
    5,  // max 5 tentatives
    function () {
        // Authentification...
    },
    60  // par minute
);

if (!$executed) {
    return response()->json(['error' => 'Too many attempts'], 429);
}
```

### Lock

```php
use Illuminate\Support\Facades\Lock;

// Lock simple
$lock = Lock::get('process.payment');

if ($lock->get()) {
    // Processus critique
    PaymentProcessor::process($order);
    $lock->release();
}

// Lock avec expiration
$lock = Lock::block('process.payment', 10);

try {
    PaymentProcessor::process($order);
} finally {
    $lock->release();
}
```

## Monitoring

```bash
# CLI
redis-cli INFO
redis-cli INFO stats
redis-cli INFO keyspace

# Laravel
php artisan redis:info

# Clés
redis-cli KEYS "*"
redis-cli KEYS "laravel_cache*"

# TTL
redis-cli TTL "laravel_cache:key"

# Mémoire
redis-cli INFO memory

# Clients
redis-cli CLIENT LIST
```

## Référence

| Concept | Référence |
|---------|-----------|
| Vue d'ensemble | [overview.md](references/overview.md) |
| Laravel Integration | [laravel-redis.md](references/laravel-redis.md) |
| Queue Workers | [queue.md](references/queue.md) |
| Cache Strategies | [cache.md](references/cache.md) |
| Pub/Sub | [pubsub.md](references/pubsub.md) |
