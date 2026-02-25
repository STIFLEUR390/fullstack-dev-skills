# Laravel Patterns and Anti-Patterns

## Patterns Recommandés

### 1. Action Classes

Les Actions encapsulent une logique métier unique et réutilisable.

**Quand l'utiliser** : Logique métier complexe, réutilisabilité, testabilité.

```php
// app/Actions/ProcessPaymentAction.php
namespace App\Actions;

final class ProcessPaymentAction
{
    public function execute(Order $order, PaymentDetails $details): PaymentResult
    {
        // Validate
        if (!$order->canBePaid()) {
            throw new CannotPayOrderException;
        }

        // Process payment via gateway
        $result = PaymentGateway::charge($order->total, $details);

        // Update order
        $order->update(['status' => OrderStatus::PAID]);

        // Dispatch events
        event(new OrderPaid($order, $result));

        return $result;
    }
}
```

### 2. Form Request Validation

Toujours valider via Form Requests, jamais dans les contrôleurs.

```php
// app/Http/Requests/UpdateProductRequest.php
namespace App\Http\Requests;

final class UpdateProductRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('update', $this->product);
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'price' => ['required', 'numeric', 'min:0'],
            'category_id' => ['exists:categories,id'],
            'is_active' => ['boolean'],
        ];
    }

    public function prepareForValidation()
    {
        $this->merge([
            'slug' => Str::slug($this->name),
        ]);
    }
}
```

### 3. API Resources

Toujours transformer les données pour les API via Resources.

```php
// app/Http/Resources/ProductResource.php
namespace App\Http\Resources;

final class ProductResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'price' => $this->price,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'created_at' => $this->created_at->toIso8601String(),
        ];
    }
}

// Avec conditions
$this->mergeWhen($this->user->isAdmin(), ['internal_notes' => $this->notes]);
```

### 4. Query Scopes

Encapsuler la logique de requête dans des scopes.

```php
// app/Models/Product.php
class Product extends Model
{
    public function scopeActive(Builder $query): Builder
    {
        return $query->where('is_active', true);
    }

    public function scopeInCategory(Builder $query, int $categoryId): Builder
    {
        return $query->where('category_id', $categoryId);
    }

    public function scopeSearch(Builder $query, string $term): Builder
    {
        return $query->where('name', 'like', "%{$term}%");
    }
}

// Utilisation
$products = Product::active()
    ->inCategory(5)
    ->search('laptop')
    ->paginate(20);
```

### 5. Observer Pattern

Les Observers réagissent aux événements du modèle.

```php
// app/Observers/ProductObserver.php
namespace App\Observers;

class ProductObserver
{
    public function creating(Product $product): void
    {
        $product->slug = Str::slug($product->name);
    }

    public function deleted(Product $product): void
    {
        Cache::forget("product:{$product->id}");
    }
}

// Enregistrement dans AppServiceProvider
public function boot(): void
{
    Product::observe(ProductObserver::class);
}
```

### 6. Value Objects

Encapsuler des concepts métier complexes.

```php
// app/ValueObjects/Money.php
namespace App\ValueObjects;

readonly class Money
{
    public function __construct(
        public int $amount,  // En centimes
        public string $currency = 'EUR'
    ) {
        if ($amount < 0) {
            throw new InvalidArgumentException('Amount cannot be negative');
        }
    }

    public function add(Money $other): Money
    {
        if ($other->currency !== $this->currency) {
            throw new CurrencyMismatchException;
        }

        return new self($this->amount + $other->amount, $this->currency);
    }

    public function toDecimal(): float
    {
        return $this->amount / 100;
    }
}
```

### 7. Enums pour États

Utiliser des Enums PHP 8.1+ pour les états.

```php
// app/Enums/OrderStatus.php
namespace App\Enums;

enum OrderStatus: string
{
    case PENDING = 'pending';
    case PAID = 'paid';
    case SHIPPED = 'shipped';
    case DELIVERED = 'delivered';
    case CANCELLED = 'cancelled';

    public function canBePaid(): bool
    {
        return $this === self::PENDING;
    }

    public function canBeCancelled(): bool
    {
        return $this !== self::DELIVERED && $this !== self::CANCELLED;
    }
}

// Dans le modèle
protected $casts = [
    'status' => OrderStatus::class,
];
```

### 8. Jobs pour Taches Longues

Déleguer les tâches longues aux queues.

