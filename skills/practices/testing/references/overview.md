# Testing - Vue d'Ensemble

Guide des principes de test pour Laravel, Nuxt/Vue et E2E.

## Pourquoi Tester ?

Les tests apportent :
- **Confiance** - Refactorer sans crainte
- **Documentation** - Les tests documentent le comportement attendu
- **Qualité** - Moins de bugs en production
- **Vitesse** - Trouver les bugs tôt est moins cher

## Pyramide des Tests

```
        /\
       /  \      E2E Tests (Playwright)
      /____\     - Quelques tests
     /      \    - Lents, fragiles
    /        \
   /          \
  /__________\  Integration Tests (Pest/Vitest)
 /            \ - Tests API, composants
/              \ - Plus rapides
/________________\
  Unit Tests      - Beaucoup de tests
  (Pest/Vitest)   - Rapides, isolés
```

### Ratios Recommandés

- **70% Unit Tests** - Tests isolés de fonctions/classes
- **20% Integration Tests** - Tests d'API, composants
- **10% E2E Tests** - Tests de flux utilisateurs

## Types de Tests

### Unit Tests

Testent une fonction ou classe en isolation.

```php
// Pest - Unit test
test('calculates total price', function () {
    $order = new Order();
    $order->addItem(['price' => 100, 'quantity' => 2]);

    expect($order->total())->toBe(200.0);
});
```

```ts
// Vitest - Unit test
import { describe, it, expect } from 'vitest'
import { calculateTotal } from './calculator'

describe('calculateTotal', () => {
  it('returns sum of prices', () => {
    const items = [
      { price: 100, quantity: 2 },
      { price: 50, quantity: 1 },
    ]
    expect(calculateTotal(items)).toBe(250)
  })
})
```

### Integration Tests

Testent l'interaction entre composants.

```php
// Pest - Integration test
test('user can create order via API', function () {
    $user = User::factory()->create();

    $response = $this->actingAs($user)
        ->postJson('/api/orders', [
            'items' => [['product_id' => 1, 'quantity' => 2]],
        ]);

    $response->assertStatus(201)
        ->assertJsonPath('user_id', $user->id)
        ->assertJsonPath('items.0.quantity', 2);

    $this->assertDatabaseHas('orders', [
        'user_id' => $user->id,
    ]);
});
```

```ts
// Vitest - Integration test pour composant
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import { createPinia } from 'pinia'
import UserForm from './UserForm.vue'

describe('UserForm', () => {
  it('submits form to API', async () => {
    const wrapper = mount(UserForm, {
      global: {
        plugins: [createPinia()],
      },
    })

    await wrapper.find('[name="name"]').setValue('John')
    await wrapper.find('form').trigger('submit')

    expect(wrapper.emitted('submit')).toBeTruthy()
    expect(wrapper.emitted('submit')[0]).toEqual([
      { name: 'John' },
    ])
  })
})
```

### E2E Tests

Testent le flux utilisateur complet.

```ts
// Playwright - E2E test
import { test, expect } from '@playwright/test'

test.describe('Authentication Flow', () => {
  test('user can login and view dashboard', async ({ page }) => {
    // Aller à la page de login
    await page.goto('/login')

    // Remplir le formulaire
    await page.fill('[name="email"]', 'user@example.com')
    await page.fill('[name="password"]', 'password')

    // Soumettre
    await page.click('button[type="submit"]')

    // Vérifier redirection
    await expect(page).toHaveURL('/dashboard')
    await expect(page.locator('h1')).toContainText('Dashboard')
  })
})
```

## Principes de Test

### AAA Pattern

Arrange - Act - Assert

```php
test('user can be created', function () {
    // Arrange - Préparer
    $data = ['name' => 'John', 'email' => 'john@example.com'];

    // Act - Agir
    $user = User::create($data);

    // Assert - Vérifier
    expect($user->name)->toBe('John');
    expect($user->email)->toBe('john@example.com');
});
```

### Given-When-Then

```gherkin
Given (Étant donné)
  - L'état initial du système

When (Lorsque)
  - L'action effectuée

Then (Alors)
  - Le résultat attendu
```

### FIRST Principles

- **F**ast - Rapides à exécuter
- **I**ndependent - Indépendants les uns des autres
- **R**epeatable - Reproductibles
- **S**elf-Validating - Se valident eux-mêmes (pass/fail)
- **T**imely - Écrits au bon moment

## Mocks et Stubs

### Mocking en PHP (Pest)

