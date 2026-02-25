# Pest - Testing Laravel

Guide complet pour tester les applications Laravel avec Pest.

## Installation

```bash
# Installer Pest
composer require pestphp/pest --dev --with-all-dev
php artisan pest:install

# Structures optionnelles
php artisan pest:install --mini  # Mini configuration
php artisan pest:install --parallel  # Parallel testing
```

## Structure des Tests

```
tests/
├── Feature/        # Tests de fonctionnalités
│   ├── UserTest.php
│   └── OrderTest.php
├── Unit/           # Tests unitaires
│   ├── UserTest.php
│   └── CalculatorTest.php
├── Pests.php       # Configuration
└── TestCase.php    # Classe de base
```

## Tests de Base

### Syntaxe Pest

```php
// Test basique
test('addition works', function () {
    expect(1 + 1)->toBe(2);
});

// Avec description
it('can subtract numbers', function () {
    expect(5 - 3)->toBe(2);
});

// Classe de test
class UserTest extends TestCase
{
    public function test_user_can_be_created(): void
    {
        $user = User::factory()->create();
        $this->assertDatabaseHas('users', [
            'email' => $user->email,
        ]);
    }
}
```

### Assertions Pest

```php
test('pest expectations', function () {
    $value = 42;
    $string = 'hello';
    $user = User::factory()->create();
    $collection = collect([1, 2, 3]);

    // Valeur
    expect($value)->toBe(42);
    expect($value)->toBeGreaterThan(40);
    expect($value)->toBeIn([40, 41, 42]);

    // Chaînes
    expect($string)->toBe('hello');
    expect($string)->toContain('ell');
    expect($string)->toMatch('/ell/');

    // True/False
    expect(true)->toBeTrue();
    expect(false)->toBeFalse();
    expect($value)->toBeTruthy();

    // Null
    expect(null)->toBeNull();
    expect($value)->not->toBeNull();

    // Compteurs
    expect($collection)->toHaveCount(3);
    expect($collection)->toBeEmpty();

    // Database
    expect($user)->toBeInstanceOf(User::class);
    expect($user->id)->toBeInt();
});
```

## Tests d'API

### Test de Route

```php
test('user can view profile', function () {
    $user = User::factory()->create();

    actingAs($user)
        ->get(route('users.show', $user))
        ->assertOk()
        ->assertSee($user->name);
});
```

### Test JSON

```php
test('can create user via API', function () {
    $data = [
        'name' => 'John Doe',
        'email' => 'john@example.com',
        'password' => 'secret123',
    ];

    $this->postJson(route('api.users.store'), $data)
        ->assertCreated()
        ->assertJson([
            'name' => 'John Doe',
            'email' => 'john@example.com',
        ])
        ->assertJsonPath('name', 'John Doe');
});
```

### Validation

```php
test('validation fails for invalid email', function () {
    $this->postJson(route('api.users.store'), [
        'name' => 'John',
        'email' => 'invalid-email',
    ])->assertUnprocessable()
      ->assertJsonValidationErrors(['email']);
});
```

## Tests d'Authentification

### Acting As

```php
test('authenticated user can access dashboard', function () {
    $user = User::factory()->create();

    actingAs($user)
        ->get('/dashboard')
        ->assertOk();
});

test('guest cannot access dashboard', function () {
    $this->get('/dashboard')
        ->assertRedirect('/login');
});
```

### Abilities

```php
test('user can update own profile', function () {
    $user = User::factory()->create();

    actingAs($user)
        ->put(route('users.update', $user), [
            'name' => 'Updated',
        ])
        ->assertRedirect();
});

test('user cannot update others profile', function () {
    $user = User::factory()->create();
    $other = User::factory()->create();

    actingAs($user)
        ->put(route('users.update', $other), [
            'name' => 'Hacked',
        ])
        ->assertForbidden();
});
```

## Factories

### Utilisation

```php
use App\Models\User;
use App\Models\Order;

// Créer une instance
$user = User::factory()->make();  // Pas sauvegardé
$user = User::factory()->create(); // Sauvegardé en DB

// Multiple
$users = User::factory()->count(10)->create();

// Avec données
$user = User::factory()->create([
    'name' => 'John Doe',
    'email' => 'john@example.com',
]);

// Relations
$order = Order::factory()
    ->for(User::factory()->create())
    ->create();

// Avec états
User::factory()->verified()->create();
User::factory()->admin()->create();
```

### Définir une Factory

```php
// database/factories/UserFactory.php
class UserFactory extends Factory
{
    protected $model = User::class;

    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'password' => bcrypt('password'),
        ];
    }

    // États
    public function verified(): static
    {
        return $this->state(fn (array $attributes) => [
            'email_verified_at' => now(),
        ]);
    }

    public function admin(): static
    {
        return $this->state(fn (array $attributes) => [
            'role' => 'admin',
        ]);
    }
}
```

## Datasets

### Données Paramétrées

```php
test('email validation', function ($email, $isValid) {
    $valid = Validator::make(['email' => $email], [
        'email' => 'required|email',
    ])->passes();

    expect($valid)->toBe($isValid);
})->with([
    ['user@example.com', true],
    ['invalid-email', false],
    ['user@', false],
    ['', false],
]);
```

### Datasets Només

```php
test('password complexity', function ($password, $isValid) {
    // ...
})->with('passwords');

// Pests.php
uses()->beforeEach()->beforeTest(function () {
    expect()->extend('toBeComplexPassword', function () {
        // ...
    });
})->with('passwords', [
    'simple' => ['password', false],
    'complex' => ['P@ssw0rd!', true],
]);
```

## Mocking

### Facades

