# API Authentication Testing

Tests d'authentification pour APIs Laravel.

## Sanctum (Token Auth)

### Installation

```bash
php artisan install:api
```

### Configuration

```php
// config/sanctum.php
'expiration' => null,  // ou 60 (minutes)
```

### Test: Création de Token

```php
use App\Models\User;
use Laravel\Sanctum\Sanctum;

// Pest
it('can create token', function () {
    $user = User::factory()->create();

    $token = $user->createToken('test-token')->plainTextToken;

    expect($token)->toBeString();
    expect($user->tokens)->toHaveCount(1);
});

// PHPUnit
public function test_can_create_token()
{
    $user = User::factory()->create();

    $token = $user->createToken('test-token')->plainTextToken;

    $this->assertIsString($token);
    $this->assertCount(1, $user->tokens);
}
```

### Test: Accès avec Token

```php
// Pest
it('can access protected route with token', function () {
    $user = User::factory()->create();
    $token = $user->createToken('test-token')->plainTextToken;

    $response = $this->withToken($token)
        ->getJson('/api/user');

    $response->assertStatus(200)
        ->assertJson(['id' => $user->id]);
});

it('cannot access without token', function () {
    $response = $this->getJson('/api/user');

    $response->assertStatus(401);
});

it('cannot access with invalid token', function () {
    $response = $this->withToken('invalid-token')
        ->getJson('/api/user');

    $response->assertStatus(401);
});
```

### Test: Abilities

```php
// Créer token avec abilities
$user->createToken('admin-token', ['create', 'update', 'delete']);

// Test abilities
it('allows access with correct ability', function () {
    $user = User::factory()->create();
    $token = $user->createToken('test-token', ['users.create'])->plainTextToken;

    $response = $this->withToken($token)
        ->postJson('/api/users', [
            'name' => 'John',
            'email' => 'john@example.com',
        ]);

    $response->assertStatus(201);
});

it('forbids access without ability', function () {
    $user = User::factory()->create();
    $token = $user->createToken('test-token', ['users.read'])->plainTextToken;

    $response = $this->withToken($token)
        ->postJson('/api/users', [
            'name' => 'John',
            'email' => 'john@example.com',
        ]);

    $response->assertStatus(403);
});
```

### Test: Révocation de Token

```php
it('can revoke token', function () {
    $user = User::factory()->create();
    $user->createToken('test-token');

    $user->tokens()->delete();

    $token = $user->createToken('new-token')->plainTextToken;

    $this->withToken($token)
        ->getJson('/api/user')
        ->assertStatus(200);
});
```

## Session Auth

### ActingAs

```php
// Pest
it('can access when authenticated', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->getJson('/api/user');

    $response->assertStatus(200)
        ->assertJson(['id' => $user->id]);
});

it('cannot access when guest', function () {
    $response = $this->getJson('/api/user');

    $response->assertStatus(401);
});

// PHPUnit
public function test_authenticated_access()
{
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->getJson('/api/user');

    $response->assertStatus(200);
}
```

### Guards

```php
// Tester avec un guard spécifique
it('authenticates with web guard', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user, 'web')
        ->getJson('/api/user');

    $response->assertStatus(200);
});
```

## Passport (OAuth2)

### Installation

```bash
php artisan install:api --passport
```

### Test: Password Grant

```php
use Laravel\Passport\Client;

it('can get token with password grant', function () {
    $user = User::factory()->create([
        'password' => bcrypt('password123'),
    ]);

    $client = Client::factory()->create([
        'password_client' => true,
        'revoked' => false,
    ]);

    $response = $this->postJson('/oauth/token', [
        'grant_type' => 'password',
        'client_id' => $client->id,
        'client_secret' => $client->secret,
        'username' => $user->email,
        'password' => 'password123',
        'scope' => '*',
    ]);

    $response->assertStatus(200)
        ->assertJsonStructure([
            'token_type',
            'expires_in',
            'access_token',
            'refresh_token',
        ]);
});
```

### Test: Client Credentials

```php
it('can access with client credentials', function () {
    $client = Client::factory()->create([
        'personal_access_client' => false,
        'password_client' => false,
        'revoked' => false,
    ]);

    $response = $this->postJson('/oauth/token', [
        'grant_type' => 'client_credentials',
        'client_id' => $client->id,
        'client_secret' => $client->secret,
        'scope' => '*',
    ]);

    $response->assertStatus(200);

    $token = $response->json('access_token');

    $this->withToken($token)
        ->getJson('/api/products')
        ->assertStatus(200);
});
```

### Test: Personal Access Token

```php
it('can create personal access token', function () {
    $user = User::factory()->create();

    $token = $user->createToken('test-token')->accessToken;

    $this->withToken($token)
        ->getJson('/api/user')
        ->assertStatus(200);
});
```

## JWT (si utilisé)

```php
it('can login and get token', function () {
    $user = User::factory()->create([
        'password' => bcrypt('password123'),
    ]);

    $response = $this->postJson('/api/login', [
        'email' => $user->email,
        'password' => 'password123',
    ]);

    $response->assertStatus(200)
        ->assertJsonStructure(['access_token', 'token_type']);

    $token = $response->json('access_token');

    $this->withToken($token)
        ->getJson('/api/user')
        ->assertStatus(200);
});
```

## Tests d'Authorization

### Policies

