# API Testing Overview

Vue d'ensemble des tests d'API avec Laravel, Pest et PHPUnit.

## Pourquoi tester les APIs?

- **Confiance** : les changements ne cassent pas l'existant
- **Documentation** : les tests servent d'exemple d'utilisation
- **Refactoring** : modifier le code sans crainte
- **Regression** : détecter les bugs introduits
- **Contrat** : garantir le format des réponses

## Types de Tests

### Unit Tests
- Testent une classe/méthode isolée
- Rapides
- Pas de BD, pas de réseau

### Feature Tests (API)
- Testent un endpoint HTTP complet
- Plus lents (BD, HTTP)
- Testent l'intégration

## Choix du Framework

| Framework | Style | Vitesse |
|-----------|-------|---------|
| **Pest** | BDD, moderne | ⚡ Rapide |
| **PHPUnit** | TDD, classique | ⚡ Rapide |

**Recommandation** : Pest pour les nouveaux projets

## Structure des Tests

```
tests/
├── Unit/              # Tests unitaires
│   ├── UserTest.php
│   └── UserServiceTest.php
├── Feature/           # Tests d'API
│   ├── UserApiTest.php
│   └── AuthTest.php
├── Pests.php          # Dossiers virtuels Pest
└── TestCase.php       # Classe de base
```

## Lancer les Tests

```bash
# Tous les tests
./vendor/bin/phpunit

# Tous les tests Pest
./vendor/bin/pest

# Tests spécifiques
./vendor/bin/pest tests/Feature/UserApiTest.php

# Un test spécifique
./vendor/bin/pest --filter test_can_list_users

# Avec coverage
./vendor/bin/pest --coverage

# Parallel (paratest)
./vendor/bin/pest --parallel
```

## Cycle de vie d'un Test

```
setUpBeforeClass() → setUp() → test*() → tearDown() → tearDownAfterClass()
```

### Hooks Laravel

```php
uses(Tests\TestCase::class)
    ->group('api')
    ->beforeEach(function () {
        // Avant chaque test
    })
    ->afterEach(function () {
        // Après chaque test
    })
    ->in('Feature');
```

## Assertions Disponibles

### Status

```php
$response->assertStatus(200);
$response->assertOk();
$response->assertCreated();  // 201
$response->assertNoContent();  // 204
$response->assertNotFound();  // 404
$response->assertForbidden();  // 403
$response->assertUnauthorized();  // 401
$response->assertStatus(422);  // Validation
```

### JSON

```php
$response->assertJson(['key' => 'value']);
$response->assertJsonPath('data.0.name', 'John');
$response->assertJsonFragment(['name' => 'John']);
$response->assertJsonMissing(['password']);
$response->assertJsonStructure(['data' => ['*' => ['id', 'name']]]);
$response->assertJsonCount(3, 'data');
```

### Database

```php
$this->assertDatabaseHas('users', ['email' => 'john@example.com']);
$this->assertDatabaseMissing('users', ['email' => 'john@example.com']);
$this->assertDatabaseCount('users', 5);
$this->assertSoftDeleted('users', ['id' => 1]);
```

### Headers

```php
$response->assertHeader('content-type', 'application/json');
$response->assertHeaderMissing('x-debug-token');
```

## RefreshDatabase

### Reset entre chaque test

```php
use Illuminate\Foundation\Testing\RefreshDatabase;

class UserApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_something()
    {
        // BD vide et migrée
    }
}
```

### DatabaseMigrations

```php
use Illuminate\Foundation\Testing\DatabaseMigrations;

class UserApiTest extends TestCase
{
    use DatabaseMigrations;

    // Plus rapide que RefreshDatabase
}
```

### DatabaseTransactions

```php
use Illuminate\Foundation\Testing\DatabaseTransactions;

class UserApiTest extends TestCase
{
    use DatabaseTransactions;

    // Encore plus rapide
}
```

## Factories

### Créer des données de test

```php
use App\Models\User;

// Créer dans la BD
$user = User::factory()->create();

// Créer sans persister
$user = User::factory()->make();

// Créer plusieurs
$users = User::factory()->count(3)->create();

// Avec données custom
$user = User::factory()->create([
    'name' => 'John Doe',
]);
```

## États (States)

```php
// Dans Factory
public function admin(): self
{
    return $this->state(fn (array $attributes) => [
        'role' => 'admin',
    ]);
}

// Utilisation
User::factory()->admin()->create();
```

## Relations

```php
// hasMany
$user = User::factory()
    ->has(Post::factory()->count(3))
    ->create();

// belongsTo
$post = Post::factory()
    ->for(User::factory())
    ->create();

// many-to-many
$user = User::factory()
    ->has(Role::factory()->count(2))
    ->create();
```

## Faker

