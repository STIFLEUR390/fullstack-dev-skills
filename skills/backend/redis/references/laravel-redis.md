# Laravel Redis

Intégration complète de Redis dans Laravel.

## Configuration

### config/database.php

```php
'redis' => [

    'client' => env('REDIS_CLIENT', 'phpredis'),

    'options' => [
        'prefix' => env('REDIS_PREFIX', 'laravel_'),
        'serializer' => Redis::SERIALIZER_PHP,
        'persistent' => env('REDIS_PERSISTENT', false),
    ],

    'default' => [
        'url' => env('REDIS_URL'),
        'host' => env('REDIS_HOST', '127.0.0.1'),
        'password' => env('REDIS_PASSWORD'),
        'port' => env('REDIS_PORT', '6379'),
        'database' => env('REDIS_DB', '0'),
        'read_timeout' => 60.0,
        'context' => [
            'stream' => [
                'verify_peer' => false,
            ],
        ],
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
REDIS_PREFIX=laravel_
```

## Installation phpredis

```bash
# Ubuntu/Debian
sudo apt-get install php8.3-redis

# macOS (Homebrew)
brew install php@8.3
pecl install redis

# Vérifier
php -m | grep redis
```

## Facade Redis

### Commandes de base

```php
use Illuminate\Support\Facades\Redis;

// Connection spécifique
Redis::connection('cache')->set('key', 'value');

// Pipeline
Redis::pipeline(function ($pipe) {
    for ($i = 0; $i < 1000; $i++) {
        $pipe->set("key:$i", $i);
    }
});

// Transaction
Redis::transaction(function ($redis) {
    $redis->set('key1', 'value1');
    $redis->set('key2', 'value2');
});
```

### Strings

```php
// Set
Redis::set('key', 'value');
Redis::setex('key', 3600, 'value');  // avec TTL

// Get
$value = Redis::get('key');

// Incrément
Redis::incr('counter');
Redis::incrby('counter', 10);
Redis::decr('counter');

// Multiple
Redis::mset(['key1' => 'val1', 'key2' => 'val2']);
$values = Redis::mget(['key1', 'key2']);

// Delete
Redis::del('key');
```

### Hashes

```php
// Set
Redis::hset('user:1', 'name', 'John');
Redis::hmset('user:1', [
    'name' => 'John',
    'email' => 'john@example.com',
]);

// Get
$name = Redis::hget('user:1', 'name');
$user = Redis::hgetall('user:1');

// Exists
if (Redis::hexists('user:1', 'email')) {
    // ...
}

// Delete
Redis::hdel('user:1', 'email');

// Keys/Values
$keys = Redis::hkeys('user:1');
$values = Redis::hvals('user:1');

// Length
$count = Redis::hlen('user:1');

// Incrément
Redis::hincrby('user:1', 'score', 10);
```

### Lists

```php
// Push
Redis::lpush('tasks', 'task1');
Redis::rpush('tasks', 'task2');

// Pop
$task = Redis::lpop('tasks');
$task = Redis::rpop('tasks');

// Range
$tasks = Redis::lrange('tasks', 0, -1);
$tasks = Redis::lrange('tasks', 0, 9);  // 10 premiers

// Length
$count = Redis::llen('tasks');

// Index
$task = Redis::lindex('tasks', 0);

// Trim
Redis::ltrim('tasks', 0, 99);  // garder 100
```

### Sets

```php
// Add
Redis::sadd('tags', 'php', 'laravel', 'redis');

// Members
$tags = Redis::smembers('tags');

// Check
if (Redis::sismember('tags', 'php')) {
    // ...
}

// Remove
Redis::srem('tags', 'php');

// Count
$count = Redis::scard('tags');

// Operations
$intersect = Redis::sinter(['set1', 'set2']);
$union = Redis::sunion(['set1', 'set2']);
$diff = Redis::sdiff(['set1', 'set2']);
```

### Sorted Sets

```php
// Add
Redis::zadd('leaderboard', 100, 'player1');
Redis::zadd('leaderboard', 150, 'player2');

// Range (asc)
$players = Redis::zrange('leaderboard', 0, -1);

// Reverse range (desc)
$top = Redis::zrevrange('leaderboard', 0, 9);  // top 10
$topWithScores = Redis::zrevrange('leaderboard', 0, 9, 'WITHSCORES');

// Score
$score = Redis::zscore('leaderboard', 'player1');

// Rank
$rank = Redis::zrank('leaderboard', 'player1');      // asc
$rank = Redis::zrevrank('leaderboard', 'player1');   // desc

// Count by score
$count = Redis::zcount('leaderboard', 0, 100);

// Remove
Redis::zrem('leaderboard', 'player1');

// Increment
Redis::zincrby('leaderboard', 10, 'player1');
```

## Pub/Sub

### Event Broadcasting

```php
// config/broadcasting.php
'connections' => [
    'redis' => [
        'driver' => 'redis',
        'connection' => 'default',
    ],
],
```

