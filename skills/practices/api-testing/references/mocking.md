# Mocking dans les Tests

Guide complet du mocking pour les tests d'API Laravel.

## Concepts

### Pourquoi mocker?

- **Isolation** : tester uniquement ce qu'on veut
- **Vitesse** : pas d'appels externes
- **Fiabilité** : pas de dépendances externes
- **Contrôle** : simuler tous les scénarios

### Quoi mocker?

- **APIs externes** : HTTP calls
- **Services** : Email, SMS, Notifications
- **Jobs** : Queue jobs
- **Events** : Event listeners
- **Date/Time** : pour les tests temporels
- **Storage** : fichiers

## HTTP Mocking

### Fake simple

```php
use Illuminate\Support\Facades\Http;

it('mocks http request', function () {
    Http::fake([
        'api.example.com/*' => Http::response(['data' => 'test'], 200),
    ]);

    $response = $this->getJson('/api/fetch-external');

    $response->assertJson(['data' => 'test']);
});
```

### Fake avec callback

```php
it('mocks http with callback', function () {
    Http::fake(function ($request) {
        return Http::response(['status' => 'ok'], 200);
    });

    $this->getJson('/api/fetch')
        ->assertJson(['status' => 'ok']);
});
```

### Sequence de réponses

```php
it('mocks sequence of responses', function () {
    Http::sequence()
        ->push(['status' => 'pending'], 200)
        ->push(['status' => 'processing'], 200)
        ->push(['status' => 'completed'], 200);

    $this->getJson('/api/check-status')
        ->assertJson(['status' => 'pending']);

    $this->getJson('/api/check-status')
        ->assertJson(['status' => 'processing']);

    $this->getJson('/api/check-status')
        ->assertJson(['status' => 'completed']);
});
```

### Stub URL

```php
it('stubs specific url', function () {
    Http::stubUrl('https://api.example.com/users', Http::response([
        ['id' => 1, 'name' => 'John'],
    ], 200));

    $response = Http::get('https://api.example.com/users');

    expect($response->json())->toBe([
        ['id' => 1, 'name' => 'John'],
    ]);
});
```

### Response avec body

```php
it('mocks response with body', function () {
    Http::fake([
        'api.example.com/*' => Http::response(
            body: '{"message": "success"}',
            status: 200,
            headers: ['Content-Type' => 'application/json']
        ),
    ]);

    $response = $this->getJson('/api/fetch');
});
```

### Error responses

```php
it('mocks error response', function () {
    Http::fake([
        'api.example.com/*' => Http::response([
            'error' => 'Not found',
        ], 404),
    ]);

    $response = $this->getJson('/api/fetch');
    $response->assertStatus(404);
});
```

### Exception

```php
it('mocks http exception', function () {
    Http::fake([
        'api.example.com/*' => Http::throws(new ConnectionException('Connection failed')),
    ]);

    $this->getJson('/api/fetch')
        ->assertStatus(500)
        ->assertJson(['error' => 'Connection failed']);
});
```

### Vérifier les appels

```php
it('verifies http call was made', function () {
    Http::fake();

    $this->getJson('/api/fetch-external');

    Http::assertSent(function ($request) {
        return $request->url() === 'https://api.example.com/data' &&
               $request->method() === 'GET';
    });
});

it('verifies http call count', function () {
    Http::fake();

    $this->getJson('/api/fetch-multiple');

    Http::assertSentCount(3);
});

it('verifies http not sent', function () {
    Http::fake();

    $this->getJson('/api/cached');

    Http::assertNothingSent();
});
```

## Queue Mocking

### Fake

```php
use Illuminate\Support\Facades\Queue;

it('dispatches job', function () {
    Queue::fake();

    $this->postJson('/api/users', $data);

    Queue::assertPushed(SendEmailJob::class);
});
```

### Asserts

```php
it('asserts job pushed', function () {
    Queue::fake();

    SendEmailJob::dispatch($user);

    Queue::assertPushed(SendEmailJob::class);
});

it('asserts job pushed with data', function () {
    Queue::fake();

    $user = User::factory()->create();

    SendEmailJob::dispatch($user);

    Queue::assertPushed(SendEmailJob::class, function ($job) use ($user) {
        return $job->user->id === $user->id;
    });
});

it('asserts job not pushed', function () {
    Queue::fake();

    $this->postJson('/api/users', $data);

    Queue::assertNotPushed(AnotherJob::class);
});

it('asserts nothing pushed', function () {
    Queue::fake();

    // Action qui ne dispatche rien

    Queue::assertNothingPushed();
});
```

### Avec Queue::except

```php
it('executes job synchronously in test', function () {
    Queue::fake()->except(SendEmailJob::class);

    SendEmailJob::dispatch($user);

    // Job a été exécuté réellement
    Mail::assertSent(WelcomeEmail::class);
});
```

### Chain de Jobs

