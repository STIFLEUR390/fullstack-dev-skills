# Redis Cache Patterns

Patterns de caching avancés avec Redis et Laravel.

## Patterns de Base

### Cache-Aside (Lazy Loading)

L'application gère le cache manuellement.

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

**Avantages**: Simple, contrôle total
**Inconvénients**: Cache stampede possible

### Read-Through

Le driver cache gère le chargement automatique.

```php
// Custom Cache Repository
class UserRepository
{
    public function find(int $id): ?User
    {
        return Cache::remember("user:{$id}", 3600, function () use ($id) {
            return User::find($id);
        });
    }
}
```

**Avantages**: Code plus simple
**Inconvénients**: Dépendant du driver

### Write-Through

Écriture dans le cache et la DB simultanément.

```php
function updateUser(int $id, array $data): User
{
    $user = User::findOrFail($id);
    $user->update($data);

    // Mise à jour immédiate du cache
    Cache::put("user:{$id}", $user, 3600);

    return $user;
}
```

**Avantages**: Cache toujours à jour
**Inconvénients**: Écritures plus lentes

### Write-Back (Write-Behind)

Écriture asynchrone dans la DB.

```php
function updateUserAsync(int $id, array $data): User
{
    $user = User::findOrFail($id);
    $user->update($data);

    // Update cache immédiat
    Cache::put("user:{$id}", $user, 3600);

    // Update DB en arrière-plan
    dispatch(function () use ($user) {
        DB::table('users')
            ->where('id', $user->id)
            ->update($user->toArray());
    })->afterResponse();

    return $user;
}
```

**Avantages**: Écritures ultra-rapides
**Inconvénients**: Perte de données possible

## Patterns Avancés

### Cache Stampede Prevention

Plusieurs requêtes simultanées pour la même clé manquante.

#### Lock avec rememberForever

```php
use Illuminate\Support\Facades\Lock;

function getProduct(int $id): ?Product
{
    $cacheKey = "product:{$id}";

    $product = Cache::get($cacheKey);
    if ($product !== null) {
        return $product;
    }

    // Acquérir un lock
    $lock = Lock::get("cache:{$cacheKey}", 10);

    if ($lock->get()) {
        try {
            // Double-check
            $product = Cache::get($cacheKey);
            if ($product !== null) {
                return $product;
            }

            // Charger depuis DB
            $product = Product::find($id);
            if ($product) {
                Cache::put($cacheKey, $product, 3600);
            }

            return $product;
        } finally {
            $lock->release();
        }
    }

    // Attendre et réessayer
    sleep(1);
    return Cache::get($cacheKey);
}
```

#### Early Expiration

```php
function getProducts(): Collection
{
    $cacheKey = 'products:all';

    $products = Cache::get($cacheKey);
    if ($products !== null) {
        return $products;
    }

    // Mise en cache avec TTL aléatoire
    $products = Product::all();
    Cache::put($cacheKey, $products, rand(3000, 3600));

    return $products;
}
```

### Distributed Lock

```php
use Illuminate\Support\Facades\Lock;

// Acquérir un lock
$lock = Cache::lock('process.payment', 10);

try {
    if ($lock->acquire()) {
        // Processus critique
        PaymentProcessor::process($order);
    }
} finally {
    $lock?->release();
}

// Ou avec block
Cache::lock('process.payment', 10)->block(5, function () {
    PaymentProcessor::process($order);
});
```

### Rate Limiting

```php
use Illuminate\Support\Facades\RateLimiter;

// Par IP
$executed = RateLimiter::attempt(
    'login:' . $request->ip(),
    5,
    function () {
        // Login...
    },
    60
);

// Par utilisateur
RateLimiter::for('api', function (Request $request) {
    return Limit::perMinute(60)
        ->by($request->user()?->id ?: $request->ip());
});
```

### Cache Warming

Précharger le cache avant utilisation.

```php
// Artisan command
class WarmCacheCommand extends Command
{
    public function handle()
    {
        // Popular products
        Cache::forever('products:popular', Product::popular()->get());

        // Categories
        Cache::forever('categories:all', Category::all());

        // Settings
        Cache::forever('settings', Setting::all());

        $this->info('Cache warmed!');
    }
}
```

```bash
php artisan cache:warm
```

### Cache Tags

Invalidation groupée.

```php
// Store avec tags
Cache::tags(['users', $user->id])
    ->put('user:' . $user->id, $user, 3600);

Cache::tags(['posts', $post->user_id])
    ->put('post:' . $post->id, $post, 3600);

// Invalidate par tag
Cache::tags(['users'])->flush();
Cache::tags(['posts', $userId])->flush();
```

## Patterns de Données

### Counters

```php
// Incrément
Redis::incr('pageviews:home');
Redis::incrby('pageviews:home', 10);

// Avec TTL
if (!Redis::exists('pageviews:home:today')) {
    Redis::setex('pageviews:home:today', 86400, 0);
}
Redis::incr('pageviews:home:today');
```

### Leaderboards