### Broadcast Event

```php
use Illuminate\Broadcasting\Channel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;

class OrderCreated implements ShouldBroadcast
{
    public function broadcastOn(): Channel
    {
        return new Channel('orders');
    }

    public function broadcastWith(): array
    {
        return ['order' => $this->order->toArray()];
    }

    public function broadcastAs(): string
    {
        return 'order.created';
    }
}

// Broadcast
OrderCreated::dispatch($order);
broadcast(new OrderCreated($order));
```

### Direct Pub/Sub

```php
// Publish
Redis::publish('channel', json_encode([
    'event' => 'user.created',
    'data' => ['id' => 1, 'name' => 'John'],
]));

// Subscribe (dans un worker/artisan command)
Redis::subscribe(['channel'], function ($message, $channel) {
    $data = json_decode($message, true);
    // Handle event
});
```

### Pattern Subscribe

```php
Redis::psubscribe(['user.*'], function ($message, $channel) {
    echo "Received on $channel: $message\n";
});
```

## Cache avec Redis

### Configuration

```php
// config/cache.php
'default' => env('CACHE_DRIVER', 'redis'),

'stores' => [
    'redis' => [
        'driver' => 'redis',
        'connection' => 'cache',
        'lock_connection' => 'default',
    ],
],
```

### Utilisation

```php
use Illuminate\Support\Facades\Cache;

// Remember (lazy loading)
$users = Cache::remember('users', 3600, function () {
    return User::all();
});

// Remember forever
$settings = Cache::rememberForever('settings', function () {
    return Setting::all();
});

// Put
Cache::put('key', 'value', 3600);
Cache::put('key', 'value', now()->addHours(1));

// Get
$value = Cache::get('key', 'default');

// Has
if (Cache::has('key')) {
    // ...
}

// Forget
Cache::forget('key');

// Pull (get + delete)
$value = Cache::pull('key');

// Add (si n'existe pas)
Cache::add('key', 'value', 3600);

// Forever
Cache::forever('key', 'value');
```

### Tags

```php
// Store avec tags
Cache::tags(['users', $user->id])
    ->put('user.' . $user->id, $user, 3600);

// Flush par tag
Cache::tags(['users'])->flush();

// Tags multiples
Cache::tags(['posts', 'user:' . $userId])
    ->put('post:' . $postId, $post, 3600);
```

### Locks

```php
use Illuminate\Support\Facades\Lock;

// Lock simple
$lock = Lock::get('process.payment');

if ($lock->get()) {
    try {
        PaymentProcessor::process($order);
    } finally {
        $lock->release();
    }
}

// Block jusqu'à acquisition
Lock::block('process.payment', 10);

// Force release
Lock::forceRelease('process.payment');

// Lock avec callback
Lock::lock('process.payment', 10, function () {
    PaymentProcessor::process($order);
});

// Owner
$lock = Cache::lock('process.payment', 10);
if ($lock->acquire()) {
    // ...
    $lock->release();
}
```

## Sessions avec Redis

### Configuration

```php
// config/session.php
'driver' => env('SESSION_DRIVER', 'redis'),
'connection' => 'sessions',
```

### .env

```env
SESSION_DRIVER=redis
SESSION_LIFETIME=120
```

## Rate Limiting

```php
use Illuminate\Support\Facades\RateLimiter;

// Tentatives de login
$executed = RateLimiter::attempt(
    'login:' . $request->ip(),
    5,           // max 5 tentatives
    function () {
        Auth::attempt($request->only('email', 'password'));
    },
    60           // par minute
);

if (!$executed) {
    $seconds = RateLimiter::availableIn('login:' . $request->ip());
    return back()->with('error', "Too many attempts. Try again in {$seconds}s.");
}

// Limiter par utilisateur
RateLimiter::for('api', function (Request $request) {
    return Limit::perMinute(60)->by($request->user()->id);
});
```

## Artisan Commands

```bash
# Info Redis
php artisan redis:info

# Voir les clés
redis-cli
> KEYS "laravel_cache*"

# TTL
redis-cli
> TTL "laravel_cache:key"

# Flush DB
redis-cli
> FLUSHDB
> FLUSHALL

# Monitor
redis-cli MONITOR
```

## Patterns

### Cache-Aside

```php
function getUser(int $id): ?User
{
    $cacheKey = "user:{$id}";

    $user = Cache::get($cacheKey);
    if ($user !== null) {
        return $user;
    }

    $user = User::find($id);
    if ($user === null) {
        return null;
    }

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

    Cache::put("user:{$id}", $user, 3600);

    return $user;
}
```

### Write-Behind

```php
// Mettre à jour le cache en arrière-plan
dispatch(function () use ($user) {
    Cache::put("user:{$user->id}", $user, 3600);
})->afterResponse();
```

## Telescope

Redis s'intègre avec Laravel Telescope pour le debug:

```php
// config/telescope.php
'watchers' => [
    'redis_watcher' => true,
],
```