```php
// UserPolicy.php
public function update(User $user, User $model): bool
{
    return $user->id === $model->id || $user->isAdmin();
}

// Test
it('allows user to update own profile', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->putJson("/api/users/{$user->id}", [
            'name' => 'Updated',
        ]);

    $response->assertStatus(200);
});

it('forbids user from updating others profile', function () {
    $user = User::factory()->create();
    $other = User::factory()->create();

    $response = $this->actingAs($user)
        ->putJson("/api/users/{$other->id}", [
            'name' => 'Updated',
        ]);

    $response->assertStatus(403);
});

it('allows admin to update any profile', function () {
    $admin = User::factory()->admin()->create();
    $user = User::factory()->create();

    $response = $this->actingAs($admin)
        ->putJson("/api/users/{$user->id}", [
            'name' => 'Updated',
        ]);

    $response->assertStatus(200);
});
```

### Middleware

```php
// Test middleware custom
it('checks role middleware', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->getJson('/api/admin/users');

    $response->assertStatus(403);
});

it('allows admin role', function () {
    $admin = User::factory()->admin()->create();

    $response = $this->actingAs($admin)
        ->getJson('/api/admin/users');

    $response->assertStatus(200);
});
```

## Tests Multi-Auth

### Différents Guards

```php
// config/auth.php
'guards' => [
    'web' => ['driver' => 'session'],
    'api' => ['driver' => 'sanctum'],
    'admin' => ['driver' => 'sanctum'],
],

// Test
it('authenticates user on api guard', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user, 'api')
        ->getJson('/api/user');

    $response->assertStatus(200);
});

it('authenticates admin on admin guard', function () {
    $admin = Admin::factory()->create();

    $response = $this->actingAs($admin, 'admin')
        ->getJson('/api/admin/dashboard');

    $response->assertStatus(200);
});
```

## Tests de Permissions

### Spatie Permission

```php
it('checks permissions', function () {
    $user = User::factory()->create();
    $user->givePermissionTo('edit articles');

    $response = $this->actingAs($user)
        ->postJson('/api/articles', [
            'title' => 'Test',
        ]);

    $response->assertStatus(201);
});

it('forbids without permission', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->postJson('/api/articles', [
            'title' => 'Test',
        ]);

    $response->assertStatus(403);
});

it('allows super admin', function () {
    $admin = User::factory()->create();
    $admin->assignRole('super-admin');

    $response = $this->actingAs($admin)
        ->deleteJson('/api/articles/1');

    $response->assertStatus(204);
});
```

## Tests de Rate Limiting

```php
it('allows 5 requests per minute', function () {
    $user = User::factory()->create();

    for ($i = 0; $i < 5; $i++) {
        $response = $this->actingAs($user)
            ->getJson('/api/expensive');
        $response->assertStatus(200);
    }
});

it('rate limits after 5 requests', function () {
    $user = User::factory()->create();

    for ($i = 0; $i < 5; $i++) {
        $this->actingAs($user)->getJson('/api/expensive');
    }

    $response = $this->actingAs($user)
        ->getJson('/api/expensive');

    $response->assertStatus(429);
});
```

## Tests de Refresh Token

```php
it('can refresh token', function () {
    $user = User::factory()->create();
    $token = $user->createToken('test-token')->plainTextToken;

    $response = $this->withToken($token)
        ->postJson('/api/token/refresh');

    $response->assertStatus(200)
        ->assertJsonStructure(['access_token']);
});
```

## Tests de Logout

```php
it('can logout', function () {
    $user = User::factory()->create();
    $token = $user->createToken('test-token')->plainTextToken;

    $response = $this->withToken($token)
        ->postJson('/api/logout');

    $response->assertStatus(200);

    // Token ne fonctionne plus
    $response = $this->withToken($token)
        ->getJson('/api/user');

    $response->assertStatus(401);
});

it('can logout from all devices', function () {
    $user = User::factory()->create();
    $user->createToken('token1');
    $user->createToken('token2');

    $response = $this->actingAs($user)
        ->postJson('/api/logout-all');

    $response->assertStatus(200);

    expect($user->tokens)->toHaveCount(0);
});
```

## Tests de Vérification Email

```php
it('requires email verification', function () {
    $user = User::factory()->unverified()->create();

    $response = $this->actingAs($user)
        ->getJson('/api/verified-only');

    $response->assertStatus(409)
        ->assertJson(['message' => 'Your email address is not verified.']);
});

it('allows verified user', function () {
    $user = User::factory()->verified()->create();

    $response = $this->actingAs($user)
        ->getJson('/api/verified-only');

    $response->assertStatus(200);
});
```

## Tests de 2FA

```php
it('requires 2fa code', function () {
    $user = User::factory()->create([
        'two_factor_secret' => 'test-secret',
        'two_factor_enabled' => true,
    ]);

    $response = $this->actingAs($user)
        ->postJson('/api/confirm-password', [
            'password' => 'password',
        ]);

    $response->assertStatus(200);

    $response = $this->actingAs($user)
        ->postJson('/api/two-factor-challenge', [
            'code' => '123456',
        ]);

    $response->assertStatus(200);
});
```

## Tests IP Whitelist

```php
it('allows whitelisted ip', function () {
    $response = $this->withServerVariables(['REMOTE_ADDR' => '192.168.1.1'])
        ->getJson('/api/admin');

    $response->assertStatus(200);
});

it('blocks non whitelisted ip', function () {
    $response = $this->withServerVariables(['REMOTE_ADDR' => '10.0.0.1'])
        ->getJson('/api/admin');

    $response->assertStatus(403);
});
```
