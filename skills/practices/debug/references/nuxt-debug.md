# Nuxt Debug

Techniques de débogage pour Nuxt 4.

## Outils du Navigateur

### DevTools (F12)

```javascript
// Console logging
console.log('Data:', data)
console.error('Error:', error)
console.warn('Warning:', warning)
console.table(arrayData)
console.trace('Stack trace')

// Grouping
console.group('User Data')
console.log('Name:', user.name)
console.log('Email:', user.email)
console.groupEnd()

// Compteurs
console.count('API Call')
console.count('API Call')  // Incrémente le compteur
```

### Vue DevTools

```typescript
// Activer DevTools dans nuxt.config.ts
export default defineNuxtConfig({
  app: {
    devtools: true
  }
})
```

## Composables Debug

### useFetch Debug

```vue
<script setup>
const { data, error, status, pending, refresh } = await useFetch('/api/users', {
  // onResponse pour voir la réponse brute
  onResponse({ request, response, options }) {
    console.log('Response:', response)
    console.log('Headers:', response.headers)
    console.log('Status:', response.status)
    return response
  },
  // onResponseError pour les erreurs
  onResponseError({ request, response, options }) {
    console.error('Error response:', response)
    return response
  }
})

// Watch les changements
watchEffect(() => {
  console.log('Data changed:', data.value)
  console.log('Error changed:', error.value)
  console.log('Status changed:', status.value)
})
</script>
```

### useAsyncData Debug

```vue
<script setup>
const { data, error, pending, refresh } = useAsyncData(
  'users',
  () => $fetch('/api/users').then(r => r.json()),
  {
    // Watch les changements
    watch: [data, error] => ([newData, newError]) => {
      console.log('Async data updated:', { newData, newError })
    }
  }
)
</script>
```

## State Debug

### Pinia Store Debug

```typescript
// stores/users.ts
export const useUserStore = defineStore('user', () => {
  const users = ref([])

  const fetchUsers = async () => {
    console.log('Fetching users...')
    const response = await $fetch('/api/users')
    users.value = await response.json()
    console.log('Users fetched:', users.value.length)
  }

  return { users, fetchUsers }
})
```

## Debug SSR/Hydration

### Hydration Mismatch

```vue
<script setup>
// Éviter les données côté serveur
const safeData = process.server ? null : sensitiveData

// OU render unique
const data = ref(null)
if (process.client) {
  data.value = getBrowserData()
}
</script>
```

### Client vs Server

```vue
<script setup>
// Identifier si c'est client ou serveur
const isClient = process.client
const isServer = process.server

console.log('Environment:', {
  isClient,
  isServer,
  user_agent: process.server ? request.headers.get('user-agent') : navigator.userAgent
})
</script>
```

## Plugins Debug

### Plugin Hook Debug

```typescript
// plugins/my-plugin.ts
export default defineNuxtPlugin((nuxtApp) => {
  console.log('Plugin loading...')

  nuxtApp.hook('app:mounted', () => {
    console.log('App mounted!')
  })

  nuxtApp.hook('page:finish', () => {
    console.log('Page rendered')
  })

  console.log('Plugin loaded')
})
```

## Route Debug

### Route Information

```vue
<script setup>
const route = useRoute()
const router = useRouter()

console.log('Current route:', route.path)
console.log('Route params:', route.params)
console.log('Route query:', route.query)
console.log('Route meta:', route.meta)
</script>
```

## Performance Debug

### Performance API

```vue
<script setup>
onMounted(() => {
  // Mesurer le temps de chargement
  const start = performance.now()

  // Charger des données
  await fetchData()

  const end = performance.now()
  console.log(`Loading took ${end - start}ms`)

  // Navigation timing
  const perfData = performance.getEntriesByType('navigation')
  console.table(perfData)
})
</script>
```

### Component Render Time

```vue
<script setup>
import { onRenderTracked } from 'vue'

const renderTime = ref(0)

onRenderTracked((duration) => {
  renderTime.value += duration
  console.log(`Render time: ${duration}ms`)
})

onMounted(() => {
  console.log(`Total render time: ${renderTime.value}ms`)
})
</script>
```

## Network Debug

### API Calls Debug

```typescript
// composables/useApi.ts
export const useApi = () => {
  const isLoading = ref(false)

  const fetch = async (url: string) => {
    isLoading.value = true
    console.log(`Fetching: ${url}`)

    try {
      const response = await $fetch(url)
      console.log(`Response status: ${response.status}`)
      console.log(`Response headers:`, Object.fromEntries(response.headers.entries()))

      const data = await response.json()
      console.log(`Response data:`, data)

      return data
    } catch (error) {
      console.error(`Fetch error for ${url}:`, error)
      throw error
    } finally {
      isLoading.value = false
    }
  }

  return { isLoading, fetch }
}
```

## Error Debug

### Global Error Handler

```typescript
// plugins/error-handler.ts
export default defineNuxtPlugin((nuxtApp) => {
  nuxtApp.vueApp.config.errorHandler = (error, instance, info) => {
    console.error('Global error:', error)
    console.error('Component:', instance)
    console.error('Info:', info)
  }
})
```

### Try-Catch avec Logging

```vue
<script setup>
const handleSubmit = async () => {
  try {
    console.log('Submitting form...')
    const result = await $fetch('/api/submit', {
      method: 'POST',
      body: formData
    })
    console.log('Submit successful:', result)
  } catch (error) {
    console.error('Submit failed:', error)
    // Afficher l'erreur à l'utilisateur
  }
}
</script>
```

## Debug des Composables

```vue
<script setup>
// Composable avec debug intégré
const useUsers = () => {
  const users = ref([])
  const error = ref(null)

  const fetchUsers = async () => {
    console.log('useUsers: Fetching users...')
    error.value = null

    try {
      const response = await $fetch('/api/users')
      users.value = await response.json()
      console.log('useUsers: Users fetched:', users.value.length)
    } catch (e) {
      error.value = e
      console.error('useUsers: Error fetching users:', e)
    }
  }

  return { users, error, fetchUsers }
}

const { users, error, fetchUsers } = useUsers()

onMounted(() => {
  fetchUsers()
})
</script>
```

## Debug des Styles

### CSS Inspector

```vue
<template>
  <div :class="$style.container">
    <p class="text">Content</p>
  </div>
</template>

<style scoped>
.container {
  background: yellow;  /* Debug visuel */
}
</style>
```

## Hot Module Replacement Issues

```bash
# Si le HMR ne marche pas
# Vider .nuxt et node_modules
rm -rf .nuxt node_modules pnpm-lock.yaml
pnpm install

# Redémarrer
pnpm dev
```

## Checklist Debug

- [ ] DevTools ouvert (F12)
- [ ] Console vérifiée pour les erreurs
- [ ] Network tab pour les requêtes API
- [ ] Vue DevTools pour les composants
- [ ] Vérifier les données avec console.log()
- [ ] Vérifier les routes et params
- [ ] Vérifier les variables d'environnement
- [ ] Vider cache et rebuild si nécessaire
