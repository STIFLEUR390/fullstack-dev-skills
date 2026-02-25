# Vue Composables

Guide pour créer des composables Vue 3 réutilisables.

## Qu'est-ce qu'un Composable ?

Un composable est une fonction qui utilise l'API de Composition Vue pour encapsuler et réutiliser la logique avec état.

## Naming Convention

```ts
// Utilisez "use" comme préfixe
useMouse.ts
useFetch.ts
useAuth.ts
useLocalStorage.ts
```

## Composable Basique

```ts
// composables/useMouse.ts
import { ref, onMounted, onUnmounted } from 'vue'

export function useMouse() {
  const x = ref(0)
  const y = ref(0)

  function update(event: MouseEvent) {
    x.value = event.pageX
    y.value = event.pageY
  }

  onMounted(() => {
    window.addEventListener('mousemove', update)
  })

  onUnmounted(() => {
    window.removeEventListener('mousemove', update)
  })

  return { x, y }
}
```

## Utilisation

```vue
<script setup lang="ts">
import { useMouse } from '@/composables/useMouse'

const { x, y } = useMouse()
</script>

<template>
  <p>Mouse: {{ x }}, {{ y }}</p>
</template>
```

## Composable avec Paramètres

```ts
// composables/useCounter.ts
import { ref, computed } from 'vue'

export function useCounter(initialValue = 0) {
  const count = ref(initialValue)

  const doubleCount = computed(() => count.value * 2)

  function increment() {
    count.value++
  }

  function decrement() {
    count.value--
  }

  function reset() {
    count.value = initialValue
  }

  return {
    count,
    doubleCount,
    increment,
    decrement,
    reset,
  }
}
```

## Composable avec État Global

```ts
// composables/useAuth.ts
import { ref, computed } from 'vue'

// État global (module scope)
const user = ref<User | null>(null)

export function useAuth() {
  const isAuthenticated = computed(() => !!user.value)
  const isAdmin = computed(() => user.value?.role === 'admin')

  async function login(email: string, password: string) {
    const response = await fetch('/api/login', {
      method: 'POST',
      body: JSON.stringify({ email, password }),
    })
    user.value = await response.json()
  }

  function logout() {
    user.value = null
  }

  return {
    user,
    isAuthenticated,
    isAdmin,
    login,
    logout,
  }
}
```

## Composable avec Async/Await

```ts
// composables/useFetch.ts
import { ref, refAutoReset } from 'vue'

export function useFetch<T>(url: string) {
  const data = ref<T | null>(null)
  const error = ref<Error | null>(null)
  const loading = ref(false)

  async function fetch() {
    loading.value = true
    error.value = null

    try {
      const response = await fetch(url)
      data.value = await response.json()
    } catch (e) {
      error.value = e as Error
    } finally {
      loading.value = false
    }
  }

  // Auto-fetch on mount
  fetch()

  return {
    data,
    error,
    loading,
    fetch,
  }
}
```

## Composable avec Refetch

```ts
// composables/useAsyncData.ts
import { ref, watchEffect } from 'vue'

export function useAsyncData<T>(
  fn: () => Promise<T>,
  options = { immediate: true }
) {
  const data = ref<T | null>(null)
  const error = ref<Error | null>(null)
  const loading = ref(false)

  async function execute() {
    loading.value = true
    error.value = null

    try {
      data.value = await fn()
    } catch (e) {
      error.value = e as Error
    } finally {
      loading.value = false
    }
  }

  if (options.immediate) {
    execute()
  }

  return {
    data,
    error,
    loading,
    execute,
  }
}
```

## Composable avec Debounce

```ts
// composables/useDebounce.ts
import { ref, watch } from 'vue'
import { useDebounceFn } from '@vueuse/core'

export function useDebounce<T>(value: Ref<T>, delay = 300) {
  const debouncedValue = ref<T>(value.value) as Ref<T>

  const update = useDebounceFn((newValue: T) => {
    debouncedValue.value = newValue
  }, delay)

  watch(value, (newValue) => {
    update(newValue)
  })

  return debouncedValue
}
```

## Composable avec Local Storage

```ts
// composables/useLocalStorage.ts
import { ref, watch } from 'vue'

export function useLocalStorage<T>(
  key: string,
  defaultValue: T
) {
  const storedValue = localStorage.getItem(key)
  const value = ref<T>(storedValue ? JSON.parse(storedValue) : defaultValue)

  watch(value, (newValue) => {
    localStorage.setItem(key, JSON.stringify(newValue))
  }, { deep: true })

  return value
}
```

## Composable with WebSocket

