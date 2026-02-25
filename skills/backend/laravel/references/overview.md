# Laravel 12 Overview

Laravel 12 est un framework PHP 8.2+ (recommandé 8.3+) pour les applications web modernes avec une syntaxe expressive et des outils puissants. Sorti le 24 février 2025.

## Nouveautés Laravel 12

- **Structure simplifiée** : Tous les fichiers d'application dans `app/`
- **Configuration centralisée** : `bootstrap/app.php` remplace `app/Http/Kernel.php` et `app/Exceptions/Handler.php`
- **PHP 8.2-8.4** : Support des dernières versions de PHP
- **Nouveaux Starter Kits** : React et Vue avec Inertia 2, TypeScript, shadcn/ui
- **Livewire + Flux UI** : Starter kit Livewire avec Flux UI
- **WorkOS AuthKit** : Intégration authentification moderne (SSO, passwordless)
- **Maintenance Release** : Focus sur qualité et compatibilité ascendante

## Structure de Projet Laravel 12

```
app/
├── Actions/              # Single-purpose action classes (recommended)
├── Contracts/            # Interfaces pour DI
├── DTOs/                 # Data Transfer Objects
├── Enums/                # PHP 8.1+ enums
├── Events/               # Domain events
├── Http/
│   ├── Controllers/      # Controllers (minces)
│   ├── Middleware/       # Middleware
│   ├── Requests/         # Form Requests (validation)
│   └── Resources/        # API Resources
├── Jobs/                 # Queued jobs
├── Listeners/            # Event listeners
├── Models/               # Eloquent models
├── Policies/             # Authorization
├── Providers/            # Service providers
└── Services/             # Business logic (alternative to Actions)

bootstrap/
└── app.php               # Configuration centralisée (remplace Kernel et Exceptions)

config/                   # Fichiers de configuration
database/                 # Migrations, seeders, factories
public/                   # Point d'entrée public
resources/                # Views, lang, assets
routes/                   # Définition des routes
storage/                  # Logs, cache, fichiers compilés
tests/                    # Tests Pest et PHPUnit
```

## Structure de Projet Moderne

```
app/
├── Actions/              # Single-purpose action classes (recommended)
├── Contracts/            # Interfaces pour DI
├── DTOs/                 # Data Transfer Objects
├── Enums/                # PHP 8.1+ enums
├── Events/               # Domain events
├── Exceptions/           # Exception handlers
├── Http/
│   ├── Controllers/      # Controllers (minces)
│   ├── Middleware/       # Middleware
│   ├── Requests/         # Form Requests (validation)
│   └── Resources/        # API Resources
├── Jobs/                 # Queued jobs
├── Listeners/            # Event listeners
├── Models/               # Eloquent models
├── Policies/             # Authorization
├── Providers/            # Service providers
└── Services/             # Business logic (alternative to Actions)
```

## Patterns Recommandés

### Action Classes

Les Actions sont des classes single-purpose qui encapsulent une logique métier.

```php
// app/Actions/CreateOrderAction.php
namespace App\Actions;

final class CreateOrderAction
{
    public function execute(array $data, User $user): Order
    {
        $order = Order::query()->create([
            'user_id' => $user->id,
            'total' => $data['total'],
            'status' => OrderStatus::PENDING,
        ]);

        foreach ($data['items'] as $item) {
            $order->items()->create($item);
        }

        event(new OrderCreated($order));

        return $order;
    }
}
```

### Form Requests

La validation se fait toujours dans les Form Requests, jamais dans les contrôleurs.

```php
// app/Http/Requests/StoreOrderRequest.php
namespace App\Http\Requests;

final class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'items' => ['required', 'array', 'min:1'],
            'items.*.product_id' => ['required', 'exists:products,id'],
            'items.*.quantity' => ['required', 'integer', 'min:1'],
        ];
    }

    public function validated(): array
    {
        $data = parent::validated();
        $data['user_id'] = $this->user()->id;
        return $data;
    }
}
```

### API Resources

Les Resources transforment les modèles pour les réponses API.

```php
// app/Http/Resources/OrderResource.php
namespace App\Http\Resources;

final class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'total' => $this->total,
            'status' => $this->status->value,
            'items' => OrderItemResource::collection($this->whenLoaded('items')),
            'created_at' => $this->created_at->toIso8601String(),
        ];
    }
}
```

## Concepts Fondamentaux

### Service Container

Laravel utilise l'injection de dépendances via le Service Container.

```php
// Constructor injection (recommended)
public function __construct(
    private readonly CreateUserAction $createUser,
) {}

// App::make() or resolve() when needed
$userAction = resolve(CreateUserAction::class);
```

### Facades vs DI

Préférer l'injection de dépendances pour la testabilité.

```php
// ❌ Eviter
use Illuminate\Support\Facades\Cache;
$value = Cache::get('key');

// ✅ Préférer
use Illuminate\Contracts\Cache\Repository;
public function __construct(
    private readonly Repository $cache,
) {}
```

### Eloquent ORM

Eloquent fournit une abstraction ActiveRecord élégante.

```php
// Query builder
$users = User::query()
    ->with('orders')
    ->where('active', true)
    ->orderBy('created_at', 'desc')
    ->paginate(20);

// Relationships
$user->orders()->where('status', OrderStatus::PAID)->get();
```

## Routing

### API Routes

```php
// routes/api.php
Route::apiResource('users', UserController::class);
Route::prefix('users')->name('users.')->group(function () {
    Route::get('{user}/orders', [UserOrderController::class, 'index'])
        ->name('orders.index');
});
```

### Route Model Binding

```php
// Implicit binding (auto-resolve by id)
public function show(User $user): UserResource
{
    return new UserResource($user);
}

// Custom key
Route::get('users/{user:slug}', [UserController::class, 'show']);
```

## Configuration

### Environment Variables

```bash
# .env
APP_NAME="My App"
APP_ENV=local
APP_KEY=base64:...
APP_DEBUG=true
APP_URL=http://localhost

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=root
DB_PASSWORD=

QUEUE_CONNECTION=database
CACHE_DRIVER=redis
SESSION_DRIVER=redis
```

### Config Access

```php
// Get config value
$debug = config('app.debug');

// Set runtime (not persisted)
config(['app.debug' => false]);
```

## Testing avec Pest

```php
// tests/Feature/UserTest.php
use App\Models\User;

test('user can view profile', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->get(route('users.show', $user));

    $response->assertOk()
        ->assertJson(['id' => $user->id]);
});
```

## Artisan CLI

```bash
# Common commands
php artisan list                    # List all commands
php artisan migrate                  # Run migrations
php artisan migrate:fresh --seed     # Fresh migration with seed
php artisan queue:work               # Process queue jobs
php artisan optimize:clear           # Clear all caches
php artisan route:list               # List all routes
php artisan tinker                   # REPL console
```

## Next Steps

- Voir [patterns.md](patterns.md) pour les patterns avancés
- Voir [gotchas.md](gotchas.md) pour les pièges courants
- Voir [templates/](templates/) pour du code complet