```php
use Faker\Generator as Faker;

$faker = app(Faker::class);

// Noms
$faker->name();           // 'John Doe'
$faker->firstName();      // 'John'
$faker->lastName();       // 'Doe'

// Emails
$faker->email();          // 'john.doe@example.com'
$faker->safeEmail();      // email unique

// Texte
$faker->sentence();       // 'Lorem ipsum dolor sit amet.'
$faker->paragraph();      // Paragraphe

// Nombres
$faker->randomNumber();   // 12345
$faker->numberBetween(1, 100);  // 42

// Dates
$faker->date();           // '2024-01-15'
$faker->dateTime();       // DateTime
$faker->dateTimeBetween('-1 year', 'now');

// Adresses
$faker->address();        // '123 Main St'
$faker->city();           // 'New York'
$faker->country();        // 'France'

// Téléphone
$faker->phoneNumber();    // '+1234567890'
```

## API Resources

### Transformer les données

```php
// App\Http\Resources\UserResource.php

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'created_at' => $this->created_at->toIso8601String(),
        ];
    }
}

// Utilisation
return new UserResource($user);
return UserResource::collection($users);
```

## Bonnes Pratiques

### 1. Un test = une assertion

```php
// ❌ Mauvais
it('tests user creation', function () {
    $response = $this->postJson('/api/users', $data);
    $response->assertStatus(201);
    $response->assertJson(['name' => 'John']);
    $this->assertDatabaseHas('users', ['email' => 'john@example.com']);
});

// ✅ Bon
it('creates user with valid data', function () {
    $response = $this->postJson('/api/users', $data);
    $response->assertStatus(201);
});

it('stores user in database', function () {
    $this->postJson('/api/users', $data);
    $this->assertDatabaseHas('users', ['email' => 'john@example.com']);
});
```

### 2. Noms de tests clairs

```php
// ❌ Mauvais
it('test1', function () {
    // ...
});

// ✅ Bon
it('returns 404 when user not found', function () {
    // ...
});
```

### 3. Données explicites

```php
// ❌ Mauvais
$data = User::factory()->raw();
$response = $this->postJson('/api/users', $data);

// ✅ Bon
$response = $this->postJson('/api/users', [
    'name' => 'John Doe',
    'email' => 'john@example.com',
    'password' => 'password123',
]);
```

### 4. Isoler les tests

```php
// Chaque test doit être indépendant
it('can get user', function () {
    $user = User::factory()->create();  // Créer ses propres données
    $response = $this->getJson("/api/users/{$user->id}");
    $response->assertStatus(200);
});
```

### 5. Mock les APIs externes

```php
// ❌ Mauvais
$response = Http::get('https://api.example.com/data');

// ✅ Bon
Http::fake(['api.example.com/*' => Http::response([])]);
$response = Http::get('https://api.example.com/data');
```

## Annotation des Tests

### Groups

```php
// Pest
uses()->group('api', 'users')->in('Feature');

// PHPUnit
/**
 * @group api
 * @group users
 */
public function test_something()
{
    //
}
```

```bash
phpunit --group api
```

### Skip

```php
// Pest
it('does something', function () {
    //
})->skip(true, 'Not implemented yet');

// PHPUnit
/**
 * @skip
 */
public function test_something()
{
    //
}
```

## Tests Paramétrés

### Datasets

```php
it('validates required fields', function ($field, $value) {
    $response = $this->postJson('/api/users', [$field => $value]);
    $response->assertStatus(422);
})->with([
    ['name', null],
    ['email', null],
    ['password', null],
]);
```

## Configuration

### phpunit.xml

```xml
<?xml version="1.0" encoding="UTF-8"?>
<phpunit bootstrap="vendor/autoload.php"
         colors="true"
         stopOnFailure="false">
    <testsuites>
        <testsuite name="Unit">
            <directory>tests/Unit</directory>
        </testsuite>
        <testsuite name="Feature">
            <directory>tests/Feature</directory>
        </testsuite>
    </testsuites>
    <coverage>
        <include>
            <directory suffix=".php">app</directory>
        </include>
    </coverage>
    <php>
        <env name="APP_ENV" value="testing"/>
        <env name="BCRYPT_ROUNDS" value="4"/>
        <env name="CACHE_DRIVER" value="array"/>
        <env name="DB_CONNECTION" value="sqlite"/>
        <env name="DB_DATABASE" value=":memory:"/>
        <env name="MAIL_MAILER" value="array"/>
        <env name="QUEUE_CONNECTION" value="sync"/>
        <env name="SESSION_DRIVER" value="array"/>
        <env name="TELESCOPE_ENABLED" value="false"/>
    </php>
</phpunit>
```

### pest.php

```php
use Pest\Support\Container;

Container::getInstance()->make with(new \Tests\Bootloader())
    ->boot();

// Tests récursifs
recurseDirectories('tests/Feature');

// Plugins
// arch()->ignore([]);
```

## CI/CD Integration

### GitHub Actions

```yaml
- name: Run Tests
  run: vendor/bin/pest --coverage

- name: Upload Coverage
  uses: codecov/codecov-action@v3
  with:
    files: ./coverage.xml
```
