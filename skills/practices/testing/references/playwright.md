# Playwright - E2E Testing

Guide pour tester les flux utilisateurs avec Playwright.

## Installation

```bash
# Installer Playwright
pnpm add -D @playwright/test

# Initialiser
pnpm exec playwright init

# Installer les navigateurs
pnpm exec playwright install
```

### Configuration

```ts
// playwright.config.ts
import { defineConfig, devices } from '@playwright/test'

export default defineConfig({
  testDir: './e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: 'html',
  use: {
    baseURL: 'http://localhost:3000',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
  },

  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
    },
    {
      name: 'firefox',
      use: { ...devices['Desktop Firefox'] },
    },
    {
      name: 'webkit',
      use: { ...devices['Desktop Safari'] },
    },
    {
      name: 'Mobile Chrome',
      use: { ...devices['Pixel 5'] },
    },
  ],

  webServer: {
    command: 'npm run dev',
    url: 'http://localhost:3000',
    reuseExistingServer: !process.env.CI,
  },
})
```

## Tests de Base

### Structure

```ts
// e2e/example.spec.ts
import { test, expect } from '@playwright/test'

test('basic test', async ({ page }) => {
  await page.goto('https://playwright.dev')
  await expect(page).toHaveTitle(/Playwright/)
})
```

### Locators

```ts
test('locators', async ({ page }) => {
  await page.goto('https://example.com')

  // Par texte
  await page.click('text=Submit')
  await expect(page.locator('text=Welcome')).toBeVisible()

  // Par sélecteur CSS
  await page.click('.submit-button')
  await page.fill('#username', 'user@example.com')

  // Par rôle (recommandé pour accessibilité)
  await page.click('button[type="submit"]')
  await page.getByRole('button', { name: 'Submit' }).click()

  // Par label
  await page.getByLabel('Email').fill('user@example.com')

  // Par placeholder
  await page.getByPlaceholder('Search').fill('query')

  // Par alt text
  await page.getByAltText('Logo').click()

  // Par titre
  await page.getByTitle('Close').click()

  // Par test id
  await page.getByTestId('submit-button').click()
})
```

## Tests d'Authentification

### Login Flow

```ts
test('user can login', async ({ page }) => {
  await page.goto('/login')

  // Remplir le formulaire
  await page.getByLabel('Email').fill('user@example.com')
  await page.getByLabel('Password').fill('password')
  await page.getByRole('button', { name: 'Sign in' }).click()

  // Vérifier la redirection
  await expect(page).toHaveURL('/dashboard')
  await expect(page.getByText('Welcome')).toBeVisible()
})

test('shows error on invalid credentials', async ({ page }) => {
  await page.goto('/login')

  await page.getByLabel('Email').fill('wrong@example.com')
  await page.getByLabel('Password').fill('wrong')
  await page.getByRole('button', { name: 'Sign in' }).click()

  await expect(page.getByText('Invalid credentials')).toBeVisible()
})
```

### Authentification Stockée

```ts
import { test as base } from '@playwright/test'

type AuthFixtures = {
  authenticatedPage: Page
}

const test = base.extend<AuthFixtures>({
  authenticatedPage: async ({ page }, use) => {
    // Se connecter
    await page.goto('/login')
    await page.getByLabel('Email').fill('user@example.com')
    await page.getByLabel('Password').fill('password')
    await page.getByRole('button', { name: 'Sign in' }).click()
    await page.waitForURL('/dashboard')

    // Utiliser la page authentifiée
    await use(page)
  },
})

test('authenticated user can view profile', async ({ authenticatedPage }) => {
  await authenticatedPage.goto('/profile')
  await expect(authenticatedPage.getByText('John Doe')).toBeVisible()
})
```

## Tests de Formulaire

### Soumission

```ts
test('form submission', async ({ page }) => {
  await page.goto('/contact')

  // Remplir les champs
  await page.getByLabel('Name').fill('John Doe')
  await page.getByLabel('Email').fill('john@example.com')
  await page.getByLabel('Message').fill('Hello, World!')

  // Soumettre
  await page.getByRole('button', { name: 'Send' }).click()

  // Vérifier le succès
  await expect(page.getByText('Message sent!')).toBeVisible()
})
```

### Validation

```ts
test('form validation', async ({ page }) => {
  await page.goto('/register')

  // Soumettre avec données invalides
  await page.getByRole('button', { name: 'Sign up' }).click()

  // Vérifier les erreurs
  await expect(page.getByText('Name is required')).toBeVisible()
  await expect(page.getByText('Email is required')).toBeVisible()

  // Corriger et resoumettre
  await page.getByLabel('Name').fill('John')
  await page.getByLabel('Email').fill('john@example.com')
  await page.getByRole('button', { name: 'Sign up' }).click()

  await expect(page).toHaveURL('/dashboard')
})
```

