---
name: api-testing
description: This skill should be used when the user asks to "test API", "write API tests", "Pest tests", "PHPUnit tests", "test REST API", "test authentication", "test Laravel API", "test endpoints", or needs to write automated tests for REST/GraphQL APIs. Covers Pest, PHPUnit, Laravel HTTP tests, authentication testing, JSON assertions, mocking, factories, and testing best practices.
version: 1.0.0
user-invocable: true
category: practices
tags: [api, testing, pest, phpunit, laravel, rest, graphql, tdd, bdd]
related-skills: laravel, testing, php, security
references: references/overview.md, references/pest.md, references/pest-advanced.md, references/phpunit.md, references/authentication.md, references/mocking.md
---

# API Testing

Tests automatisés pour APIs REST/GraphQL avec Pest et PHPUnit.

## Quick Start

Active ce skill pour :
- Écrire des tests d'API Laravel (Pest ou PHPUnit)
- Tester l'authentification (Sanctum, Passport)
- Tester les endpoints REST (GET, POST, PUT, DELETE)
- Mock les dépendances et les APIs externes
- Utiliser les Factories et les States

## When to Use

- Création ou modification de fichiers `tests/Feature/*Test.php`
- Tests d'endpoints API
- Tests d'authentification/autorisation
- Tests de validation
- Mock de services externes
- Tests de contrôle d'accès

## Critical Rules

1. **Isoler les tests** : chaque test doit être indépendant
2. **Utiliser les Factories** pour les données de test
3. **Nettoyer la BD** : `RefreshDatabase` ou migrations
4. **Mock les APIs externes** : jamais de vrais appels HTTP
5. **Tests significatifs** : noms clairs, une seule assertion par test

## Pest - Syntaxe Moderne

### Installation

```bash
composer require pestphp/pest --dev --with-all-dev
php artisan pest:install
```

### Structure d'un Test

```php
// tests/Feature/UserApiTest.php

use App\Models\User;

beforeEach(function () {
    $this->user = User::factory()->create();
});

it('can get user', function () {
    $response = $this->getJson("/api/users/{$this->user->id}");

    $response->assertStatus(200)
        ->assertJson([
            'id' => $this->user->id,
            'name' => $this->user->name,
        ]);
});

it('returns 404 for non-existent user', function () {
    $response = $this->getJson('/api/users/999');

    $response->assertStatus(404);
});
```

### Tests CRUD

```php
use App\Models\User;
use Illuminate\Testing\Fluent\AssertableJson;

// GET - Index
it('can list users', function () {
    User::factory()->count(3)->create();

    $response = $this->getJson('/api/users');

    $response->assertStatus(200)
        ->assertJsonCount(3, 'data')
        ->assertJsonStructure([
            'data' => [
                '*' => ['id', 'name', 'email']
            ],
            'meta',
            'links'
        ]);
});

// GET - Show
it('can show a user', function () {
    $user = User::factory()->create();

    $response = $this->getJson("/api/users/{$user->id}");

    $response->assertStatus(200)
        ->assertJson(fn (AssertableJson $json) => $json
            ->where('id', $user->id)
            ->where('name', $user->name)
            ->where('email', $user->email)
            ->etc()
        );
});

// POST - Store
it('can create a user', function () {
    $data = [
        'name' => 'John Doe',
        'email' => 'john@example.com',
        'password' => 'password123',
    ];

    $response = $this->postJson('/api/users', $data);

    $response->assertStatus(201)
        ->assertJson([
            'name' => 'John Doe',
            'email' => 'john@example.com',
        ]);

    $this->assertDatabaseHas('users', [
        'name' => 'John Doe',
        'email' => 'john@example.com',
    ]);
});

// PUT - Update
it('can update a user', function () {
    $user = User::factory()->create();

    $response = $this->putJson("/api/users/{$user->id}", [
        'name' => 'Updated Name'
    ]);

    $response->assertStatus(200)
        ->assertJson(['name' => 'Updated Name']);

    $this->assertDatabaseHas('users', [
        'id' => $user->id,
        'name' => 'Updated Name',
    ]);
});

// DELETE
it('can delete a user', function () {
    $user = User::factory()->create();

    $response = $this->deleteJson("/api/users/{$user->id}");

    $response->assertStatus(204);

    $this->assertDatabaseMissing('users', [
        'id' => $user->id,
    ]);
});
```

