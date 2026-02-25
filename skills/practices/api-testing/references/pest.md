# Pest Testing Framework

Guide complet de Pest pour tester les APIs Laravel.

## Installation

```bash
composer require pestphp/pest --dev --with-all-dev
php artisan pest:install
```

### Structure créée

```
tests/
├── Pest.php            # Configuration
├── Unit/               # Tests unitaires
├── Feature/            # Tests API
└── TestCase.php        # Classe de base
```

## Syntaxe de Base

### Test simple

```php
it('can get user', function () {
    $user = User::factory()->create();

    $response = $this->getJson("/api/users/{$user->id}");

    $response->assertStatus(200);
});

test('can get user', function () {
    // Identique à it()
});
```

### Test avec données

```php
it('can create user', function ($name, $email) {
    $response = $this->postJson('/api/users', [
        'name' => $name,
        'email' => $email,
    ]);

    $response->assertStatus(201);
})->with([
    ['John Doe', 'john@example.com'],
    ['Jane Smith', 'jane@example.com'],
]);
```

## Assertions - Expect API

### Valeurs

```php
it('asserts values', function () {
    $user = User::factory()->create();

    expect($user->name)->toBe('John Doe');
    expect($user->email)->toBe('john@example.com');
    expect($user->id)->toBeInt();
    expect($user->created_at)->toBeInstanceOf(Carbon::class);
});
```

### Chaines

```php
it('asserts strings', function () {
    $name = 'John Doe';

    expect($name)->toBeString()
        ->toContain('John')
        ->toStartWith('John')
        ->toEndWith('Doe')
        ->toHaveLength(8)
        ->toMatch('/[A-Z][a-z]+ [A-Z][a-z]+/');
});
```

### Tableaux

```php
it('asserts arrays', function () {
    $users = User::factory()->count(3)->create();

    expect($users)->toHaveCount(3)
        ->sequence(
            fn ($user) => $user->id->toBe(1),
            fn ($user) => $user->id->toBe(2),
            fn ($user) => $user->id->toBe(3),
        );
});
```

### Collections

```php
it('asserts collections', function () {
    $users = User::all();

    expect($users)->each->toBeInstanceOf(User::class);
    expect($users->pluck('email'))->each->toContain('@');
});
```

### Nombres

```php
it('asserts numbers', function () {
    $count = User::count();

    expect($count)->toBeInt()
        ->toBeGreaterThan(0)
        ->toBeLessThan(1000);
});
```

### Booléens

```php
it('asserts booleans', function () {
    $user = User::factory()->admin()->create();

    expect($user->isAdmin())->toBeTrue()
        ->and($user->isBanned())->toBeFalse();
});
```

### Null

```php
it('asserts null', function () {
    $user = User::factory()->unverified()->create();

    expect($user->email_verified_at)->toBeNull();
});
```

### Exceptions

```php
it('throws exception', function () {
    throw new Exception('Something went wrong');
})->throws(Exception::class, 'Something went wrong');

it('throws validation exception', function () {
    User::create(['email' => 'invalid']);
})->throws(ValidationException::class);
```

## Hooks

### beforeEach/afterEach

```php
beforeEach(function () {
    // Avant chaque test
    $this->user = User::factory()->create();
});

afterEach(function () {
    // Après chaque test
    Cache::flush();
});
```

### beforeAll/afterAll

```php
beforeAll(function () {
    // Une fois avant tous les tests
    $this->apiKey = config('services.external.key');
});

afterAll(function () {
    // Une fois après tous les tests
    Storage::delete('temp.txt');
});
```

### Dans fichier Pest.php

```php
uses(Tests\TestCase::class)
    ->beforeEach(function () {
        // Global pour tous les tests
    })
    ->afterEach(function () {
        //
    })
    ->in('Feature');
```

## Datasets

### Datasets simples

```php
it('validates email format', function ($email, $isValid) {
    $response = $this->postJson('/api/users', [
        'name' => 'John',
        'email' => $email,
    ]);

    if ($isValid) {
        $response->assertStatus(201);
    } else {
        $response->assertStatus(422);
    }
})->with([
    'valid email' => ['john@example.com', true],
    'invalid format' => ['invalid-email', false],
    'missing domain' => ['john@', false],
]);
```

### Dataset provider

```php
it('validates email format', function ($email, $isValid) {
    //
})->with('emails');

// Dans fichiers ou Helpers
dataset('emails', function () {
    return [
        'valid' => ['john@example.com', true],
        'invalid' => ['invalid', false],
    ];
});
```

### Dataset généré

```php
it('validates required fields', function ($field) {
    $data = ['name' => 'John', 'email' => 'john@example.com'];
    unset($data[$field]);

    $response = $this->postJson('/api/users', $data);
    $response->assertStatus(422);
})->with(['name', 'email']);
```

## Higher-Order Tests

### skipIf

```php
it('runs on php 8.3+', function () {
    expect(PHP_VERSION_ID)->toBeGreaterThanOrEqual(80300);
})->skipIf(PHP_VERSION_ID < 80300);
```

### skipUnless

```php
it('runs in ci only', function () {
    expect(env('CI'))->toBeTrue();
})->skipUnless(env('CI'));
```

### depends

```php
it('creates user', function () {
    $this->user = User::factory()->create();
    expect($this->user)->not->toBeNull();
});

it('deletes user', function () {
    expect($this->user)->not->toBeNull();
    $this->user->delete();
    $this->user = null;
})->depends('it creates user');
```

## Covers

