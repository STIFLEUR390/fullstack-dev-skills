# Vitest - Testing Vue/Nuxt

Guide pour tester les applications Vue et Nuxt avec Vitest.

## Installation

```bash
# Installer Vitest
pnpm add -D vitest @vitest/ui

# Configuration
pnpm vitest init
```

### Configuration Nuxt

```ts
// nuxt.config.ts
export default defineNuxtConfig({
  vite: {
    test: {
      globals: true,
      environment: 'jsdom',
      include: ['**/*.test.{ts,js}'],
      exclude: ['node_modules', 'dist', '.nuxt'],
    },
  },
})
```

## Tests Unitaires

### Test de Base

```ts
import { describe, it, expect } from 'vitest'

describe('Math utilities', () => {
  it('adds two numbers', () => {
    expect(add(1, 2)).toBe(3)
  })

  it('multiplies two numbers', () => {
    expect(multiply(2, 3)).toBe(6)
  })
})
```

### Assertions

```ts
import { describe, it, expect } from 'vitest'

describe('Expectations', () => {
  it('basic expectations', () => {
    // Égalité
    expect(1 + 1).toBe(2)
    expect({ a: 1 }).toEqual({ a: 1 })
    expect({ a: 1 }).toStrictEqual({ a: 1 })

    // Vérité
    expect(true).toBe(true)
    expect(false).toBeFalsy()
    expect(null).toBeNull()
    expect(undefined).toBeUndefined()

    // Nombres
    expect(10).toBeGreaterThan(5)
    expect(10).toBeLessThan(20)
    expect(10.5).toBeCloseTo(10.4, 0)

    // Chaînes
    expect('hello').toContain('ell')
    expect('hello').toMatch(/ell/)

    // Tableaux
    expect([1, 2, 3]).toContain(2)
    expect([1, 2, 3]).toHaveLength(3)
  })

  it('negation', () => {
    expect(1 + 1).not.toBe(3)
    expect('hello').not.toContain('world')
  })
})
```

### Async Tests

```ts
import { describe, it, expect } from 'vitest'

describe('Async tests', () => {
  it('resolves to value', async () => {
    await expect(Promise.resolve(1)).resolves.toBe(1)
  })

  it('rejects with error', async () => {
    await expect(Promise.reject(new Error('fail'))).rejects.toThrow('fail')
  })

  it('waits for promise', async () => {
    const value = await Promise.resolve(42)
    expect(value).toBe(42)
  })
})
```

## Tests de Composants

### Test de Composant Vue

```vue
<!-- Counter.vue -->
<script setup lang="ts">
import { ref } from 'vue'

const count = ref(0)

function increment() {
  count.value++
}
</script>

<template>
  <button @click="increment">
    Count: {{ count }}
  </button>
</template>
```

```ts
// Counter.test.ts
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import Counter from './Counter.vue'

describe('Counter', () => {
  it('renders initial count', () => {
    const wrapper = mount(Counter)
    expect(wrapper.text()).toContain('Count: 0')
  })

  it('increments count on click', async () => {
    const wrapper = mount(Counter)
    const button = wrapper.find('button')

    await button.trigger('click')

    expect(wrapper.text()).toContain('Count: 1')
  })

  it('exposes count via ref', () => {
    const wrapper = mount(Counter)
    expect(wrapper.vm.count).toBe(0)
  })
})
```

### Props

```ts
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import UserCard from './UserCard.vue'

describe('UserCard', () => {
  it('displays user name', () => {
    const wrapper = mount(UserCard, {
      props: {
        user: {
          name: 'John Doe',
          email: 'john@example.com',
        },
      },
    })

    expect(wrapper.text()).toContain('John Doe')
  })

  it('renders email when showEmail is true', () => {
    const wrapper = mount(UserCard, {
      props: {
        user: { name: 'John', email: 'john@example.com' },
        showEmail: true,
      },
    })

    expect(wrapper.text()).toContain('john@example.com')
  })
})
```

### Events

```ts
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import LoginForm from './LoginForm.vue'

describe('LoginForm', () => {
  it('emits submit event with credentials', async () => {
    const wrapper = mount(LoginForm)

    await wrapper.find('[name="email"]').setValue('user@example.com')
    await wrapper.find('[name="password"]').setValue('secret')
    await wrapper.find('form').trigger('submit')

    expect(wrapper.emitted('submit')).toBeTruthy()
    expect(wrapper.emitted('submit')[0]).toEqual([
      {
        email: 'user@example.com',
        password: 'secret',
      },
    ])
  })
})
```

### Slots

```ts
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import Card from './Card.vue'

describe('Card', () => {
  it('renders default slot', () => {
    const wrapper = mount(Card, {
      slots: {
        default: 'Card content',
      },
    })

    expect(wrapper.text()).toContain('Card content')
  })

  it('renders header slot', () => {
    const wrapper = mount(Card, {
      slots: {
        header: '<h1>Header</h1>',
      },
    })

    expect(wrapper.find('h1').text()).toBe('Header')
  })
})
```

## Tests de Composables

```ts
// composables/useCounter.ts
import { ref } from 'vue'

export function useCounter(initial = 0) {
  const count = ref(initial)

  function increment() {
    count.value++
  }

  function decrement() {
    count.value--
  }

  return {
    count,
    increment,
    decrement,
  }
}
```

