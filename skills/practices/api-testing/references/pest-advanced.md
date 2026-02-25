# Pest Avancé

Fonctionnalités avancées de Pest pour les tests d'API complexes.

## Tests Paramétrés Avancés

### Datasets avec clés nommées

```php
it('validates user data', function ($field, $value, $isValid) {
    $response = $this->postJson('/api/users', [$field => $value]);

    if ($isValid) {
        $response->assertStatus(201);
    } else {
        $response->assertStatus(422);
    }
})->with([
    'valid email' => ['email', 'john@example.com', true],
    'invalid email' => ['email', 'invalid', false],
    'short password' => ['password', '123', false],
    'valid password' => ['password', 'password123', true],
]);
```

### Datasets imbriqués

```php
it('validates product prices', function ($price, $valid) {
    $response = $this->postJson('/api/products', [
        'name' => 'Product',
        'price' => $price,
    ]);

    if ($valid) {
        $response->assertStatus(201);
    } else {
        $response->assertStatus(422);
    }
})->with([
    'zero' => [0, false],
    'negative' => [-10, false],
    'valid price' => [100, true],
    'decimal' => [99.99, true],
]);
```

### Dataset avec provider

```php
// tests/Datasets/UserData.php

dataset('user_roles', function () {
    return [
        'admin' => ['admin', true],
        'user' => ['user', false],
        'guest' => ['guest', false],
    ];
});

// Dans le test
it('checks permissions', function ($role, $hasAccess) {
    $user = User::factory()->create(['role' => $role]);

    $response = $this->actingAs($user)
        ->getJson('/api/admin/users');

    if ($hasAccess) {
        $response->assertStatus(200);
    } else {
        $response->assertStatus(403);
    }
})->with('user_roles');
```

## Tests de Performance

### Mesurer le temps

```php
it('responds within 100ms', function () {
    $start = microtime(true);

    $this->getJson('/api/users');

    $time = (microtime(true) - $start) * 1000;

    expect($time)->toBeLessThan(100);
});
```

### Nombre de requêtes

```php
it('makes only one database query', function () {
    DB::enableQueryLog();

    $this->getJson('/api/users');

    expect(DB::getQueryLog())->toHaveCount(1);
});
```

### N+1 detection

```php
it('does not have n+1 problem', function () {
    User::factory()->count(10)
        ->has(Post::factory()->count(5))
        ->create();

    DB::enableQueryLog();

    $this->getJson('/api/users-with-posts');

    // Doit être ~11 queries (1 users + 10 posts)
    // Pas de 51 queries (1 + 10*5)
    expect(DB::getQueryLog())->toHaveCount()->toBeLessThan(20);
});
```

## Tests de Régression

### Snapshots

```php
it('matches user json snapshot', function () {
    $user = User::factory()->create();

    $response = $this->getJson("/api/users/{$user->id}");

    $response->assertExactJson(
        json_decode(file_get_contents(__DIR__ . '/snapshots/user.json'), true)
    );
});

// Avec --snapshot-update
it('matches snapshot', function () {
    $user = User::factory()->create();

    $this->getJson("/api/users/{$user->id}")
        ->assertSnapshot();
})->withSnapshot();
```

## Tests d'Intégration

### Full flow

```php
it('completes order flow', function () {
    // Créer utilisateur
    $user = User::factory()->create();
    $token = $user->createToken('test')->plainTextToken;

    // Créer panier
    $cartResponse = $this->withToken($token)
        ->postJson('/api/cart/items', [
            'product_id' => 1,
            'quantity' => 2,
        ]);
    $cartResponse->assertStatus(201);

    // Créer commande
    $orderResponse = $this->withToken($token)
        ->postJson('/api/orders');
    $orderResponse->assertStatus(201);
    $orderId = $orderResponse->json('id');

    // Vérifier commande
    $this->withToken($token)
        ->getJson("/api/orders/{$orderId}")
        ->assertStatus(201)
        ->assertJson([
            'status' => 'pending',
            'total' => 200,
        ]);
});
```

### Workflow multi-étapes

```php
it('processes payment in multiple steps', function () {
    $user = User::factory()->create();
    $order = Order::factory()->for($user)->create();

    // Step 1: Initier paiement
    $initResponse = $this->actingAs($user)
        ->postJson("/api/orders/{$order->id}/payment/initiate");
    $initResponse->assertStatus(200);
    $paymentId = $initResponse->json('payment_id');

    // Step 2: Confirmer paiement
    $confirmResponse = $this->actingAs($user)
        ->postJson("/api/payments/{$paymentId}/confirm");
    $confirmResponse->assertStatus(200);

    // Step 3: Vérifier statut
    $this->actingAs($user)
        ->getJson("/api/orders/{$order->id}")
        ->assertJsonPath('payment_status', 'paid');
});
```

## Tests Concurrents

### Race conditions