```php
use Illuminate\Support\Facades\Mail;

test('sends welcome email', function () {
    Mail::fake();

    $user = User::factory()->create();

    Mail::assertSent(WelcomeEmail::class, function ($mail) use ($user) {
        return $mail->hasTo($user->email);
    });
});
```

### Events

```php
use App\Events\UserCreated;
use Illuminate\Support\Facades\Event;

test('dispatches user created event', function () {
    Event::fake([UserCreated::class]);

    $user = User::factory()->create();

    Event::assertDispatched(UserCreated::class, function ($event) use ($user) {
        return $event->user->id === $user->id;
    });
});
```

### Jobs

```php
use App\Jobs\SendWelcomeEmail;
use Illuminate\Support\Facades\Queue;

test('queues welcome email job', function () {
    Queue::fake();

    $user = User::factory()->create();

    Queue::assertPushed(SendWelcomeEmail::class, function ($job) use ($user) {
        return $job->user->id === $user->id;
    });
});
```

### Storage

```php
use Illuminate\Support\Facades\Storage;

test('uploads avatar', function () {
    Storage::fake('avatars');

    $file = UploadedFile::fake()->image('avatar.jpg');

    $user = User::factory()->create();
    $user->avatar = $file->store('avatars', 'avatars');
    $user->save();

    Storage::disk('avatars')->assertExists('avatars/' . $file->hashName());
});
```

## Tests de Base de Données

### Database Transactions

```php
// Pests.php
uses()->beforeEach(function () {
    // Avant chaque test
    $this->withoutExceptionHandling();
})->afterEach(function () {
    // Après chaque test
    // RefreshDatabase se fait automatiquement si configuré
});
```

### RefreshDatabase

```php
// TestCase.php ou Pests.php
uses(RefreshDatabase::class)->in('Feature');

// Dans un test
test('creates order', function () {
    $order = Order::factory()->create();

    $this->assertDatabaseHas('orders', [
        'id' => $order->id,
    ]);
});
```

### Migrations

```php
test('database schema is correct', function () {
    $this->assertDatabaseCount('users', 0);

    User::factory()->count(5)->create();

    $this->assertDatabaseCount('users', 5);

    $this->assertDatabaseHas('users', [
        'email' => 'test@example.com',
    ]);

    $this->assertDatabaseMissing('users', [
        'email' => 'nonexistent@example.com',
    ]);
});
```

## Tests HTTP Avancés

### Suite de Tests

```php
test('full order flow', function () {
    // Créer utilisateur
    $user = User::factory()->create();

    // Créer des produits
    $products = Product::factory()->count(3)->create();

    // Créer une commande
    $response = actingAs($user)
        ->postJson(route('orders.store'), [
            'items' => $products->map(fn ($p) => [
                'product_id' => $p->id,
                'quantity' => 2,
            ])->toArray(),
        ])
        ->assertCreated();

    // Vérifier en base de données
    $this->assertDatabaseHas('orders', [
        'user_id' => $user->id,
        'status' => 'pending',
    ]);

    // Vérifier la réponse
    $response->assertJsonStructure([
        'id',
        'user_id',
        'items',
        'total',
    ]);
});
```

### Middleware

```php
test('api requires authentication', function () {
    $this->getJson(route('api.user.profile'))
        ->assertUnauthorized();
});

test('api rate limiting works', function () {
    $user = User::factory()->create();

    for ($i = 0; $i < 60; $i++) {
        actingAs($user)
            ->getJson(route('api.users.index'))
            ->assertOk();
    }

    actingAs($user)
        ->getJson(route('api.users.index'))
        ->assertStatus(429); // Too Many Requests
});
```

## Hooks

### Before/After

```php
uses()
    ->beforeEach(function () {
        // Avant chaque test
        $this->user = User::factory()->create();
    })
    ->afterEach(function () {
        // Après chaque test
        // Cleanup si nécessaire
    });

test('example test', function () {
    // $this->user est disponible
    expect($this->user)->toBeInstanceOf(User::class);
});
```

### BeforeAll/AfterAll

```php
uses()
    ->beforeAll(function () {
        // Une seule fois avant tous les tests
        $this->appConfig = loadTestConfig();
    })
    ->afterAll(function () {
        // Une seule fois après tous les tests
        cleanupTestConfig();
    });
```

## Parallel Testing

```bash
# Installer le plugin
composer require brianium/paratest --dev

# Lancer en parallèle
php artisan pest --parallel

# Avec processus personnalisés
php artisan pest --parallel --processes=8
```

## Couverture de Code

```bash
# Générer la couverture
php artisan pest --coverage

# Avec format HTML
php artisan pest --coverage --min=80

# Format spécifique
php artisan pest --coverage --coverage-html=coverage
```

### Minimale Coverage

```php
// Pests.php
expect()->extend('toBeCovered', function () {
    // Custom assertion
});

// Minimum coverage
use()->beforeEach()->ensureCoverage();
```

## Commandes Utiles

```bash
php artisan pest                          # Tous les tests
php artisan pest --filter=UserTest        # Classe spécifique
php artisan pest --filter="user can"     # Pattern de nom
php artisan pest --group=integration      # Groupe de tests
php artisan pest --fail-fast              # Arrêter au premier échec
php artisan pest --stop-on-failure        # Pareil
php artisan pest --compact                # Sortie compacte
php artisan pest --verbose                # Sortie détaillée
php artisan pest --debug                  // Mode debug
```

## Groupes de Tests

```php
// Définir un groupe
uses()->group('integration')->in('Feature');

// Dans un test
test('example', function () {
    // ...
})->group('critical', 'api');

// Lancer par groupe
php artisan pest --group=integration
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de test
- Voir [vitest.md](vitest.md) pour les tests Vue/Nuxt
- Voir [playwright.md](playwright.md) pour les tests E2E