```ts
// composables/useWebSocket.ts
import { ref, onUnmounted } from 'vue'

export function useWebSocket(url: string) {
  const data = ref<any>(null)
  const error = ref<Event | null>(null)
  const isConnected = ref(false)

  const socket = new WebSocket(url)

  socket.onopen = () => {
    isConnected.value = true
  }

  socket.onmessage = (event) => {
    data.value = JSON.parse(event.data)
  }

  socket.onerror = (e) => {
    error.value = e
  }

  socket.onclose = () => {
    isConnected.value = false
  }

  function send(message: any) {
    socket.send(JSON.stringify(message))
  }

  function close() {
    socket.close()
  }

  onUnmounted(() => {
    close()
  })

  return {
    data,
    error,
    isConnected,
    send,
    close,
  }
}
```

## Composable avec Pagination

```ts
// composables/usePagination.ts
import { ref, computed } from 'vue'

export function usePagination(initialPage = 1, perPage = 10) {
  const page = ref(initialPage)
  const perPageValue = ref(perPage)

  const totalPages = computed(() => Math.ceil(total.value / perPageValue.value))
  const offset = computed(() => (page.value - 1) * perPageValue.value)

  function nextPage() {
    if (page.value < totalPages.value) {
      page.value++
    }
  }

  function prevPage() {
    if (page.value > 1) {
      page.value--
    }
  }

  function goToPage(newPage: number) {
    if (newPage >= 1 && newPage <= totalPages.value) {
      page.value = newPage
    }
  }

  return {
    page,
    perPage: perPageValue,
    totalPages,
    offset,
    nextPage,
    prevPage,
    goToPage,
  }
}
```

## Patterns Courants

### Composable Composable (Composition de Composables)

```ts
// composables/useUserActions.ts
import { useAuth } from './useAuth'
import { useNotification } from './useNotification'

export function useUserActions() {
  const { user } = useAuth()
  const { notify } = useNotification()

  async function updateUser(data: UpdateUserDTO) {
    try {
      await fetch(`/api/users/${user.value.id}`, {
        method: 'PUT',
        body: JSON.stringify(data),
      })
      notify('User updated successfully', 'success')
    } catch (e) {
      notify('Failed to update user', 'error')
    }
  }

  return { updateUser }
}
```

### Composable avec Options

```ts
// composables/useIntersectionObserver.ts
import { ref, onMounted, onUnmounted } from 'vue'

export function useIntersectionObserver(
  target: Ref<Element | undefined>,
  options: IntersectionObserverInit = {}
) {
  const isIntersecting = ref(false)

  let observer: IntersectionObserver | undefined

  onMounted(() => {
    if (!target.value) return

    observer = new IntersectionObserver(([entry]) => {
      isIntersecting.value = entry.isIntersecting
    }, options)

    observer.observe(target.value)
  })

  onUnmounted(() => {
    observer?.disconnect()
  })

  return { isIntersecting }
}
```

### Composable avec Cleanup

```ts
// composables/useEventListener.ts
import { onMounted, onUnmounted } from 'vue'

export function useEventListener<K extends keyof WindowEventMap>(
  target: Window,
  event: K,
  handler: (event: WindowEventMap[K]) => void
) {
  onMounted(() => {
    target.addEventListener(event, handler)
  })

  onUnmounted(() => {
    target.removeEventListener(event, handler)
  })
}
```

## Best Practices

1. **Retournez toujours des `ref`** pour préserver la réactivité
2. **Utilisez `toRefs`** si vous déstructurez un objet réactif
3. **Nettoyez les effets** (removeEventListener, clearTimeout, etc.)
4. **Nommez avec `use`** pour la clarté
5. **Gérez les erreurs** dans les composables asynchrones
6. **Évitez les effets de bord** au montage si possible
7. **Utilisez des paramètres** pour la configuration
8. **Documentez avec JSDoc** ou TSDoc

## Anti-Patterns à Éviter

```ts
// ❌ Mauvais: Global state sans isolation
let globalValue = 0
export function useBad() {
  return { value: globalValue }
}

// ✅ Bon: Ref pour réactivité et isolation
export function useGood() {
  const value = ref(0)
  return { value }
}

// ❌ Mauvais: Effets de bord immédiats
export function useBadEffect() {
  fetch('/api/data').then(/* ... */) // Pas de cleanup
}

// ✅ Bon: Avec cleanup via onUnmounted
export function useGoodEffect() {
  const controller = new AbortController()

  onMounted(() => {
    fetch('/api/data', { signal: controller.signal })
  })

  onUnmounted(() => {
    controller.abort()
  })
}
```
