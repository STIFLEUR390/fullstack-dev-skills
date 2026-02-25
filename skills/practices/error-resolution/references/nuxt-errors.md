# Nuxt Errors

Erreurs Nuxt/Vue courantes et solutions.

## Erreurs les Plus Fréquentes

### 1. Hydration Mismatch

```
Hydration mismatch: Client vnode...
```

**Cause**: Le rendu serveur diffère du rendu client

**Solutions**:

```vue
<!-- ✅ Solution 1: Ne pas afficher de données client-only -->
<script setup>
const data = ref(null)

if (process.client) {
  data.value = getBrowserData()
}
</script>

<template>
  <div v-if="data">{{ data }}</div>
</template>
```

```vue
<!-- ✅ Solution 2: Utiliser process.server -->
<script setup>
const safeDate = process.server ? null : new Date()
</script>
```

### 2. Cannot Read Property

```
TypeError: Cannot read properties of undefined
```

**Cause**: Variable undefined au moment de l'accès

**Solution**:

```vue
<script setup>
// ✅ Optional chaining
const name = user?.name
const email = data?.user?.email ?? 'N/A'

// ✅ Avec valeur par défaut
const count = items?.length ?? 0
</script>
```

### 3. Module Not Found

```
Error: Cannot find module '@/components/MyComponent'
```

**Cause**: Path alias mal configuré

**Solution**:

```typescript
// nuxt.config.ts
export default defineNuxtConfig({
  alias: {
    '@': fileURL('./src/'),
    // OU
    '@': '<rootDir>/src/',
  }
})
```

### 4. UseFetch 404

```
500 Internal Server Error
```

**Cause**: API endpoint incorrect

**Solution**:

```vue
<script setup>
const { data, error } = await useFetch('/api/users', {
  // Gérer l'erreur
  onRequestError({ request, options }) {
    console.error('Request failed:', request)
  },
  onResponseError({ request, response, options }) {
    console.error('Response error:', response.status)
  }
})

if (error.value) {
  console.error('Fetch error:', error.value)
}
</script>
```

### 5. Watch Not Triggering

```
watchEffect ne se déclenche pas
```

**Cause**: Source non réactive

**Solution**:

```vue
<script setup>
import { watchEffect } from 'vue'

let count = 0  // ❌ Pas réactif
const count = ref(0)  // ✅ Réactif

watchEffect(() => {
  console.log('Count changed:', count.value)
})
</script>
```

### 6. Router Push Not Working

```
Error: Unexpected navigation
```

**Cause**: Navigation vers la même page sans paramètres différents

**Solution**:

```typescript
// ✅ Ajouter des paramètres ou une requête
await navigateTo('/users', {
  query: { page: 2 },
  // OU
  state: { force: true }
})
```

### 7. State Not Persisting

```
Données perdues au rafraîchissement
```

**Cause**: Pas de state management persistant

**Solution**:

```typescript
// ✅ Utiliser useState avec pinia-plugin-state
// nuxt.config.ts
export default defineNuxtConfig({
  modules: ['@pinia/nuxt', '@pinia-plugin-state']
})
```

### 8. Build Error - Module Resolution

```
Error: Failed to resolve module
```

**Cause**: Module non trouvé dans node_modules

**Solution**:

```bash
# Réinstaller les dépendances
rm -rf node_modules pnpm-lock.yaml
pnpm install
```

### 9. Runtime Error in Computed

```
Uncaught Error: Computed value is undefined
```

**Cause**: Computed qui accède à une valeur non définie

**Solution**:

```vue
<script setup>
const user = ref(null)

const userName = computed(() => {
  // ✅ Vérifier si user existe
  if (!user.value) return 'Guest'
  return user.value.name
})

// OU
const userName = computed(() => user.value?.name ?? 'Guest')
</script>
```

### 10. Async Component Loading Error

```
Error loading component
```

**Cause**: Erreur dans `setup()` du composant async

**Solution**:

```vue
<script setup<arg_value>// ✅ Gérer l'erreur dans setup
const { data, error } = await useFetch('/api/data')

if (error.value) {
  // Retourner un état d'erreur
  defineProps({
    error: () => error.value
  })
}
</script>
```

## Debug Nuxt

### Voir les erreurs Nuxt

```bash
# Mode verbose
pnpm dev --log-level debug

# Voir la configuration
pnpm nuxi info

# Type-check
pnpm nuxi typecheck
```

### Coderrect

```bash
# Installer le plugin Coderrect
npm install --save-dev @nuxt/eslint-config @nuxt/eslint-config-typescript

# Lancer
pnpm run lint
```

## Erreurs SSR

### `window is not defined`

**Cause**: Code côté serveur qui utilise `window`

**Solution**:

```vue
<script setup>
// ✅ Vérifier process.client
if (process.client) {
  const width = window.innerWidth
}
</script>
```

### `localStorage is not defined`

**Cause**: LocalStorage non disponible côté serveur

**Solution**:

```vue
<script setup>
// ✅ Vérifier process.client
if (process.client) {
  localStorage.setItem('key', 'value')
}
</script>
```

## Checklist

- [] Vérifier les imports (composables, components)
- [ ] Vérifier les types TypeScript
- [] Vérifier les variables d'environnement (`runtimeConfig`)
- [] Vider `.nuxt` et `node_modules`
- [] Vérifier les paths (alias)
- [] Activer DevTools (`app.devtools = true`)
- [] Vérifier la console du navigateur (F12)
- [] Vérifier les logs du serveur dans le terminal