```php
use Illuminate\Support\Facades\Mail;
use App\Mail\WelcomeEmail;

test('sends welcome email', function () {
    // Fake le mailer
    Mail::fake();

    // Créer l'utilisateur
    $user = User::factory()->create();

    // Assert
    Mail::assertSent(WelcomeEmail::class, function ($mail) use ($user) {
        return $mail->hasTo($user->email);
    });
});
```

### Mocking en TypeScript (Vitest)

```ts
import { describe, it, expect, vi } from 'vitest'
import { fetchUser } from './api'

describe('fetchUser', () => {
  it('returns user data', async () => {
    // Mock fetch
    global.fetch = vi.fn(() =>
      Promise.resolve({
        ok: true,
        json: () => Promise.resolve({ id: 1, name: 'John' }),
      } as Response)
    )

    const user = await fetchUser(1)
    expect(user).toEqual({ id: 1, name: 'John' })
    expect(global.fetch).toHaveBeenCalledWith('/api/users/1')
  })
})
```

### Stubs et Spies

```php
// Stub - Remplacer une méthode
test('uses payment gateway', function () {
    $gateway = Mockery::mock(PaymentGateway::class);
    $gateway->shouldReceive('charge')
        ->once()
        ->with(100)
        ->andReturn(true);

    $service = new PaymentService($gateway);
    $result = $service->charge(100);

    expect($result)->toBeTrue();
});
```

## Fixtures et Factories

### Laravel Factories

```php
// User Factory
User::factory()->create([
    'name' => 'John',
    'email' => 'john@example.com',
]);

// Multiple users
User::factory()->count(10)->create();

// With relationships
Order::factory()
    ->for(User::factory()->create())
    ->hasItems(5)
    ->create();

// States
User::factory()->verified()->create();
User::factory()->admin()->create();
```

### Vitest Fixtures

```ts
import { describe, it, expect, beforeEach } from 'vitest'
import { mount } from '@vue/test-utils'
import Counter from './Counter.vue'

describe('Counter', () => {
  let wrapper: ReturnType<typeof mount>

  beforeEach(() => {
    wrapper = mount(Counter)
  })

  it('starts at 0', () => {
    expect(wrapper.text()).toContain('0')
  })

  it('increments on click', async () => {
    await wrapper.find('button').trigger('click')
    expect(wrapper.text()).toContain('1')
  })
})
```

## Tests Paramétrés

### Pest Datasets

```php
test('email validation', function ($email, $isValid) {
    $validator = Validator::make([
        'email' => $email,
    ], ['email' => 'required|email']);

    expect($validator->passes())->toBe($isValid);
})->with([
    ['user@example.com', true],
    ['invalid-email', false],
    ['user@', false],
    ['', false],
]);
```

### Vitest describe.each

```ts
describe.each([
  { input: '2 + 2', expected: 4 },
  { input: '2 * 3', expected: 6 },
  { input: '10 / 2', expected: 5 },
])('Calculator: $input', ({ input, expected }) => {
  it(`returns ${expected}`, () => {
    expect(eval(input)).toBe(expected)
  })
})
```

## Tests Asynchrones

```ts
// Vitest - Async test
import { describe, it, expect } from 'vitest'

describe('Async operations', () => {
  it('waits for promise', async () => {
    const result = await fetchData()
    expect(result).toBeDefined()
  })

  it('tests async function', async () => {
    await expect(asyncFunction()).resolves.toBe('value')
    await expect(asyncFunction()).rejects.toThrow()
  })

  it('uses timers', async () => {
    vi.useFakeTimers()
    const callback = vi.fn()

    setTimeout(callback, 1000)
    vi.advanceTimersByTime(1000)

    expect(callback).toHaveBeenCalled()
    vi.useRealTimers()
  })
})
```

## Couverture de Code

```bash
# Pest - Laravel
pnpm pest --coverage      # Avec rapport de couverture
pnpm pest --coverage --min=80  # Minimum 80%

# Vitest - Nuxt/Vue
pnpm vitest --coverage
pnpm vitest --coverage.ui  # Interface UI
```

### Targets de Couverture

- **Lignes** : Minimum 80%
- **Fonctions** : Minimum 80%
- **Branches** : Minimum 70%
- **Instructions** : Minimum 80%

## Prochaines Étapes

- Voir [pest.md](pest.md) pour les tests Laravel
- Voir [vitest.md](vitest.md) pour les tests Vue/Nuxt
- Voir [playwright.md](playwright.md) pour les tests E2E