```php
// Ajouter un score
Redis::zadd('leaderboard:monthly', $score, $userId);

// Top 10
$top = Redis::zrevrange('leaderboard:monthly', 0, 9, 'WITHSCORES');

// Rang d'un utilisateur
$rank = Redis::zrevrank('leaderboard:monthly', $userId);
$score = Redis::zscore('leaderboard:monthly', $userId);

// Pageination (page 2, 10 par page)
$page2 = Redis::zrevrange('leaderboard:monthly', 10, 19, 'WITHSCORES');

// Total
$total = Redis::zcard('leaderboard:monthly');
```

### Sessions

```php
// Configuration Laravel déjà prête
// config/session.php: 'driver' => 'redis'

// Utilisation normale
session(['key' => 'value']);
$value = session('key');
```

### Shopping Cart

```php
function addToCart(User $user, Product $product, int $quantity): void
{
    Redis::hset("cart:{$user->id}", $product->id, $quantity);
}

function getCart(User $user): array
{
    return Redis::hgetall("cart:{$user->id}");
}

function removeFromCart(User $user, Product $product): void
{
    Redis::hdel("cart:{$user->id}", $product->id);
}

function clearCart(User $user): void
{
    Redis::del("cart:{$user->id}");
}
```

### Auto-Complete

```php
function addSuggestions(string $prefix, string $word): void
{
    // Pour chaque préfixe
    for ($i = 1; $i <= strlen($word); $i++) {
        $p = substr($word, 0, $i);
        Redis::zadd("autocomplete:{$p}", 0, $word);
    }
}

function getSuggestions(string $prefix, int $count = 10): array
{
    return Redis::zrange("autocomplete:{$prefix}", 0, $count - 1);
}
```

### Pagination with Cache

```php
function getUsersPaginated(int $page, int $perPage = 15): LengthAwarePaginator
{
    $cacheKey = "users:page:{$page}:per:{$perPage}";

    return Cache::remember($cacheKey, 3600, function () use ($page, $perPage) {
        return User::paginate($perPage, ['*'], 'page', $page);
    });
}

// Invalidate all pages on change
User::created(function () {
    Cache::tags(['users'])->flush();
});
```

### Query Cache

```php
// Réutiliser les résultats de requêtes complexes
$popularProducts = Cache::remember('products:popular:30days', 3600, function () {
    return Product::where('created_at', '>=', now()->subDays(30))
        ->orderBy('views', 'desc')
        ->take(100)
        ->get();
});
```

## Cache Invalidation

### Time-Based (TTL)

```php
// Expiration automatique
Cache::put('key', 'value', 3600);
Cache::put('key', 'value', now()->addHours(1));
```

### Event-Based

```php
// Invalidation sur événement
User::updated(function ($user) {
    Cache::forget("user:{$user->id}");
    Cache::tags(["user:{$user->id}"])->flush();
});
```

### Active Invalidation

```php
// Invalidation immédiate
Cache::forget('key');
Cache::tags(['users'])->flush();
```

### Versioning

```php
function getUsers(): Collection
{
    $version = Cache::get('users:version', 1);
    return Cache::remember("users:v:{$version}", 3600, function () {
        return User::all();
    });
}

function invalidateUsers(): void
{
    Cache::increment('users:version');
}
```

## Hierarchical Caching

```php
// L1: Fast cache (Redis local)
// L2: Slower cache (Redis distant)
// L3: Database

function getProduct(int $id): ?Product
{
    // L1
    $product = Cache::store('redis-local')->get("product:{$id}");
    if ($product) {
        return $product;
    }

    // L2
    $product = Cache::store('redis-remote')->get("product:{$id}");
    if ($product) {
        Cache::store('redis-local')->put("product:{$id}", $product, 300);
        return $product;
    }

    // L3
    $product = Product::find($id);
    if ($product) {
        Cache::store('redis-remote')->put("product:{$id}", $product, 3600);
        Cache::store('redis-local')->put("product:{$id}", $product, 300);
    }

    return $product;
}
```

## Cache aside with Mutex

```php
use Illuminate\Support\Facades\Lock;

function getExpensiveData(string $key)
{
    return Cache::remember($key, 3600, function () use ($key) {
        // Acquérir lock pour éviter cache stampede
        return Lock::block("cache:{$key}", 10, function () use ($key) {
            // Double-check
            $data = Cache::get($key);
            if ($data) {
                return $data;
            }

            // Calcul coûteux
            $data = $this->expensiveCalculation();

            // Mettre en cache
            Cache::put($key, $data, 3600);

            return $data;
        });
    });
}
```

## Testing Cache

```php
use Illuminate\Support\Facades\Cache;

test('caches user data', function () {
    Cache::flush();

    $user = User::factory()->create();

    // First call - cache miss
    $user1 = getUser($user->id);
    expect(Cache::has("user:{$user->id}"))->toBeTrue();

    // Second call - cache hit
    $user2 = getUser($user->id);
    expect($user1->is($user2))->toBeTrue();
});

test('invalidates cache on update', function () {
    Cache::flush();

    $user = User::factory()->create();

    // Cache user
    getUser($user->id);

    // Update
    updateUser($user->id, ['name' => 'Updated']);

    // Cache invalidé
    expect(Cache::has("user:{$user->id}"))->toBeFalse();
});
```
