# PHPUnit pour APIs

Guide de PHPUnit pour tester les APIs Laravel.

## Installation

```bash
composer require phpunit/phpunit --dev
```

## Structure de Test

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
}
```

## Assertions de Base

### Status

```php
public function test_returns_ok()
{
    $response = $this->getJson('/api/users');
    $response->assertOk();  // 200
}

public function test_returns_created()
{
    $response = $this->postJson('/api/users', $data);
    $response->assertCreated();  // 201
}

public function test_returns_no_content()
{
    $response = $this->deleteJson('/api/users/1');
    $response->assertNoContent();  // 204
}

public function test_returns_not_found()
{
    $response = $this->getJson('/api/users/999');
    $response->assertNotFound();  // 404
}

public function test_returns_forbidden()
{
    $response = $this->getJson('/api/admin');
    $response->assertForbidden();  // 403
}

public function test_returns_unauthorized()
{
    $response = $this->getJson('/api/user');
    $response->assertUnauthorized();  // 401
}

public function test_returns_validation_error()
{
    $response = $this->postJson('/api/users', []);
    $response->assertStatus(422);
}
```

## JSON Assertions

### Fragment

```php
public function test_asserts_json_fragment()
{
    $user = User::factory()->create();

    $response = $this->getJson("/api/users/{$user->id}");

    $response->assertJsonFragment([
        'id' => $user->id,
        'name' => $user->name,
    ]);
}
```

### Structure

```php
public function test_asserts_json_structure()
{
    $response = $this->getJson('/api/users');

    $response->assertJsonStructure([
        'data' => [
            '*' => ['id', 'name', 'email', 'created_at']
        ],
        'meta',
        'links'
    ]);
}
```

### Path

```php
public function test_asserts_json_path()
{
    $response = $this->getJson('/api/users');

    $response->assertJsonPath('meta.total', 10);
    $response->assertJsonPath('data.0.name', 'John');
}
```

### Missing

```php
public function test_password_not_in_response()
{
    $user = User::factory()->create();

    $response = $this->getJson("/api/users/{$user->id}");

    $response->assertJsonMissing(['password']);
    $response->assertJsonMissingPath('data.0.password');
}
```

### Count

```php
public function test_counts_users()
{
    User::factory()->count(3)->create();

    $response = $this->getJson('/api/users');

    $response->assertJsonCount(3, 'data');
}
```

### Exact JSON

```php
public function test_returns_exact_json()
{
    $user = User::factory()->create();

    $response = $this->getJson("/api/users/{$user->id}");

    $response->assertExactJson([
        'id' => $user->id,
        'name' => $user->name,
        'email' => $user->email,
    ]);
}
```

## CRUD Tests Complets

```php
class UserApiTest extends TestCase
{
    use RefreshDatabase;

    // INDEX
    public function test_can_list_users()
    {
        User::factory()->count(3)->create();

        $response = $this->getJson('/api/users');

        $response->assertStatus(200)
            ->assertJsonCount(3, 'data');
    }

    // SHOW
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

    // STORE
    public function test_can_create_user()
    {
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
    }

    // UPDATE
    public function test_can_update_user()
    {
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
    }

    // DELETE
    public function test_can_delete_user()
    {
        $user = User::factory()->create();

        $response = $this->deleteJson("/api/users/{$user->id}");

        $response->assertStatus(204);

        $this->assertDatabaseMissing('users', [
            'id' => $user->id,
        ]);
    }
}
```

## Validation Tests

```php
public function test_validates_required_fields()
{
    $response = $this->postJson('/api/users', []);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['name', 'email']);
}

public function test_validates_email_format()
{
    $response = $this->postJson('/api/users', [
        'name' => 'John',
        'email' => 'invalid-email',
    ]);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['email']);
}

public function test_validates_unique_email()
{
    User::factory()->create(['email' => 'john@example.com']);

    $response = $this->postJson('/api/users', [
        'name' => 'Jane',
        'email' => 'john@example.com',
    ]);

    $response->assertStatus(422)
        ->assertJsonValidationErrors(['email']);
}

public function test_validation_error_messages()
{
    $response = $this->postJson('/api/users', [
        'email' => 'invalid',
    ]);

    $response->assertJsonValidationErrors([
        'name' => 'The name field is required.',
        'email' => 'The email must be a valid email address.',
    ]);
}
```

## Authentication Tests

### ActingAs

```php
public function test_authenticated_user_can_access_profile()
{
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->getJson('/api/profile');

    $response->assertStatus(200)
        ->assertJson(['id' => $user->id]);
}