```php
it('covers user creation', function () {
    User::create(['name' => 'John']);
})->covers(User::class);
```

## Groups

### Définir un groupe

```php
uses()->group('api', 'users')->in('Feature/UserApiTest.php');

// Ou
it('does something', function () {
    //
})->group('api', 'users');
```

### Lancer par groupe

```bash
pest --group api
pest --group users
```

## Tests Inversés

```php
it('returns 200 for valid request', function () {
    $response = $this->getJson('/api/users');
    $response->assertStatus(200);
})->skip('TODO: implement');
```

## Exceptions

```php
it('throws exception for invalid id', function () {
    UserService::getById(999);
})->throws(ModelNotFoundException::class);

it('throws exception with message', function () {
    throw new Exception('Error message');
})->throws(Exception::class, 'Error message');
```

## Time Warping

```php
it('checks expiration', function () {
    $this->travelTo(now()->subDays(5));

    $user = User::factory()->create();
    expect($user->isExpired())->toBeTrue();

    $this->travelBack();
});

it('checks trial period', function () {
    $user = User::factory()->create();

    $this->travelTo(now()->addDays(14));
    expect($user->isTrialExpired())->toBeTrue();
});
```

## Mocking

### Mock Facade

```php
it('mocks storage', function () {
    Storage::fake('avatars');

    $file = UploadedFile::fake()->image('avatar.jpg');
    $this->postJson('/api/avatar', ['avatar' => $file]);

    Storage::disk('avatars')->assertExists('avatars/' . $file->hashName());
});
```

### Mock HTTP

```php
it('mocks external api', function () {
    Http::fake([
        'api.example.com/*' => Http::response(['data' => 'test'], 200),
    ]);

    $response = $this->getJson('/api/fetch');

    $response->assertJson(['data' => 'test']);
});
```

### Mock Jobs

```php
it('dispatches job', function () {
    Queue::fake();
    Queue::assertNothingPushed();

    $this->postJson('/api/users', $data);

    Queue::assertPushed(SendEmailJob::class);
});
```

### Mock Events

```php
it('dispatches event', function () {
    Event::fake([UserCreated::class]);

    $this->postJson('/api/users', $data);

    Event::assertDispatched(UserCreated::class);
});
```

## Tests d'API

### CRUD Complet

```php
use App\Models\User;
use function Pest\Laravel\{getJson, postJson, putJson, deleteJson};

// GET
it('lists users', function () {
    User::factory()->count(3)->create();

    getJson('/api/users')
        ->assertStatus(200)
        ->assertJsonCount(3, 'data');
});

// POST
it('creates user', function () {
    postJson('/api/users', [
        'name' => 'John',
        'email' => 'john@example.com',
    ])->assertStatus(201);
});

// PUT
it('updates user', function () {
    $user = User::factory()->create();

    putJson("/api/users/{$user->id}", ['name' => 'Jane'])
        ->assertStatus(200);
});

// DELETE
it('deletes user', function () {
    $user = User::factory()->create();

    deleteJson("/api/users/{$user->id}")
        ->assertStatus(204);
});
```

### Assertions JSON

```php
use Illuminate\Testing\Fluent\AssertableJson;

it('asserts json structure', function () {
    $user = User::factory()->create();

    getJson("/api/users/{$user->id}")
        ->assertStatus(200)
        ->assertJson(fn (AssertableJson $json) => $json
            ->where('id', $user->id)
            ->where('name', $user->name)
            ->missing('password')
            ->etc()
        );
});

it('asserts json collection', function () {
    User::factory()->count(2)->create();

    getJson('/api/users')
        ->assertJson(fn (AssertableJson $json) => $json
            ->has('data', 2, fn (AssertableJson $item) => $item
                ->has('id')
                ->has('name')
                ->has('email')
                ->missing('password')
            )
            ->has('meta')
            ->has('links')
        );
});
```

## Authentification

### Acting As

```php
it('accesses protected route', function () {
    $user = User::factory()->create();

    actingAs($user)
        ->getJson('/api/user')
        ->assertStatus(200);
});
```

### Sanctum Token

```php
it('accesses with sanctum token', function () {
    $user = User::factory()->create();
    $token = $user->createToken('test')->plainTextToken;

    $this->withToken($token)
        ->getJson('/api/user')
        ->assertStatus(200);
});
```

## Plugins

### Arch (tests d'architecture)

```bash
composer require pestphp/pest-plugin-arch --dev
```

```php
use Pest\Arch\Objects\ArchObject;

it('forbidden controllers in models folder')
    ->expect('App\Models')
    ->not->toUse('App\Http\Controllers');

it('controllers extend base controller')
    ->expect('App\Http\Controllers')
    ->each->toExtend(BaseController::class);
```

### Laravel (par défaut)

```php
use function Pest\Laravel\{get, post, actingAs};

it('can access home', function () {
    get('/')->assertStatus(200);
});
```

## Lifecycle Hooks Globaux

```php
// tests/Pest.php

uses(Tests\TestCase::class)
    ->beforeEach(function () {
        // Global pour tous les tests
    })
    ->afterEach(function () {
        // Global pour tous les tests
    })
    ->in('Feature');

uses()->group('integration')->in('Feature/Integration');
```

## Tests Parallèles

```bash
composer require brianium/paratest
```

```bash
pest --parallel
```

## Configuration

```php
// pest.php

return [
    'parallel' => [
        'process' => 4,
    ],
    'coverage' => [
        'include' => [
            'app',
        ],
    ],
];
```