```php
it('handles concurrent requests', function () {
    $user = User::factory()->create();
    $product = Product::factory()->create(['stock' => 1]);

    // Simuler 10 requêtes simultanées
    $responses = [];
    for ($i = 0; $i < 10; $i++) {
        $responses[] = $this->actingAs($user)
            ->postJson('/api/orders', [
                'product_id' => $product->id,
            ]);
    }

    // Une seule doit réussir
    $successCount = collect($responses)
        ->filter(fn ($r) => $r->status() === 201)
        ->count();

    expect($successCount)->toBe(1);
});
```

## Tests de Sécurité

### XSS

```php
it('sanitizes xss input', function () {
    $xss = '<script>alert("xss")</script>';

    $this->postJson('/api/users', [
        'name' => $xss,
        'email' => 'test@example.com',
    ])->assertStatus(201);

    $this->assertDatabaseHas('users', [
        'name' => e($xss),  // Escapé
    ]);
});
```

### SQL Injection

```php
it('prevents sql injection', function () {
    $email = "'; DROP TABLE users; --";

    $response = $this->postJson('/api/users', [
        'name' => 'John',
        'email' => $email,
    ]);

    // Ne doit pas planter
    $response->assertStatus(422);  // Validation email
});
```

### CSRF

```php
it('requires csrf token for web routes', function () {
    $response = $this->post('/web/users', [
        'name' => 'John',
        'email' => 'john@example.com',
    ]);

    $response->assertStatus(419);  // CSRF token mismatch
});
```

## Tests de Rate Limiting

```php
it('rate limits requests', function () {
    $user = User::factory()->create();

    // 5 requêtes OK
    for ($i = 0; $i < 5; $i++) {
        $this->actingAs($user)
            ->getJson('/api/expensive')
            ->assertStatus(200);
    }

    // 6ème = 429
    $this->actingAs($user)
        ->getJson('/api/expensive')
        ->assertStatus(429);
});
```

## Tests de Fichiers

### Upload

```php
it('uploads file', function () {
    Storage::fake('avatars');

    $file = UploadedFile::fake()->image('avatar.jpg', 200, 200);

    $this->postJson('/api/avatar', ['avatar' => $file])
        ->assertStatus(200);

    Storage::disk('avatars')->assertExists('avatars/' . $file->hashName());
});

it('validates file size', function () {
    Storage::fake('avatars');

    $file = UploadedFile::fake()
        ->image('large.jpg', 2000, 2000)
        ->size(5000);  // 5MB

    $this->postJson('/api/avatar', ['avatar' => $file])
        ->assertStatus(422)
        ->assertJsonValidationErrors(['avatar']);
});
```

### Types MIME

```php
it('validates file type', function () {
    Storage::fake('documents');

    $file = UploadedFile::fake()->create('document.exe', 1000);

    $this->postJson('/api/documents', ['file' => $file])
        ->assertStatus(422);
});
```

## Tests de Paginage

### Pagination standard

```php
it('paginates results', function () {
    User::factory()->count(25)->create();

    $this->getJson('/api/users?per_page=10')
        ->assertStatus(200)
        ->assertJsonCount(10, 'data')
        ->assertJsonPath('meta.total', 25)
        ->assertJsonPath('meta.per_page', 10)
        ->assertJsonPath('meta.current_page', 1)
        ->assertJsonPath('meta.last_page', 3);
});
```

### Cursor pagination

```php
it('cursor paginates results', function () {
    User::factory()->count(20)->create();

    $response = $this->getJson('/api/users?cursor');

    $response->assertStatus(200)
        ->assertJsonCount(15, 'data')
        ->assertJsonPath('meta.next_cursor', fn ($cursor) => $cursor !== null);

    $nextCursor = $response->json('meta.next_cursor');

    $this->getJson("/api/users?cursor={$nextCursor}")
        ->assertJsonCount(5, 'data');  // Les 5 restants
});
```

## Tests de Recherche

### Recherche simple

```php
it('searches users by name', function () {
    User::factory()->create(['name' => 'John Doe']);
    User::factory()->create(['name' => 'Jane Smith']);

    $this->getJson('/api/users?search=John')
        ->assertJsonCount(1, 'data')
        ->assertJsonPath('data.0.name', 'John Doe');
});
```

### Filtres

```php
it('filters users by role', function () {
    User::factory()->admin()->count(3)->create();
    User::factory()->count(2)->create();

    $this->getJson('/api/users?filter[role]=admin')
        ->assertJsonCount(3, 'data');
});
```

### Tri

```php
it('sorts users by name', function () {
    User::factory()->create(['name' => 'Zoe']);
    User::factory()->create(['name' => 'Alice']);

    $this->getJson('/api/users?sort=name')
        ->assertJsonPath('data.0.name', 'Alice')
        ->assertJsonPath('data.1.name', 'Zoe');

    $this->getJson('/api/users?sort=-name')
        ->assertJsonPath('data.0.name', 'Zoe')
        ->assertJsonPath('data.1.name', 'Alice');
});
```