public function test_guest_cannot_access_profile()
{
    $response = $this->getJson('/api/profile');

    $response->assertStatus(401);
}
```

### Sanctum Token

```php
public function test_user_can_access_with_token()
{
    $user = User::factory()->create();
    $token = $user->createToken('test')->plainTextToken;

    $response = $this->withToken($token)
        ->getJson('/api/user');

    $response->assertStatus(200);
}

public function test_invalid_token_returns_unauthorized()
{
    $response = $this->withToken('invalid-token')
        ->getJson('/api/user');

    $response->assertStatus(401);
}
```

## Authorization Tests

```php
public function test_user_can_update_own_post()
{
    $user = User::factory()->create();
    $post = Post::factory()->for($user)->create();

    $response = $this->actingAs($user)
        ->putJson("/api/posts/{$post->id}", [
            'title' => 'Updated'
        ]);

    $response->assertStatus(200);
}

public function test_user_cannot_update_others_post()
{
    $user = User::factory()->create();
    $otherUser = User::factory()->create();
    $post = Post::factory()->for($otherUser)->create();

    $response = $this->actingAs($user)
        ->putJson("/api/posts/{$post->id}", [
            'title' => 'Updated'
        ]);

    $response->assertStatus(403);
}
```

## Data Providers

### Simple Provider

```php
public static function emailProvider()
{
    return [
        ['john@example.com', true],
        ['invalid-email', false],
        ['john@', false],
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

### Named Provider

```php
public static function userRolesProvider()
{
    return [
        'admin' => ['admin', true],
        'user' => ['user', false],
        'guest' => ['guest', false],
    ];
}

#[DataProvider('userRolesProvider')]
public function test_role_permissions($role, $hasAccess)
{
    $user = User::factory()->create(['role' => $role]);

    $response = $this->actingAs($user)
        ->getJson('/api/admin/users');

    if ($hasAccess) {
        $response->assertStatus(200);
    } else {
        $response->assertStatus(403);
    }
}
```

## Hooks

### setUp/tearDown

```php
class UserApiTest extends TestCase
{
    protected $user;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create();
    }

    protected function tearDown(): void
    {
        // Cleanup
        parent::tearDown();
    }

    public function test_something()
    {
        // $this->user est disponible
    }
}
```

### setUpBeforeClass/tearDownAfterClass

```php
class UserApiTest extends TestCase
{
    public static function setUpBeforeClass(): void
    {
        parent::setUpBeforeClass();

        // Une fois avant tous les tests
    }

    public static function tearDownAfterClass(): void
    {
        // Une fois après tous les tests

        parent::tearDownAfterClass();
    }
}
```

## Mocking

### HTTP Fake

```php
public function test_mocks_external_api()
{
    Http::fake([
        'api.example.com/*' => Http::response(['data' => 'test'], 200),
    ]);

    $response = $this->getJson('/api/fetch-external');

    $response->assertJson(['data' => 'test']);
}

public function test_mocks_http_sequence()
{
    Http::sequence()
        ->push(['status' => 'pending'], 200)
        ->push(['status' => 'completed'], 200);

    $response1 = $this->getJson('/api/check-status');
    $response1->assertJson(['status' => 'pending']);

    $response2 = $this->getJson('/api/check-status');
    $response2->assertJson(['status' => 'completed']);
}
```

### Queue Fake

```php
public function test_dispatches_job()
{
    Queue::fake();

    $this->postJson('/api/users', $data);

    Queue::assertPushed(SendEmailJob::class);
}

public function test_dispatches_job_with_data()
{
    Queue::fake();

    $user = User::factory()->create();

    SendEmailJob::dispatch($user);

    Queue::assertPushed(SendEmailJob::class, function ($job) use ($user) {
        return $job->user->id === $user->id;
    });
}

public function test_does_not_dispatch_job()
{
    Queue::fake();

    $this->postJson('/api/users', $data);

    Queue::assertNotPushed(AnotherJob::class);
}
```

### Event Fake

```php
public function test_dispatches_event()
{
    Event::fake([UserCreated::class]);

    $this->postJson('/api/users', $data);

    Event::assertDispatched(UserCreated::class);
}

public function test_event_listener()
{
    Event::fake();

    $user = User::factory()->create();

    UserCreated::dispatch($user);

    Event::assertListening(UserCreated::class, SendWelcomeEmail::class);
}
```

### Notification Fake

```php
public function test_sends_notification()
{
    Notification::fake();

    $user = User::factory()->create();

    $user->notify(new WelcomeNotification());

    Notification::assertSentTo($user, WelcomeNotification::class);
}
```

### Storage Fake

```php
public function test_uploads_file()
{
    Storage::fake('avatars');

    $file = UploadedFile::fake()->image('avatar.jpg');

    $this->postJson('/api/avatar', ['avatar' => $file])
        ->assertStatus(200);

    Storage::disk('avatars')->assertExists('avatars/' . $file->hashName());
}
```

## Database Assertions

```php
public function test_assert_database_has()
{
    $user = User::factory()->create(['name' => 'John']);

    $this->assertDatabaseHas('users', [
        'name' => 'John',
    ]);
}

public function test_assert_database_missing()
{
    $this->assertDatabaseMissing('users', [
        'email' => 'nonexistent@example.com',
    ]);
}

public function test_assert_database_count()
{
    User::factory()->count(5)->create();

    $this->assertDatabaseCount('users', 5);
}

public function test_assert_soft_deleted()
{
    $user = User::factory()->create();
    $user->delete();

    $this->assertSoftDeleted('users', [
        'id' => $user->id,
    ]);
}
```

## Pagination Tests

```php
public function test_paginates_results()
{
    User::factory()->count(25)->create();

    $response = $this->getJson('/api/users?per_page=10');

    $response->assertStatus(200)
        ->assertJsonCount(10, 'data')
        ->assertJsonPath('meta.total', 25)
        ->assertJsonPath('meta.per_page', 10)
        ->assertJsonPath('meta.current_page', 1)
        ->assertJsonPath('meta.last_page', 3);
}

public function test_paginates_second_page()
{
    User::factory()->count(25)->create();

    $response = $this->getJson('/api/users?page=2&per_page=10');

    $response->assertJsonCount(10, 'data')
        ->assertJsonPath('meta.current_page', 2);
}
```

## API Resources Tests

```php
public function test_user_resource_transforms_data()
{
    $user = User::factory()->create();

    $resource = new UserResource($user);
    $response = $resource->toResponse(request());

    $response->assertJson([
        'id' => $user->id,
        'name' => $user->name,
        'email' => $user->email,
    ]);

    $response->assertJsonMissing(['password']);
}

public function test_user_collection_resource()
{
    $users = User::factory()->count(3)->create();

    $resource = UserResource::collection($users);
    $response = $resource->toResponse(request());

    $response->assertJsonCount(3, 'data');
}
```

## Annotations

### Groups

```php
/**
 * @group api
 * @group users
 */
class UserApiTest extends TestCase
{
    public function test_something()
    {
        //
    }
}
```

```bash
phpunit --group api
```

### Depends

```php
public function test_step_one()
{
    $this->assertTrue(true);
    return 'step_one_result';
}

#[Depends('test_step_one')]
public function test_step_two($result)
{
    $this->assertEquals('step_one_result', $result);
}
```

## Exceptions

```php
public function test_throws_exception()
{
    $this->expectException(ModelNotFoundException::class);

    User::findOrFail(999);
}

public function test_throws_exception_with_message()
{
    $this->expectExceptionMessage('No query results');

    User::findOrFail(999);
}
```

## Time Manipulation

```php
public function test_checks_expired_token()
{
    $this->travelTo(now()->subDays(31));

    $token = PasswordToken::factory()->create();

    $this->assertTrue($token->isExpired());

    $this->travelBack();
}
```

## Helpers personnalisés

```php
abstract class ApiTestCase extends TestCase
{
    protected function actingAsAdmin($admin = null)
    {
        $admin = $admin ?: User::factory()->admin()->create();

        return $this->actingAs($admin);
    }

    protected function assertSuccess($response)
    {
        $response->assertStatus(200);
    }

    protected function assertError($response, $status = 422)
    {
        $response->assertStatus($status);
    }
}

// Utilisation
class UserApiTest extends ApiTestCase
{
    public function test_admin_can_delete_user()
    {
        $user = User::factory()->create();

        $this->actingAsAdmin()
            ->deleteJson("/api/users/{$user->id}")
            ->assertStatus(204);
    }
}
```