```php
it('asserts job chain', function () {
    Queue::fake();

    Job1::withChain([
        new Job2(),
        new Job3(),
    ])->dispatch();

    Queue::assertPushedWithChain(Job1::class, [Job2::class, Job3::class]);
});
```

### Batch

```php
it('asserts batch', function () {
    Queue::fake();
    Bus::fake();

    Bus::batch([
        new Job1(),
        new Job2(),
    ])->dispatch();

    Bus::assertBatched(function (Batch $batch) {
        return $batch->jobs->count() === 2;
    });
});
```

## Event Mocking

### Fake

```php
use Illuminate\Support\Facades\Event;

it('dispatches event', function () {
    Event::fake();

    $this->postJson('/api/users', $data);

    Event::assertDispatched(UserCreated::class);
});
```

### Asserts

```php
it('asserts event dispatched', function () {
    Event::fake([UserCreated::class]);

    UserCreated::dispatch($user);

    Event::assertDispatched(UserCreated::class);
});

it('asserts event dispatched with data', function () {
    Event::fake();

    $user = User::factory()->create();

    UserCreated::dispatch($user);

    Event::assertDispatched(UserCreated::class, function ($event) use ($user) {
        return $event->user->id === $user->id;
    });
});

it('asserts event not dispatched', function () {
    Event::fake();

    // Action qui ne dispatche pas

    Event::assertNotDispatched(UserCreated::class);
});

it('asserts nothing dispatched', function () {
    Event::fake();

    // Aucun event

    Event::assertNothingDispatched();
});
```

### Event Listeners

```php
it('asserts listener listening', function () {
    Event::fake();

    Event::assertListening(UserCreated::class, SendWelcomeEmail::class);
});
```

### Except

```php
it('executes event listener in test', function () {
    Event::fake([UserCreated::class]);
    Event::except([SendWelcomeEmail::class]);

    UserCreated::dispatch($user);

    // SendWelcomeEmail a été exécuté
    Mail::assertSent(WelcomeEmail::class);
});
```

## Mail Mocking

### Fake

```php
use Illuminate\Support\Facades\Mail;

it('sends email', function () {
    Mail::fake();

    $user = User::factory()->create();

    $user->sendEmailVerificationNotification();

    Mail::assertSent(VerificationEmail::class);
});
```

### Asserts

```php
it('asserts email sent', function () {
    Mail::fake();

    Mail::to($user)->send(new WelcomeEmail());

    Mail::assertSent(WelcomeEmail::class);
});

it('asserts email sent to user', function () {
    Mail::fake();

    Mail::to($user)->send(new WelcomeEmail());

    Mail::assertSent(WelcomeEmail::class, function ($mail) use ($user) {
        return $mail->hasTo($user->email);
    });
});

it('asserts email not sent', function () {
    Mail::fake();

    // Action qui n'envoie pas d'email

    Mail::assertNotSent(WelcomeEmail::class);
});

it('asserts no emails sent', function () {
    Mail::fake();

    // Aucun email envoyé

    Mail::assertNothingSent();
});

it('asserts email sent times', function () {
    Mail::fake();

    for ($i = 0; $i < 3; $i++) {
        Mail::to($user)->send(new WelcomeEmail());
    }

    Mail::assertSent(WelcomeEmail::class, 3);
});
```

### Mail content

```php
it('asserts mail subject', function () {
    Mail::fake();

    Mail::to($user)->send(new WelcomeEmail());

    Mail::assertSent(WelcomeEmail::class, function ($mail) {
        return $mail->subject === 'Welcome to our app!';
    });
});

it('asserts mail has attachment', function () {
    Mail::fake();

    Mail::to($user)->send(new InvoiceEmail());

    Mail::assertSent(InvoiceEmail::class, function ($mail) {
        return $mail->hasAttachment('invoice.pdf');
    });
});
```

## Notification Mocking

### Fake

```php
use Illuminate\Support\Facades\Notification;

it('sends notification', function () {
    Notification::fake();

    $user->notify(new WelcomeNotification());

    Notification::assertSentTo($user, WelcomeNotification::class);
});
```

### Asserts

```php
it('asserts notification sent', function () {
    Notification::fake();

    $user->notify(new WelcomeNotification());

    Notification::assertSentTo($user, WelcomeNotification::class);
});

it('asserts notification sent to multiple users', function () {
    Notification::fake();

    Notification::send($users, new WelcomeNotification());

    foreach ($users as $user) {
        Notification::assertSentTo($user, WelcomeNotification::class);
    }
});

it('asserts notification not sent', function () {
    Notification::fake();

    // Action qui ne notifie pas

    Notification::assertNothingSent();
});

it('asserts notification count', function () {
    Notification::fake();

    $user->notify(new WelcomeNotification());

    Notification::assertCount(1);
});
```

### Notification channels

