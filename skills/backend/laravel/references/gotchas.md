# Laravel Gotchas - Pièges Courants

## 1. Mass Assignment

**Symptôme** : `Illuminate\Database\Eloquent\MassAssignmentException`

**Cause** : Tentative de créer un modèle avec `fill()` ou `create()` sans `$fillable`.

**Solution** : Définir `$fillable` ou `$guarded`.

```php
// ❌ Erreur
$user = User::create($request->all());

// ✅ Solution 1: fillable
class User extends Model
{
    protected $fillable = ['name', 'email', 'password'];
}

// ✅ Solution 2: guarded (tout sauf id)
protected $guarded = ['id'];

// ✅ Solution 3: forceFill (déconseillé, bypass la protection)
$user->forceFill(['is_admin' => true]);
```

## 2. N+1 Query Problem

**Symptôme** : Page lente, trop de requêtes SQL (100+ pour une simple page).

**Cause** : Query dans une boucle sans eager loading.

```php
// ❌ Problème (N+1 queries)
$orders = Order::all(); // 1 query
foreach ($orders as $order) {
    echo $order->user->name; // N queries (une par order)
}

// ✅ Solution: Eager Loading
$orders = Order::with('user')->get(); // 2 queries (1 orders, 1 users)
foreach ($orders as $order) {
    echo $order->user->name;
}

// ✅ Multiple relations
$orders = Order::with(['user', 'items.product'])->get();

// ✅ Nested eager loading
$orders = Order::with('user.address')->get();

// ✅ Lazy eager loading
$orders = Order::all();
$orders->load(['user', 'items']);

// ✅ Conditional eager loading
$orders = Order::when($includeUser, fn($q) => $q->with('user'))->get();
```

## 3. Carbon Timezone Issues

**Symptôme** : Dates décalées, heures incorrectes.

**Cause** : Timezone de config vs timezone de base de données.

```php
// config/app.php
'timezone' => 'Europe/Paris',

// ❌ Problème
$user->created_at; // Peut être décalé

// ✅ Solution 1: Stocker en UTC, afficher en locale
// .env
APP_TIMEZONE=UTC

// ✅ Solution 2: Convertir au display
$user->created_at->timezone('Europe/Paris');

// ✅ Solution 3: Casting personnalisé
protected $casts = [
    'created_at' => 'datetime:Y-m-d H:i:s',
];

// ✅ Solution 4: Toujours stocker en UTC
date_default_timezone_set('UTC');
```

## 4. Route Cache Conflicts

**Symptôme** : Routes non mises à jour après modification.

**Cause** : `route:cache` actif en production.

**Solution** :

```bash
# Après modification des routes
php artisan route:clear

# Ou re-cacher
php artisan route:cache
```

## 5. Config Cache Issues

**Symptôme** : `config()` ne retourne pas les bonnes valeurs.

**Cause** : `config:cache` actif avec modifications non prises en compte.

**Solution** :

```bash
# Après modification de config/*.php
php artisan config:clear

# Puis re-cacher
php artisan config:cache
```

## 6. Relationships Not Saved

**Symptôme** : `user->orders` vide après création.

**Cause** : Oublier de définir la relation inverse ou le bon type de relation.

```php
// ❌ Problème
$user = User::find(1);
$order = Order::create(['user_id' => $user->id]);
$user->orders; // Vide car pas de rafraîchissement

// ✅ Solution 1: refresh
$user->refresh();

// ✅ Solution 2: useRelationships
$user->orders()->save($order);

// ✅ Solution 3: associate (pour belongsTo)
$order->user()->associate($user);
$order->save();
```

## 7. Middleware Order

**Symptôme** : Middleware ne s'exécute pas dans le bon ordre.

**Cause** : Ordre des middlewares dans `Kernel.php` ou `routeMiddleware`.

**Solution** :

```php
// Dans bootstrap/app.php (Laravel 12)
->withMiddleware(function (Middleware $middleware) {
    $middleware->web([
        \App\Http\Middleware\EncryptCookies::class,
        \Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse::class,
        \Illuminate\Session\Middleware\StartSession::class, // Doit être avant Auth
        \Illuminate\View\Middleware\ShareErrorsFromSession::class,
        \App\Http\Middleware\VerifyCsrfToken::class,
        \Illuminate\Routing\Middleware\SubstituteBindings::class,
        \App\Http\Middleware\Authenticate::class, // Après session
    ]);
})
```

## 8. Factory State Conflicts

**Symptôme** : Factory ne crée pas les données attendues.

**Cause** : Conflit entre états ou définitions.

```php
// ❌ Problème
User::factory()->admin()->create(); // Ne crée pas un admin

// ✅ Solution
// database/factories/UserFactory.php
public function admin(): static
{
    return $this->state(fn (array $attributes) => [
        'is_admin' => true,
    ]);
}

// ✅ Avec relations
public function withOrders(int $count = 1): static
{
    return $this->has(Order::factory()->count($count));
}
```

## 9. Observer Events Not Firing

**Symptôme** : Observer ne se déclenche pas.

**Cause** : Observer non enregistré ou mauvaise méthode.

**Solution** :

```php
// ❌ Problème: méthode mal nommée
class ProductObserver
{
    public function onCreating(Product $product) {} // ❌

    public function creating(Product $product) {} // ✅
}

// ✅ Enregistrer l'observer
// AppServiceProvider
public function boot(): void
{
    Product::observe(ProductObserver::class);
}
```