## PHPUnit - Classique

### Structure

```php
// tests/Feature/UserApiTest.php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class UserApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_can_list_users()
    {
        User::factory()->count(3)->create();

        $response = $this->getJson('/api/users');

        $response->assertStatus(200)
            ->assertJsonCount(3, 'data');
    }

    public function test_can_show_user()
    {
        $user = User::factory()->create();

        $response = $this->getJson("/api/users/{$user->id}");

        $response->assertStatus(200)
            ->assertJson([
                'id' => $user->id,
                'name' => $user->name,
            ]);
    }

    public function test_returns_404_for_non_existent_user()
    {
        $response = $this->getJson('/api/users/999');

        $response->assertStatus(404);
    }
}
```

## Authentication Testing

### Sanctum Token Auth

```php
use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('can access protected route with token', function () {
    $user = User::factory()->create();
    $token = $user->createToken('test-token')->plainTextToken;

    $response = $this->withToken($token)
        ->getJson('/api/user');

    $response->assertStatus(200)
        ->assertJson(['id' => $user->id]);
});

it('cannot access protected route without token', function () {
    $response = $this->getJson('/api/user');

    $response->assertStatus(401);
});

// PHPUnit
public function test_protected_route_with_token()
{
    $user = User::factory()->create();
    $token = $user->createToken('test-token')->plainTextToken;

    $response = $this->withToken($token)
        ->getJson('/api/user');

    $response->assertStatus(200);
}
```

### Session Auth

```php
it('can access protected route when authenticated', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->getJson('/api/user');

    $response->assertStatus(200);
});

it('cannot access protected route when guest', function () {
    $response = $this->getJson('/api/user');

    $response->assertStatus(401);
});
```

### Authorization

```php
use App\Models\Post;

it('allows user to update own post', function () {
    $user = User::factory()->create();
    $post = Post::factory()->for($user)->create();

    $response = $this->actingAs($user)
        ->putJson("/api/posts/{$post->id}", [
            'title' => 'Updated'
        ]);

    $response->assertStatus(200);
});

it('forbids user from updating others post', function () {
    $user = User::factory()->create();
    $otherUser = User::factory()->create();
    $post = Post::factory()->for($otherUser)->create();

    $response = $this->actingAs($user)
        ->putJson("/api/posts/{$post->id}", [
            'title' => 'Updated'
        ]);

    $response->assertStatus(403);
});
```

## Validation Testing

```php
it('validates required fields', function () {
    $response = $this->postJson('/api/users', []);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['name', 'email']);
});

it('validates email format', function () {
    $response = $this->postJson('/api/users', [
        'name' => 'John',
        'email' => 'invalid-email',
    ]);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['email']);
});

it('validates unique email', function () {
    User::factory()->create(['email' => 'john@example.com']);

    $response = $this->postJson('/api/users', [
        'name' => 'Jane',
        'email' => 'john@example.com',
    ]);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['email']);
});

// PHPUnit
public function test_validation_requires_fields()
{
    $response = $this->postJson('/api/users', []);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['name', 'email']);
}
```

## JSON Assertions

### Assertions de base

```php
it('asserts json path', function () {
    $response = $this->getJson('/api/users');

    $response->assertJsonPath('data.0.name', 'John');
    $response->assertJsonPath('meta.total', 10);
});

it('asserts json fragment', function () {
    $user = User::factory()->create();

    $response = $this->getJson("/api/users/{$user->id}");

    $response->assertJsonFragment([
        'name' => $user->name,
    ]);
});

it('asserts json structure', function () {
    $response = $this->getJson('/api/users');

    $response->assertJsonStructure([
        'data' => [
            '*' => ['id', 'name', 'email', 'created_at']
        ],
        'meta',
        'links'
    ]);
});
```