```php
it('asserts notification sent via mail', function () {
    Notification::fake();

    $user->notify(new WelcomeNotification());

    Notification::assertSentTo(
        $user,
        WelcomeNotification::class,
        function ($notification, $channels) {
            return in_array('mail', $channels);
        }
    );
});
```

## Storage Mocking

### Fake

```php
use Illuminate\Support\Facades\Storage;

it('uploads file', function () {
    Storage::fake('avatars');

    $file = UploadedFile::fake()->image('avatar.jpg');

    $this->postJson('/api/avatar', ['avatar' => $file]);

    Storage::disk('avatars')->assertExists('avatars/' . $file->hashName());
});
```

### Asserts

```php
it('asserts file exists', function () {
    Storage::fake('local');

    Storage::disk('local')->put('test.txt', 'content');

    Storage::disk('local')->assertExists('test.txt');
});

it('asserts file missing', function () {
    Storage::fake('local');

    Storage::disk('local')->assertMissing('test.txt');
});

it('asserts file content', function () {
    Storage::fake('local');

    Storage::disk('local')->put('test.txt', 'Hello World');

    Storage::disk('local')->assertExists('test.txt');
    expect(Storage::disk('local')->get('test.txt'))->toBe('Hello World');
});
```

### Directory asserts

```php
it('asserts directory exists', function () {
    Storage::fake('local');

    Storage::disk('local')->makeDirectory('uploads');

    Storage::disk('local')->assertDirectoryExists('uploads');
});
```

## Partial Mock

### Spy sur Eloquent

```php
it('spies model method', function () {
    $user = User::factory()->create();

    Spy::on($user)
        ->shouldReceive('save')
        ->once()
        ->andReturn(true);

    $user->name = 'Updated';
    $user->save();
});
```

### Mock facade partiel

```php
it('mocks facade partially', function () {
    Cache::partialMock();

    Cache::shouldReceive('get')
        ->once()
        ->with('key')
        ->andReturn('value');

    $value = Cache::get('key');

    expect($value)->toBe('value');
});
```

## Time Mocking

### TravelTo

```php
it('checks expiration in past', function () {
    $this->travelTo(now()->subDays(5));

    $offer = Offer::factory()->create([
        'expires_at' => now()->addDays(7),
    ]);

    expect($offer->isExpired())->toBeFalse();

    $this->travelBack();
});
```

### Travel and back

```php
it('checks time passage', function () {
    $user = User::factory()->create();

    $this->travel(1)->hour();

    expect($user->created_at)->diffInHours(now())->toBe(1);

    $this->travelBack();
});
```

### Multiple time travels

```php
it('checks multiple times', function () {
    $task = Task::factory()->create();

    $this->travelTo($task->due_date);
    expect($task->isDue())->toBeTrue();

    $this->travelTo($task->due_date->addDay());
    expect($task->isOverdue())->toBeTrue();

    $this->travelBack();
});
```

## Database Transaction Mocking

### Fake DB

```php
it('fakes database queries', function () {
    DB::shouldReceive('select')
        ->once()
        ->with('select * from users where id = ?', [1])
        ->andReturn([['id' => 1, 'name' => 'John']]);

    $user = User::find(1);

    expect($user->name)->toBe('John');
});
```

## Service Container Mocking

### Instance

```php
it('mocks service', function () {
    $this->instance(
        PaymentService::class,
        Mockery::mock(PaymentService::class, function ($mock) {
            $mock->shouldReceive('charge')
                ->once()
                ->with(100)
                ->andReturn(true);
        })
    );

    $result = app(PaymentService::class)->charge(100);

    expect($result)->toBeTrue();
});
```

### Mock

```php
it('mocks service with mock', function () {
    $mock = Mockery::mock(PaymentService::class);
    $mock->shouldReceive('charge')
        ->once()
        ->with(100)
        ->andReturn(true);

    $this->app->instance(PaymentService::class, $mock);

    $service = app(PaymentService::class);
    $result = $service->charge(100);

    expect($result)->toBeTrue();
});
```

## Spy

### Spy sur classe

```php
it('spies on method calls', function () {
    $spy = Spy::on(new PaymentService());

    $spy->charge(100);

    $spy->shouldHaveReceived('charge')->once()->with(100);
});
```

## Custom Assertions

### Créer ses propres assertions

```php
// tests/Helpers/CustomAssertions.php

function assertJsonPath($response, $path, $value)
{
    $actual = $response->json($path);
    PHPUnit::assertEquals($value, $actual);
}

// Utilisation
it('checks custom assertion', function () {
    $response = $this->getJson('/api/users');

    assertJsonPath($response, 'meta.total', 10);
});
```

## Best Practices

1. **Isoler** : mocker uniquement ce qui est nécessaire
2. **Pas de over-mocking** : trop de mocks = tests fragiles
3. **Tester le contrat** : vérifier les appels, pas l'implémentation
4. **Mock externe** : toujours mocker les APIs externes
5. **Tests d'intégration** : avoir quelques tests sans mock pour valider le flux réel