## Tests de Navigation

```ts
test('navigation', async ({ page }) => {
  await page.goto('/')

  // Navigation via clic
  await page.getByRole('link', { name: 'About' }).click()
  await expect(page).toHaveURL('/about')

  // Navigation directe
  await page.goto('/contact')
  await expect(page.getByRole('heading', { name: 'Contact' })).toBeVisible()

  // Bouton retour
  await page.goBack()
  await expect(page).toHaveURL('/about')
})
```

## Tests de Composants Interactifs

### Dropdown

```ts
test('dropdown menu', async ({ page }) => {
  await page.goto('/')

  // Ouvrir le dropdown
  await page.getByRole('button', { name: 'Menu' }).click()
  await expect(page.getByRole('menu')).toBeVisible()

  // Cliquer sur une option
  await page.getByRole('menuitem', { name: 'Settings' }).click()

  // Vérifier la navigation
  await expect(page).toHaveURL('/settings')
})
```

### Modal

```ts
test('modal dialog', async ({ page }) => {
  await page.goto('/')

  // Ouvrir la modal
  await page.getByRole('button', { name: 'Open' }).click()
  await expect(page.getByRole('dialog')).toBeVisible()

  // Fermer avec le bouton
  await page.getByRole('button', { name: 'Close' }).click()
  await expect(page.getByRole('dialog')).not.toBeVisible()

  // Réouvrir et fermer avec Escape
  await page.getByRole('button', { name: 'Open' }).click()
  await page.keyboard.press('Escape')
  await expect(page.getByRole('dialog')).not.toBeVisible()
})
```

### Tabs

```ts
test('tabs', async ({ page }) => {
  await page.goto('/settings')

  // Vérifier l'onglet actif par défaut
  await expect(page.getByRole('tab', { name: 'General', selected: true })).toBeVisible()

  // Cliquer sur un autre onglet
  await page.getByRole('tab', { name: 'Privacy' }).click()

  // Vérifier le changement
  await expect(page.getByRole('tab', { name: 'Privacy', selected: true })).toBeVisible()
  await expect(page.getByText('Privacy settings')).toBeVisible()
})
```

## Tests API

### API Tests

```ts
test('API returns user data', async ({ request }) => {
  const response = await request.get('/api/user/1')
  expect(response.status()).toBe(200)

  const data = await response.json()
  expect(data).toHaveProperty('name')
  expect(data.name).toBe('John Doe')
})
```

### API avec Auth

```ts
test('authenticated API request', async ({ request }) => {
  const response = await request.get('/api/user/profile', {
    headers: {
      'Authorization': 'Bearer token123',
    },
  })

  expect(response.status()).toBe(200)
})
```

## Assertions

### Assertions Courantes

```ts
import { test, expect } from '@playwright/test'

test('assertions', async ({ page }) => {
  await page.goto('/')

  // Page
  await expect(page).toHaveTitle('Home Page')
  await expect(page).toHaveURL('/')
  await expect(page).toHaveScreenshot()

  // Element visible
  await expect(page.getByText('Welcome')).toBeVisible()
  await expect(page.getByText('Hidden')).not.toBeVisible()

  // Element exists
  await expect(page.locator('.header')).toHaveCount(1)
  await expect(page.locator('.item')).toHaveCount(3)

  // Text content
  await expect(page.locator('h1')).toHaveText('Welcome')
  await expect(page.locator('p')).toContainText('Lorem ipsum')

  // Attributes
  await expect(page.getByRole('button')).toHaveAttribute('type', 'submit')
  await expect(page.getByRole('link')).toHaveAttribute('href', '/about')

  // Class
  await expect(page.locator('.button')).toHaveClass(/active/)

  // Value
  await expect(page.getByLabel('Email')).toHaveValue('user@example.com')

  // Checked
  await expect(page.getByLabel('Subscribe')).toBeChecked()

  // Focused
  await expect(page.getByRole('textbox')).toBeFocused()
})
```

### Waiters

```ts
test('waits for element', async ({ page }) => {
  await page.goto('/')

  // Attendre que l'élément soit visible
  await page.waitForSelector('.loading', { state: 'hidden' })
  await expect(page.getByText('Content')).toBeVisible()

  // Attendre une URL
  await page.waitForURL('/dashboard')

  // Attendre une réponse
  await page.waitForResponse(resp => resp.url().includes('/api/data'))
})
```