## 10. Queue Jobs Not Processing

**Symptôme** : Jobs en attente mais ne s'exécutent jamais.

**Cause** : Worker non lancé ou erreur de configuration.

**Solution** :

```bash
# Lancer le worker
php artisan queue:work

# Avec retry
php artisan queue:work --tries=3

# Mode verbose pour voir les erreurs
php artisan queue:work --verbose

# Vérifier la connexion
php artisan queue:failed

# Redis ne marche pas? Vérifier
redis-cli ping
```

## 11. Migrate Fresh Breaking Foreign Keys

**Symptôme** : `SQLSTATE[HY000]: General error: 3734` ou erreur de clé étrangère.

**Cause** : `migrate:fresh` drop des tables dans le mauvais ordre.

**Solution** :

```php
// ❌ Problème: migration sans foreign key checks
Schema::dropIfExists('orders'); // Erreur si users supprimé avant

// ✅ Solution: disable foreign key checks
public function down(): void
{
    Schema::disableForeignKeyConstraints();
    Schema::dropIfExists('orders');
    Schema::enableForeignKeyConstraints();
}

// ✅ Ou dropForeignKey avant
Schema::table('orders', function (Blueprint $table) {
    $table->dropForeign(['user_id']);
});
Schema::dropIfExists('orders');
```

## 12. Pagination with Appends

**Symptôme** : Les attributs appends ne sont pas inclus dans la pagination.

**Cause** : `appends` non respecté dans les resources.

**Solution** :

```php
// ❌ Problème
class Product extends Model
{
    protected $appends = ['full_name'];
}

// ✅ Solution: dans Resource
class ProductResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'full_name' => $this->full_name, // Inclure explicitement
        ];
    }
}
```

## 13. Testing Authentication

**Symptôme** : Tests échouent avec `401 Unauthorized`.

**Cause** : Utilisateur non authentifié dans le test.

**Solution** :

```php
// ❌ Problème
test('user can view profile', function () {
    $response = $this->get(route('profile.show')); // 401
});

// ✅ Solution 1: actingAs
test('user can view profile', function () {
    $user = User::factory()->create();
    $response = $this->actingAs($user)
        ->get(route('profile.show'));
    $response->assertOk();
});

// ✅ Solution 2: authenticated
test('user can view profile', function () {
    $user = User::factory()->create();
    $this->assertAuthenticatedAs($user);
    // ...
});
```

## 14. Storage Path Issues

**Symptôme** : Fichiers non trouvés ou permissions incorrectes.

**Cause** : `storage:link` non créé ou mauvais chemin.

**Solution** :

```bash
# Créer le lien symbolique
php artisan storage:link

# Vérifier les permissions
ls -la storage/app/public

# Changer si nécessaire
chmod -R 775 storage
```

## 15. Date Serialization

**Symptôme** : Dates sérialisées différemment (JSON vs array).

**Cause** : Cast par défaut vs sérialisation JSON.

```php
// ❌ Problème
$user->created_at; // Carbon object
$user->toArray(); // Date formatée différemment
$user->toJson(); // Encore différent

// ✅ Solution: casting uniforme
protected $casts = [
    'created_at' => 'datetime:Y-m-d H:i:s',
    'updated_at' => 'datetime:Y-m-d H:i:s',
];

// ✅ Ou sérialisation personnalisée
protected function serializeDate(DateTimeInterface $date): string
{
    return $date->format('Y-m-d H:i:s');
}
```

## 16. Scope Clarity

**Symptôme** : Scope ne retourne pas le bon type.

**Cause** : Oublier le type hint `Builder`.

```php
// ❌ Problème
public function scopeActive($query)
{
    return $query->where('active', true);
}

// ✅ Solution: type hint
public function scopeActive(Builder $query): Builder
{
    return $query->where('active', true);
}
```

## 17. Factories with Relationships

**Symptôme** : Factory échoue sur `foreign key constraint`.

**Cause** : Création sans IDs existants.

```php
// ❌ Problème
Order::factory()->create(); // Erreur si user_id requis

// ✅ Solution: avec relation
User::factory()
    ->has(Order::factory()->count(3))
    ->create();

// ✅ Ou avec pour user existant
$user = User::factory()->create();
Order::factory()->for($user)->create();
```

## 18. Enum Type Casting

**Symptôme** : Enum non converti correctement.

**Cause** : Cast manquant ou enum sans backing.

```php
// ❌ Problème
enum Status {
    case PENDING;
    case PAID;
}

// ✅ Solution: Backed enum
enum Status: string {
    case PENDING = 'pending';
    case PAID = 'paid';
}

// Dans le modèle
protected $casts = [
    'status' => Status::class,
];
```

## Debug Checklist

Quand quelque chose ne marche pas :

1. **Clear caches** : `php artisan optimize:clear`
2. **Check logs** : `tail -f storage/logs/laravel.log`
3. **Check environment** : `php artisan tinker` → `config('app.debug')`
4. **Check database** : `php artisan db:show` ou `php artisan db:table users`
5. **Check routes** : `php artisan route:list --path=users`
6. **Check queue** : `php artisan queue:failed`
7. **Migrate fresh** : `php artisan migrate:fresh --seed`