```php
// app/Jobs/ExportOrdersJob.php
namespace App\Jobs;

class ExportOrdersJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 3;
    public int $timeout = 120;

    public function __construct(
        private readonly User $user,
        private readonly array $filters
    ) {}

    public function handle(): void
    {
        $orders = Order::query()
            ->where($this->filters)
            ->get();

        $csv = $this->generateCsv($orders);

        Storage::disk('exports')->put(
            "orders/{$this->user->id}/export.csv",
            $csv
        );

        $this->user->notify(new ExportReadyNotification);
    }

    public function failed(Throwable $exception): void
    {
        $this->user->notify(new ExportFailedNotification($exception));
    }
}
```

## Anti-Patterns à Éviter

### 1. Logic in Controllers

```php
// ❌ Mauvais
public function store(Request $request)
{
    $user = User::create($request->validated());
    Mail::to($user)->send(new WelcomeMail());
    Cache::forget('users');
    // ... 50 lines of logic
}

// ✅ Bon
public function store(StoreUserRequest $request, CreateUserAction $action)
{
    $user = $action->execute($request->validated());
    return new UserResource($user);
}
```

### 2. Returning Models Directly in APIs

```php
// ❌ Mauvais
public function show(User $user)
{
    return $user; // Exposes all fields, including secrets
}

// ✅ Bon
public function show(User $user)
{
    return new UserResource($user);
}
```

### 3. Queries in Blade

```php
// ❌ Mauvais
@foreach (User::where('active', true)->get() as $user)

// ✅ Bon
// Dans le contrôleur
$activeUsers = User::active()->get();

// Dans Blade
@foreach ($activeUsers as $user)
```

### 4. Raw SQL sans Eloquent

```php
// ❌ Mauvais
$users = DB::select('SELECT * FROM users WHERE active = ?', [1]);

// ✅ Bon
$users = User::active()->get();

// Pour queries complexes, utiliser Eloquent
User::selectRaw('COUNT(*) as count')
    ->groupBy('status')
    ->get();
```

### 5. Facades au lieu de DI

```php
// ❌ Mauvais
use Illuminate\Support\Facades\Cache;
class UserService
{
    public function cache()
    {
        Cache::put('key', 'value');
    }
}

// ✅ Bon
use Illuminate\Contracts\Cache\Repository;
class UserService
{
    public function __construct(
        private readonly Repository $cache
    ) {}

    public function cache()
    {
        $this->cache->put('key', 'value');
    }
}
```

### 6. Validation dans les Controllers

```php
// ❌ Mauvais
public function store(Request $request)
{
    $validated = $request->validate([
        'name' => 'required|string',
    ]);
}

// ✅ Bon
public function store(StoreUserRequest $request)
{
    // Validation déjà faite dans FormRequest
    $user = User::create($request->validated());
}
```

### 7. Queries dans les Boucles

```php
// ❌ Mauvais (N+1 query)
foreach ($orders as $order) {
    echo $order->user->name;
}

// ✅ Bon (eager loading)
$orders = Order::with('user')->get();
foreach ($orders as $order) {
    echo $order->user->name;
}
```

### 8. Mass Assignment sans Protection

```php
// ❌ Mauvais
User::create($request->all());

// ✅ Bon
// Dans le modèle
protected $fillable = ['name', 'email'];

// Ou utiliser FormRequest + validated()
User::create($request->validated());
```

## Patterns de Repository

Les Repositories ne sont plus nécessaires avec Eloquent, mais peuvent être utiles pour :

- Abstraction d'une API externe
- Changement de source de données
- Tests complexes

```php
// app/Repositories/OrderRepository.php
namespace App\Repositories;

interface OrderRepositoryInterface
{
    public function find(int $id): ?Order;
    public function getByStatus(OrderStatus $status): Collection;
    public function create(array $data): Order;
}

class EloquentOrderRepository implements OrderRepositoryInterface
{
    public function find(int $id): ?Order
    {
        return Order::find($id);
    }

    public function getByStatus(OrderStatus $status): Collection
    {
        return Order::where('status', $status->value)->get();
    }

    public function create(array $data): Order
    {
        return Order::create($data);
    }
}
```

## Conventions de Nommage

| Type | Convention | Exemple |
|------|-----------|---------|
| Model | Singular | `User`, `OrderItem` |
| Controller | Singular + "Controller" | `UserController` |
| Migration | Snake_case, describe table | `create_users_table` |
| Request | Singular + "Request" | `StoreUserRequest` |
| Resource | Singular + "Resource" | `UserResource` |
| Action | Verb + Noun + "Action" | `CreateUserAction` |
| Job | Verb + Noun + "Job" | `ProcessPaymentJob` |
| Event | Noun + Past Verb | `OrderPaid` |
| Listener | Verb + Noun + "Listener" | `SendOrderNotification` |
| Command | Name:Signature | `email:send` |