## Tests Multi-Page

```ts
test.describe('Shopping Flow', () => {
  test('add to cart and checkout', async ({ page }) => {
    // Page produit
    await page.goto('/products/1')
    await page.getByRole('button', { name: 'Add to cart' }).click()

    // Vérifier le panier
    await expect(page.getByText('Added to cart')).toBeVisible()

    // Aller au panier
    await page.goto('/cart')
    await expect(page.locator('.cart-item')).toHaveCount(1)

    // Checkout
    await page.getByRole('button', { name: 'Checkout' }).click()
    await page.getByLabel('Name').fill('John Doe')
    await page.getByLabel('Address').fill('123 Main St')
    await page.getByRole('button', { name: 'Place order' }).click()

    // Confirmation
    await expect(page.getByText('Order confirmed!')).toBeVisible()
  })
})
```

## Visual Regression

```ts
test('matches screenshot', async ({ page }) => {
  await page.goto('/')

  // Screenshot complet
  await expect(page).toHaveScreenshot('home.png')

  // Screenshot d'un élément
  await expect(page.locator('.header')).toHaveScreenshot('header.png')
})

test('visual regression', async ({ page }) => {
  await page.goto('/dashboard')

  // Mode sombre
  await page.emulateMedia({ colorScheme: 'dark' })
  await expect(page).toHaveScreenshot('dashboard-dark.png')

  // Mode clair
  await page.emulateMedia({ colorScheme: 'light' })
  await expect(page).toHaveScreenshot('dashboard-light.png')
})
```

## Tests Mobile

```ts
test('mobile navigation', async ({ page }) => {
  // Émuler un appareil mobile
  await page.setViewportSize({ width: 375, height: 667 })
  await page.goto('/')

  // Menu hamburger
  await expect(page.getByRole('button', { name: 'Menu' })).toBeVisible()
  await page.getByRole('button', { name: 'Menu' }).click()
  await expect(page.getByRole('navigation')).toBeVisible()
})
```

## Tests Parallel

```ts
import { test } from '@playwright/test'

test.describe.parallel('Parallel tests', () => {
  test('test 1', async ({ page }) => {
    await page.goto('/test1')
  })

  test('test 2', async ({ page }) => {
    await page.goto('/test2')
  })

  test('test 3', async ({ page }) => {
    await page.goto('/test3')
  })
})
```

## Fixtures

```ts
// fixtures.ts
import { test as base } from '@playwright/test'

type CustomFixtures = {
  loggedInPage: Page
  testData: { id: number; name: string }
}

export const test = base.extend<CustomFixtures>({
  loggedInPage: async ({ page }, use) => {
    // Setup: login
    await page.goto('/login')
    await page.fill('#email', 'user@example.com')
    await page.fill('#password', 'password')
    await page.click('button[type="submit"]')
    await page.waitForURL('/dashboard')

    await use(page)

    // Teardown: logout
    await page.click('[data-testid="logout"]')
  },

  testData: async ({}, use) => {
    const data = { id: 1, name: 'Test User' }
    await use(data)
  },
})
```

## Hooks

```ts
import { test, expect } from '@playwright/test'

test.describe('with hooks', () => {
  test.beforeEach(async ({ page }) => {
    // Avant chaque test
    await page.goto('/')

    // Login commun
    await page.fill('#email', 'user@example.com')
    await page.fill('#password', 'password')
    await page.click('button[type="submit"]')
  })

  test('test 1', async ({ page }) => {
    // Déjà connecté
    await page.goto('/dashboard')
    await expect(page).toHaveURL('/dashboard')
  })

  test('test 2', async ({ page }) => {
    // Déjà connecté
    await page.goto('/settings')
    await expect(page).toHaveURL('/settings')
  })
})
```

## Commandes

```bash
# Lancer les tests
pnpm exec playwright test

# Mode UI
pnpm exec playwright test --ui

# Mode headed (voir le navigateur)
pnpm exec playwright test --headed

# Tests spécifiques
pnpm exec playwright test tests/login.spec.ts

# Mode debug
pnpm exec playwright test --debug

# Reporter
pnpm exec playwright test --reporter=line

# Projets spécifiques
pnpm exec playwright test --project=chromium

# Update snapshots
pnpm exec playwright test --update-snapshots
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de test
- Voir [pest.md](pest.md) pour les tests Laravel
- Voir [vitest.md](vitest.md) pour les tests Vue/Nuxt
