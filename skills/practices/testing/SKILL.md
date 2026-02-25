---
name: testing
description: This skill should be used when the user asks to "write tests", "create a test", "Pest test", "Vitest test", "Playwright test", "TDD", "BDD", "unit test", "integration test", "E2E test", or works with test files. Covers testing strategies, Pest (Laravel), Vitest (Nuxt/Vue), Playwright (E2E), and TDD/BDD practices.
version: 1.0.0
user-invocable: true
category: practices
tags: [testing, pest, vitest, playwright, tdd, bdd]
related-skills: laravel, vue-js, php
references: references/overview.md, references/pest.md, references/vitest.md, references/playwright.md
license: MIT
---

# Testing Skill

Guidance for testing Laravel apps with Pest, Nuxt/Vue apps with Vitest, and E2E with Playwright.

## Quick Start

```php
// Pest - Laravel
test('user can view profile', function () {
    $user = User::factory()->create();
    actingAs($user)
        ->get(route('users.show', $user))
        ->assertOk()
        ->assertSee($user->name);
});
```

```ts
// Vitest - Nuxt/Vue
import { describe, it, expect } from 'vitest'

describe('Counter', () => {
  it('increments count', () => {
    const count = ref(0)
    count.value++
    expect(count.value).toBe(1)
  })
})
```

## When to Use

Activate this skill when:
- Writing or running tests
- Setting up testing infrastructure
- Choosing test types (unit, integration, E2E)
- Implementing TDD/BDD practices
- User mentions "test", "pest", "vitest", "playwright"

## Critical Rules

1. **Test behavior, not implementation** - Test what the code does, not how
2. **Arrange-Act-Assert** - Structure tests clearly with these three phases
3. **One assertion per test** - Keep tests focused and simple
4. **Descriptive names** - Test names should describe the scenario
5. **Mock external dependencies** - Isolate the unit under test

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Testing fundamentals |
| **Pest** | [pest.md](references/pest.md) | Laravel testing with Pest |
| **Vitest** | [vitest.md](references/vitest.md) | Vue/Nuxt testing |
| **Playwright** | [playwright.md](references/playwright.md) | E2E testing |

## Quick Reference

### Pest - Laravel Testing

```php
// tests/Feature/UserTest.php
use App\Models\User;

// Basic test
test('user can view profile', function () {
    $user = User::factory()->create();
    actingAs($user)
        ->get(route('users.show', $user))
        ->assertOk()
        ->assertSee($user->name);
});

// Dataset
test('email validation', function ($email, $isValid) {
    $valid = validator(['email' => $email], ['email' => 'required|email'])->passes();
    expect($valid)->toBe($isValid);
})->with([
    ['user@example.com', true],
    ['invalid-email', false],
    ['user@', false],
]);

// Hooks
beforeEach(function () {
    $this->user = User::factory()->create();
});

// API testing
test('can create user via API', function () {
    $data = ['name' => 'John', 'email' => 'john@example.com'];
    $this->postJson(route('users.store'), $data)
        ->assertCreated()
        ->assertJson(['name' => 'John']);
});

// Mocking
test('sends welcome email', function () {
    Mail::fake();
    $user = User::factory()->create();
    Mail::assertSent(WelcomeEmail::class);
});
```

### Vitest - Vue/Nuxt Testing

```ts
// Component.test.ts
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import Counter from './Counter.vue'

describe('Counter', () => {
  it('renders initial count', () => {
    const wrapper = mount(Counter, {
      props: { initial: 5 }
    })
    expect(wrapper.text()).toContain('5')
  })

  it('increments count', async () => {
    const wrapper = mount(Counter)
    await wrapper.find('button').trigger('click')
    expect(wrapper.text()).toContain('1')
  })

  it('emits increment event', async () => {
    const wrapper = mount(Counter)
    await wrapper.find('button').trigger('click')
    expect(wrapper.emitted()).toHaveProperty('increment')
  })
})

// Composable test
import { describe, it, expect } from 'vitest'
import { useCounter } from './useCounter'

describe('useCounter', () => {
  it('increments count', () => {
    const { count, increment } = useCounter()
    expect(count.value).toBe(0)
    increment()
    expect(count.value).toBe(1)
  })
})

// Nuxt page test
import { describe, it, expect } from 'vitest'
import { $fetch, setup } from '@nuxt/test-utils'

await setup({
  server: true,
})

describe('My Page', () => {
  it('renders page', async () => {
    const html = await $fetch('/')
    expect(html).toContain('Welcome')
  })
})
```

### Playwright - E2E Testing

```ts
// tests/e2e/auth.spec.ts
import { test, expect } from '@playwright/test'

test.describe('Authentication', () => {
  test('user can login', async ({ page }) => {
    await page.goto('/login')
    await page.fill('[name="email"]', 'user@example.com')
    await page.fill('[name="password"]', 'password')
    await page.click('button[type="submit"]')
    await expect(page).toHaveURL('/dashboard')
  })

  test('shows error on invalid credentials', async ({ page }) => {
    await page.goto('/login')
    await page.fill('[name="email"]', 'wrong@example.com')
    await page.fill('[name="password"]', 'wrong')
    await page.click('button[type="submit"]')
    await expect(page.locator('.error')).toBeVisible()
  })

  test('redirects to login when not authenticated', async ({ page }) => {
    await page.goto('/dashboard')
    await expect(page).toHaveURL('/login')
  })
})

// API testing
test('API returns user data', async ({ request }) => {
  const response = await request.get('/api/user')
  expect(response.status()).toBe(200)
  const data = await response.json()
  expect(data).toHaveProperty('name')
})

// Visual regression
test('matches screenshot', async ({ page }) => {
  await page.goto('/')
  await expect(page).toHaveScreenshot('homepage.png')
})
```

### TDD Workflow

```bash
# Red-Green-Refactor cycle

# 1. RED: Write failing test
# 2. GREEN: Write minimal code to pass
# 3. REFACTOR: Improve code while tests pass

# Example with Pest
# 1. Write test (fails - RED)
test('calculates total price', function () {
    $order = new Order();
    $order->addItem(['price' => 100, 'quantity' => 2]);
    expect($order->total())->toBe(200);
});

# 2. Write code (passes - GREEN)
public function total(): float
{
    return collect($this->items)->sum(fn ($item) => $item['price'] * $item['quantity']);
}

# 3. Refactor (still green)
public function total(): float
{
    return $this->items->reduce(fn ($sum, $item) => $sum + ($item->price * $item->quantity), 0);
}
```

### Testing Commands

```bash
# Pest (Laravel)
pnpm pest                           # Run all tests
pnpm pest --filter=UserTest         # Run specific test
pnpm pest --coverage                # With coverage
pnpm pest --parallel                # Parallel execution

# Vitest (Vue/Nuxt)
pnpm vitest                         # Run all tests
pnpm vitest --ui                    # UI mode
pnpm vitest --coverage              # With coverage
pnpm vitest watch                   # Watch mode

# Playwright
pnpm playwright test                # Run all E2E tests
pnpm playwright test --ui           # UI mode
pnpm playwright test --headed       # Show browser
pnpm playwright codegen localhost:3000 # Generate tests
```

## Related Skills

- **laravel**: Laravel framework features
- **vue-js**: Vue composition API
- **php**: PHP language features