```ts
// useCounter.test.ts
import { describe, it, expect } from 'vitest'
import { useCounter } from './useCounter'

describe('useCounter', () => {
  it('starts with initial value', () => {
    const { count } = useCounter(5)
    expect(count.value).toBe(5)
  })

  it('increments count', () => {
    const { count, increment } = useCounter()
    increment()
    expect(count.value).toBe(1)
  })

  it('decrements count', () => {
    const { count, decrement } = useCounter()
    decrement()
    expect(count.value).toBe(-1)
  })
})
```

## Tests avec Pinia

```ts
// stores/user.ts
import { defineStore } from 'pinia'

export const useUserStore = defineStore('user', {
  state: () => ({
    user: null as User | null,
    isAuthenticated: false,
  }),

  actions: {
    setUser(user: User) {
      this.user = user
      this.isAuthenticated = true
    },

    logout() {
      this.user = null
      this.isAuthenticated = false
    },
  },
})
```

```ts
// user.test.ts
import { describe, it, expect, beforeEach } from 'vitest'
import { setActivePinia, createPinia } from 'pinia'
import { useUserStore } from './user'

describe('User Store', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
  })

  it('sets user', () => {
    const store = useUserStore()
    store.setUser({ id: 1, name: 'John' })

    expect(store.user).toEqual({ id: 1, name: 'John' })
    expect(store.isAuthenticated).toBe(true)
  })

  it('logs out', () => {
    const store = useUserStore()
    store.setUser({ id: 1, name: 'John' })
    store.logout()

    expect(store.user).toBeNull()
    expect(store.isAuthenticated).toBe(false)
  })
})
```

## Tests avec Nuxt

### Test de Page Nuxt

```ts
// pages/index.test.ts
import { describe, it, expect } from 'vitest'
import { $fetch, setup } from '@nuxt/test-utils'

await setup({
  server: true,
})

describe('Home Page', () => {
  it('renders home page', async () => {
    const html = await $fetch('/')
    expect(html).toContain('Welcome')
  })

  it('returns correct status', async () => {
    const response = await $fetch('/', {
      ignoreResponseError: true,
    })
    expect(response).toBeTruthy()
  })
})
```

### Test de Server Route

```ts
// server/api/hello.get.ts
export default defineEventHandler(() => {
  return { message: 'Hello World' }
})
```

```ts
// hello.test.ts
import { describe, it, expect } from 'vitest'
import { $fetch, setup } from '@nuxt/test-utils'

await setup({ server: true })

describe('Hello API', () => {
  it('returns hello message', async () => {
    const response = await $fetch('/api/hello')
    expect(response).toEqual({ message: 'Hello World' })
  })
})
```

## Mocking

### Vi Fiunctions

```ts
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { fetchUser } from './api'

describe('fetchUser', () => {
  beforeEach(() => {
    vi.clearAllMocks()
  })

  it('fetches user data', async () => {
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

### Mocking Modules

```ts
import { describe, it, expect, vi } from 'vitest'
import { mount } from '@vue/test-utils'
import UserProfile from './UserProfile.vue'

vi.mock('./composables/useUser', () => ({
  useUser: () => ({
    user: { id: 1, name: 'John' },
    loading: false,
  }),
}))

describe('UserProfile', () => {
  it('displays user data', () => {
    const wrapper = mount(UserProfile)
    expect(wrapper.text()).toContain('John')
  })
})
```

### Time Mocking

```ts
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'

describe('Time-sensitive tests', () => {
  beforeEach(() => {
    vi.useFakeTimers()
  })

  afterEach(() => {
    vi.useRealTimers()
  })

  it('executes callback after delay', () => {
    const callback = vi.fn()
    setTimeout(callback, 1000)

    vi.advanceTimersByTime(1000)
    expect(callback).toHaveBeenCalled()
  })
})
```

## Tests Snapshots

```ts
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import Button from './Button.vue'

describe('Button Snapshot', () => {
  it('matches snapshot', () => {
    const wrapper = mount(Button, {
      props: { variant: 'primary' },
    })

    expect(wrapper.html()).toMatchSnapshot()
  })
})
```

## Benchmarks

```ts
import { describe, it, bench } from 'vitest'

describe('Benchmarks', () => {
  bench('sorting', () => {
    const arr = Array.from({ length: 1000 }, () => Math.random())
    arr.sort((a, b) => a - b)
  })

  bench('faster sorting', () => {
    // Alternative implementation
  })
})
```

## Hooks

```ts
import { describe, it, expect, beforeEach, afterEach } from 'vitest'

describe('Hooks', () => {
  beforeEach(() => {
    // Avant chaque test
  })

  afterEach(() => {
    // Après chaque test
  })

  beforeAll(() => {
    // Une seule fois avant tous
  })

  afterAll(() => {
    // Une seule fois après tous
  })

  it('example test', () => {
    expect(true).toBe(true)
  })
})
```

## Parametrized Tests

```ts
import { describe, it, expect } from 'vitest'

describe.each([
  { input: '2 + 2', expected: 4 },
  { input: '2 * 3', expected: 6 },
])('Calculator: $input', ({ input, expected }) => {
  it(`returns ${expected}`, () => {
    expect(eval(input)).toBe(expected)
  })
})
```

## Commandes

```bash
# Lancer les tests
pnpm vitest                      # Mode watch
pnpm vitest run                  # Exécuter une fois
pnpm vitest --ui                 # Interface UI

# Fichiers spécifiques
pnpm vitest file.test.ts

# Mode watch
pnpm vitest --watch

# Coverage
pnpm vitest --coverage

# Mode debug
pnpm vitest --debug

# Reporter
pnpm vitest --reporter=verbose
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de test
- Voir [pest.md](pest.md) pour les tests Laravel
- Voir [playwright.md](playwright.md) pour les tests E2E