## Tests de Validation

### Règles personnalisées

```php
it('validates custom rule', function () {
    $response = $this->postJson('/api/users', [
        'username' => 'invalid username!',
    ]);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['username']);
});
```

### Validation conditionnelle

```php
it('validates differently based on user type', function () {
    $admin = User::factory()->admin()->create();
    $user = User::factory()->create();

    // Admin peut créer sans email
    $this->actingAs($admin)
        ->postJson('/api/users', ['name' => 'John'])
        ->assertStatus(201);

    // User normal doit avoir email
    $this->actingAs($user)
        ->postJson('/api/users', ['name' => 'John'])
        ->assertStatus(422)
        ->assertJsonValidationErrors(['email']);
});
```

## Tests API Versioning

### Versioning par URL

```php
it('supports v1 api', function () {
    $this->getJson('/api/v1/users')
        ->assertStatus(200)
        ->assertJsonStructure(['data' => ['*' => ['id', 'name']]]);
});

it('supports v2 api with extra fields', function () {
    $this->getJson('/api/v2/users')
        ->assertStatus(200)
        ->assertJsonStructure(['data' => ['*' => ['id', 'name', 'avatar']]]);
});
```

### Versioning par Header

```php
it('version by header', function () {
    $this->withHeader('Accept', 'application/vnd.api.v2+json')
        ->getJson('/api/users')
        ->assertStatus(200)
        ->assertJsonStructure(['data' => ['*' => ['id', 'name', 'avatar']]]);
});
```

## Tests GraphQL (si utilisé)

```php
it('queries users', function () {
    $user = User::factory()->create();

    $this->postJson('/graphql', [
        'query' => '
            {
                users(id: ' . $user->id . ') {
                    id
                    name
                    email
                }
            }
        '
    ])->assertStatus(200)
        ->assertJson([
            'data' => [
                'users' => [
                    ['id' => (string) $user->id, 'name' => $user->name]
                ]
            ]
        ]);
});
```

## Tests Webhooks

### Webhook entrant

```php
it('processes webhook', function () {
    $payload = [
        'event' => 'order.created',
        'data' => ['id' => 123, 'total' => 100],
    ];

    $this->postJson('/webhooks/stripe', $payload)
        ->assertStatus(200);

    $this->assertDatabaseHas('orders', ['id' => 123, 'total' => 100]);
});

it('verifies webhook signature', function () {
    $payload = ['event' => 'order.created'];
    $signature = 'invalid_signature';

    $this->postJson('/webhooks/stripe', $payload, [
        'Stripe-Signature' => $signature,
    ])->assertStatus(401);
});
```

## Tests de Background Jobs

### Job dispatché

```php
it('dispatches job', function () {
    Queue::fake();

    $this->postJson('/api/users', [
        'name' => 'John',
        'email' => 'john@example.com',
    ]);

    Queue::assertPushed(SendWelcomeEmail::class);
});

it('processes job synchronously in test', function () {
    // Au lieu de Queue::fake()
    Queue::fake()->except(SendWelcomeEmail::class);

    $this->postJson('/api/users', [
        'name' => 'John',
        'email' => 'john@example.com',
    ]);

    // Vérifier email envoyé
    Mail::assertSent(WelcomeEmail::class);
});
```

## Tests de Cache

### Cache hit

```php
it('caches user data', function () {
    $user = User::factory()->create();

    // Premier appel - cache miss
    $this->getJson("/api/users/{$user->id}")
        ->assertStatus(200);

    // Vérifier cache
    Cache::assertHas("user:{$user->id}");

    // Deuxième appel - cache hit
    $this->getJson("/api/users/{$user->id}")
        ->assertStatus(200);
});
```

## Tests avec Données Réelles (Fixtures)

### JSON Fixtures

```php
it('imports products from json', function () {
    $json = file_get_contents(__DIR__ . '/fixtures/products.json');

    $this->postJson('/api/products/import', [
        'data' => json_decode($json, true),
    ])->assertStatus(201);

    $this->assertDatabaseCount('products', 10);
});
```

## Macros Personnalisées

### Créer une macro

```php
// tests/Pest.php
Macro::macro('assertSuccess', function () {
    expect($this->status)->toBe(200);
    return $this;
});

// Utilisation
it('returns success', function () {
    $this->getJson('/api/users')
        ->assertSuccess();
});
```

## Tests Profiling

### Mesurer la mémoire

```php
it('does not leak memory', function () {
    $start = memory_get_usage();

    for ($i = 0; $i < 100; $i++) {
        $this->getJson('/api/users');
    }

    $memory = memory_get_usage() - $start;

    expect($memory)->toBeLessThan(10 * 1024 * 1024);  // < 10MB
});
```
