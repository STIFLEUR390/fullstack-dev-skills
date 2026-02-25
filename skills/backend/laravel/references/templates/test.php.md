# Pest Test Template

Tests Pest pour les fonctionnalités Laravel.

## Feature Test

```php
<?php

use App\Models\User;
use App\Models\Order;
use App\Actions\CreateOrderAction;
use Illuminate\Http\UploadedFile;
use function Pest\Laravel\{actingAs, get, post, put, delete};

beforeEach(function () {
    $this->user = User::factory()->create();
});

test('user can view orders list', function () {
    // Crée des ordres
    Order::factory()->count(3)->for($this->user)->create();

    // Agit comme l'utilisateur
    $response = actingAs($this->user)
        ->get(route('api.orders.index'));

    // Assertions
    $response->assertOk()
        ->assertJsonCount(3, 'data')
        ->assertJsonStructure([
            'data' => [
                '*' => ['id', 'total', 'status', 'created_at']
            ],
            'meta',
            'links'
        ]);
});

test('user can create an order', function () {
    $data = [
        'items' => [
            ['product_id' => 1, 'quantity' => 2],
            ['product_id' => 2, 'quantity' => 1],
        ],
    ];

    $response = actingAs($this->user)
        ->post(route('api.orders.store'), $data);

    $response->assertCreated()
        ->assertJson([
            'data' => [
                'user_id' => $this->user->id,
                'status' => 'pending',
            ]
        ]);

    $this->assertDatabaseHas('orders', [
        'user_id' => $this->user->id,
    ]);
});

test('guest cannot access orders', function () {
    $response = get(route('api.orders.index'));

    $response->assertUnauthorized();
});

test('validation fails on invalid data', function () {
    $response = actingAs($this->user)
        ->post(route('api.orders.store'), [
            'items' => 'invalid', // Doit être un array
        ]);

    $response->assertUnprocessable()
        ->assertJsonValidationErrors(['items']);
});
```

## Unit Test

```php
<?php

use App\Models\Order;
use App\Actions\CalculateTotalAction;
use App\Enums\OrderStatus;

test('calculates order total correctly', function () {
    $order = Order::factory()->create();

    $order->items()->createMany([
        ['product_id' => 1, 'price' => 10, 'quantity' => 2], // 20
        ['product_id' => 2, 'price' => 5, 'quantity' => 3],  // 15
    ]);

    $total = app(CalculateTotalAction::class)->execute($order);

    expect($total)->toBe(35.0);
});

test('order status can be checked', function () {
    $order = Order::factory()->create([
        'status' => OrderStatus::PENDING,
    ]);

    expect($order->canBePaid())->toBeTrue()
        ->and($order->status)->toBe(OrderStatus::PENDING);
});
```

## Test avec Factories

```php
<?php

use App\Models\User;
use App\Models\Product;

test('creates user with profile', function () {
    $user = User::factory()
        ->withProfile()
        ->create();

    expect($user->profile)->not->toBeNull()
        ->and($user->profile->bio)->not->toBeEmpty();
});

test('creates products with variants', function () {
    $products = Product::factory()
        ->count(3)
        ->hasVariants(2)
        ->create();

    foreach ($products as $product) {
        expect($product->variants)->toHaveCount(2);
    }
});
```

## Test avec Mocking

```php
<?php

use App\Services\PaymentGateway;
use App\Jobs\ProcessPaymentJob;
use Illuminate\Support\Facades\Queue;

test('payment job processes payment', function () {
    // Mock le service externe
    $this->mock(PaymentGateway::class, function ($mock) {
        $mock->shouldReceive('charge')
            ->once()
            ->with(100, ['token' => 'tok_test'])
            ->andReturn(['status' => 'success']);
    });

    $job = new ProcessPaymentJob($order, ['token' => 'tok_test']);
    $job->handle();
});

test('job is queued', function () {
    Queue::fake();

    ProcessPaymentJob::dispatch($order);

    Queue::assertPushed(ProcessPaymentJob::class, function ($job) {
        return $job->order->id === $order->id;
    });
});
```

## Test d'Authorization

```php
<?php

use App\Models\User;
use App\Policies\OrderPolicy;

test('admin can update any order', function () {
    $admin = User::factory()->admin()->create();
    $order = Order::factory()->create();

    expect($admin->can('update', $order))->toBeTrue();
});

test('user cannot update other user order', function () {
    $user = User::factory()->create();
    $otherUser = User::factory()->create();
    $order = Order::factory()->for($otherUser)->create();

    expect($user->can('update', $order))->toBeFalse();
});
```

## Test de Validation

```php
<?php

use App\Http\Requests\StoreOrderRequest;

test('store order request validation', function () {
    $request = new StoreOrderRequest();

    // Valide les règles
    expect($request->rules())->toBe([
        'items' => ['required', 'array', 'min:1'],
        'items.*.product_id' => ['required', 'exists:products,id'],
        'items.*.quantity' => ['required', 'integer', 'min:1'],
    ]);
});
```

## Test Dataset

```php
<?php

test('order status transitions', function ($from, $to, $expected) {
    $order = Order::factory()->create(['status' => $from]);

    $result = $order->canTransitionTo($to);

    expect($result)->toBe($expected);
})->with([
    ['pending', 'paid', true],
    ['pending', 'cancelled', true],
    ['paid', 'cancelled', true],
    ['delivered', 'cancelled', false],
    ['cancelled', 'paid', false],
]);
```

## Test API Endpoints

```php
<?php

test('api returns paginated orders', function () {
    Order::factory()->count(25)->create();

    $response = getJson(route('api.orders.index', ['per_page' => 10]));

    $response->assertOk()
        ->assertJsonPath('meta.total', 25)
        ->assertJsonPath('meta.per_page', 10)
        ->assertJsonPath('meta.last_page', 3);
});

test('api includes relations when requested', function () {
    $order = Order::factory()
        ->with('items')
        ->create();

    $response = getJson(route('api.orders.show', [
        'order' => $order,
        'include' => 'items,user',
    ]));

    $response->assertOk()
        ->assertJsonPath('data.items', fn ($items) => count($items) > 0)
        ->assertJsonPath('data.user', fn ($user) => $user !== null);
});
```

## Test avec Storage Fake

```php
<?php

use Illuminate\Support\Facades\Storage;

test('uploads product image', function () {
    Storage::fake('public');

    $file = UploadedFile::fake()->image('product.jpg');

    $response = actingAs($this->user)
        ->post(route('api.products.store'), [
            'image' => $file,
        ]);

    $response->assertCreated();

    Storage::disk('public')->assertExists('products/' . $file->hashName());
});
```

## Test avec Mail Fake

```php
<?php

use Illuminate\Support\Facades\Mail;
use App\Mail\OrderConfirmationMail;

test('sends confirmation email', function () {
    Mail::fake();

    $order = Order::factory()->create();

    event(new OrderCreated($order));

    Mail::assertSent(OrderConfirmationMail::class, function ($mail) use ($order) {
        return $mail->order->id === $order->id
            && $mail->hasTo($order->user->email);
    });
});
```

## Points Clés

1. **actingAs()** : Authentifie un utilisateur
2. **assertOk(), assertCreated(), etc.** : Assertions de statut HTTP
3. **assertJson(), assertJsonPath()** : Assertions JSON
4. **expect()** : Assertions modernes avec Pest
5. **beforeEach()** : Setup avant chaque test
6. **Factories** : Création de données de test
7. **Mock/Fake** : Isolation des dépendances externes