### Fluent JSON Assertions

```php
use Illuminate\Testing\Fluent\AssertableJson;

it('asserts json with fluent api', function () {
    $response = $this->getJson('/api/users/1');

    $response->assertJson(fn (AssertableJson $json) => $json
        ->where('id', 1)
        ->where('name', 'John')
        ->where('email', 'john@example.com')
        ->missing('password')
        ->etc()
    );
});

it('asserts json collection', function () {
    $response = $this->getJson('/api/users');

    $response->assertJson(fn (AssertableJson $json) => $json
        ->has('data', 3, fn (AssertableJson $item) => $item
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

## Factories & States

### Factory de base

```php
// Database\Factories/UserFactory.php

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

    // States
    public function admin(): self
    {
        return $this->state(fn (array $attributes) => [
            'role' => 'admin',
        ]);
    }

    public function verified(): self
    {
        return $this->state(fn (array $attributes) => [
            'email_verified_at' => now(),
        ]);
    }
}
```

### Utilisation

```php
use App\Models\User;

it('can list admin users', function () {
    User::factory()->admin()->count(3)->create();

    $response = $this->getJson('/api/users?filter[role]=admin');

    $response->assertJsonCount(3, 'data');
});

it('can create verified user', function () {
    $user = User::factory()->verified()->make();

    expect($user->email_verified_at)->not->toBeNull();
});
```

### Has/HasMany Relations

```php
use App\Models\Post;

it('creates user with posts', function () {
    $user = User::factory()
        ->has(Post::factory()->count(3))
        ->create();

    expect($user->posts)->toHaveCount(3);
});

it('creates post with user', function () {
    $post = Post::factory()
        ->for(User::factory())
        ->create();

    expect($post->user)->not->toBeNull();
});
```

## Mocking

### Mock Facade

```php
use Illuminate\Support\Facades\Http;

it('mocks external http call', function () {
    Http::fake([
        'api.example.com/*' => Http::response(['data' => 'mocked'], 200),
    ]);

    $response = $this->getJson('/api/fetch-external');

    $response->assertJson(['data' => 'mocked']);
});

it('mocks external http call sequence', function () {
    Http::sequence()
        ->push(['status' => 'pending'], 200)
        ->push(['status' => 'completed'], 200);

    // First call
    $response1 = $this->getJson('/api/check-status');
    $response1->assertJson(['status' => 'pending']);

    // Second call
    $response2 = $this->getJson('/api/check-status');
    $response2->assertJson(['status' => 'completed']);
});
```

### Mock Storage

```php
use Illuminate\Support\Facades\Storage;

it('uploads file', function () {
    Storage::fake('avatars');

    $file = UploadedFile::fake()->image('avatar.jpg');

    $response = $this->postJson('/api/avatar', [
        'avatar' => $file,
    ]);

    $response->assertStatus(200);
    Storage::disk('avatars')->assertExists('avatars/' . $file->hashName());
});
```

### Mock Jobs

```php
use App\Jobs\SendEmailJob;
use Illuminate\Support\Facades\Queue;

it('dispatches job', function () {
    Queue::fake();

    $this->postJson('/api/users', [
        'name' => 'John',
        'email' => 'john@example.com',
    ]);

    Queue::assertPushed(SendEmailJob::class);
});

it('dispatches job with correct data', function () {
    Queue::fake();

    $user = User::factory()->create();

    SendEmailJob::dispatch($user);

    Queue::assertPushed(SendEmailJob::class, function ($job) use ($user) {
        return $job->user->id === $user->id;
    });
});
```

### Mock Events

```php
use App\Events\UserCreated;
use Illuminate\Support\Facades\Event;

it('dispatches event', function () {
    Event::fake([UserCreated::class]);

    $this->postJson('/api/users', [
        'name' => 'John',
        'email' => 'john@example.com',
    ]);

    Event::assertDispatched(UserCreated::class);
});
```

## Pagination Testing

```php
it('paginates results', function () {
    User::factory()->count(25)->create();

    $response = $this->getJson('/api/users?per_page=10');

    $response->assertStatus(200)
        ->assertJsonCount(10, 'data')
        ->assertJsonPath('meta.total', 25)
        ->assertJsonPath('meta.per_page', 10)
        ->assertJsonPath('meta.current_page', 1)
        ->assertJsonPath('meta.last_page', 3);
});

it('paginates to second page', function () {
    User::factory()->count(25)->create();

    $response = $this->getJson('/api/users?page=2&per_page=10');

    $response->assertStatus(200)
        ->assertJsonCount(10, 'data')
        ->assertJsonPath('meta.current_page', 2);
});
```

## Filtering & Sorting

```php
it('filters users by role', function () {
    User::factory()->admin()->count(3)->create();
    User::factory()->count(2)->create();

    $response = $this->getJson('/api/users?filter[role]=admin');

    $response->assertJsonCount(3, 'data');
});

it('sorts users by name', function () {
    User::factory()->create(['name' => 'Zoe']);
    User::factory()->create(['name' => 'Alice']);

    $response = $this->getJson('/api/users?sort=name');

    $response->assertJsonPath('data.0.name', 'Alice')
        ->assertJsonPath('data.1.name', 'Zoe');
});
```

## API Resources Testing

```php
use App\Http\Resources\UserResource;

it('returns user resource', function () {
    $user = User::factory()->create();

    $resource = new UserResource($user);
    $response = $resource->toResponse(request());

    $response->assertJson([
        'id' => $user->id,
        'name' => $user->name,
        'email' => $user->email,
    ]);

    // Vérifier que password n'est pas inclus
    $response->assertJsonMissing(['password']);
});

it('returns user collection resource', function () {
    $users = User::factory()->count(3)->create();

    $resource = UserResource::collection($users);
    $response = $resource->toResponse(request());

    $response->assertJsonCount(3, 'data');
});
```

## Datasets

```php
use PHPUnit\Framework\Attributes\DataProvider;

// Pest
it('validates email formats', function ($email, $isValid) {
    $response = $this->postJson('/api/users', [
        'name' => 'John',
        'email' => $email,
    ]);

    if ($isValid) {
        $response->assertStatus(201);
    } else {
        $response->assertStatus(422)
            ->assertJsonValidationErrors(['email']);
    }
})->with([
    ['john@example.com', true],
    ['invalid-email', false],
    ['john@', false],
    ['@example.com', false],
]);

// PHPUnit
public static function emailProvider(): array
{
    return [
        ['john@example.com', true],
        ['invalid-email', false],
        ['john@', false],
        ['@example.com', false],
    ];
}

#[DataProvider('emailProvider')]
public function test_email_validation($email, $isValid)
{
    $response = $this->postJson('/api/users', [
        'name' => 'John',
        'email' => $email,
    ]);

    if ($isValid) {
        $response->assertStatus(201);
    } else {
        $response->assertStatus(422);
    }
}
```

## Hooks

### Pest

```php
beforeAll(function () {
    // Une fois avant tous les tests
});

beforeEach(function () {
    // Avant chaque test
});

afterEach(function () {
    // Après chaque test
});

afterAll(function () {
    // Une fois après tous les tests
});
```

### PHPUnit

```php
protected function setUp(): void
{
    parent::setUp();

    // Avant chaque test
}

protected function tearDown(): void
{
    // Après chaque test

    parent::tearDown();
}

public static function setUpBeforeClass(): void
{
    // Une fois avant tous les tests
}

public static function tearDownAfterClass(): void
{
    // Une fois après tous les tests
}
```

## Référence

| Concept | Référence |
|---------|-----------|
| Vue d'ensemble | [overview.md](references/overview.md) |
| Pest moderne | [pest.md](references/pest.md) |
| Pest avancé | [pest-advanced.md](references/pest-advanced.md) |
| PHPUnit classique | [phpunit.md](references/phpunit.md) |
| Authentification | [authentication.md](references/authentication.md) |
| Mocking | [mocking.md](references/mocking.md) |
