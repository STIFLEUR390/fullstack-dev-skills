# Vue Reactivity System

Comprendre le système de réactivité de Vue 3 avec ref(), reactive(), et computed().

## Concepts Fondamentaux

### Proxy-based Reactivity

Vue 3 utilise des proxies JavaScript pour rendre les objets réactifs.

```ts
import { reactive } from 'vue'

const state = reactive({
  count: 0,
  user: { name: 'John' },
})

// Toutes ces opérations sont réactives
state.count++ // ✅ Reactive
state.user.name = 'Jane' // ✅ Reactive (deep)
```

## ref()

### Primitives

```ts
import { ref } from 'vue'

const count = ref(0)
const message = ref('Hello')
const isActive = ref(true)

// Accès JavaScript (nécessite .value)
count.value++
console.log(message.value)
isActive.value = false

// Accès Template (pas besoin de .value)
// <template>{{ count }}</template>
```

### Objects avec ref()

```ts
const user = ref({
  name: 'John',
  age: 30,
})

// Accès
user.value.name = 'Jane'

// Réassignment entier
user.value = { name: 'Bob', age: 25 }
```

### Ref Unwrapping

```ts
const count = ref(0)

const state = reactive({
  count, // Auto-unwrapped, pas besoin de .value
})

state.count++ // ✅ Fonctionne
```

## reactive()

### Objects

```ts
import { reactive } from 'vue'

const state = reactive({
  count: 0,
  user: {
    name: 'John',
    email: 'john@example.com',
  },
})

// Pas besoin de .value
state.count++
state.user.name = 'Jane'
```

### Array avec reactive()

```ts
const items = reactive([
  { id: 1, name: 'Item 1' },
  { id: 2, name: 'Item 2' },
])

// Opérations réactives
items.push({ id: 3, name: 'Item 3' })
items.splice(0, 1)
items[0].name = 'Updated'
```

### Limitations de reactive()

```ts
const state = reactive({ count: 0 })

// ❌ Ne peut pas réassigner
state = reactive({ count: 1 }) // Erreur

// ✅ Utilisez ref() pour réassignment
const state = ref({ count: 0 })
state.value = { count: 1 }
```

## toRefs()

### Destructuring Réactif

```ts
import { reactive, toRefs } from 'vue'

const state = reactive({
  count: 0,
  message: 'Hello',
  isActive: true,
})

// ❌ Perd la réactivité
const { count, message } = state

// ✅ Préserve la réactivité
const { count, message, isActive } = toRefs(state)

count.value++ // ✅ Reactive
```

### Avec Composables

```ts
function useFeature() {
  const state = reactive({
    data: null,
    loading: false,
    error: null,
  })

  // Retourne des refs pour une utilisation facile
  return { ...toRefs(state) }
}

// Dans le composant
const { data, loading, error } = useFeature()
```

## toRef()

### Créer une Ref depuis une Propriété

```ts
import { toRef } from 'vue'

const state = reactive({
  count: 0,
})

const countRef = toRef(state, 'count')

countRef.value++ // Met à jour state.count
```

## computed()

### Computed Read-only

```ts
import { ref, computed } from 'vue'

const count = ref(0)

const doubled = computed(() => count.value * 2)

// doubled est read-only
// doubled.value = 10 // ❌ Erreur
```

### Computed Writable

```ts
const firstName = ref('John')
const lastName = ref('Doe')

const fullName = computed({
  get: () => `${firstName.value} ${lastName.value}`,
  set: (value) => {
    [firstName.value, lastName.value] = value.split(' ')
  },
})

fullName.value = 'Jane Smith' // ✅ Fonctionne
// firstName.value = 'Jane'
// lastName.value = 'Smith'
```

### Computed Caching

```ts
const count = ref(0)

const expensive = computed(() => {
  console.log('Computing...') // Seulement si count change
  return count.value * 1000
})

// Appels multiples, un seul calcul
console.log(expensive.value)
console.log(expensive.value)
console.log(expensive.value)
```

### Computed vs Methods

```ts
// computed: Mise en cache, dépendances automatiques
const doubled = computed(() => count.value * 2)

// methods: Pas de cache, exécution à chaque appel
function doubleCount() {
  return count.value * 2
}
```

## watch()

### Watch une Source

```ts
import { ref, watch } from 'vue'

const count = ref(0)

watch(count, (newVal, oldVal) => {
  console.log(`Count changed from ${oldVal} to ${newVal}`)
})
```

### Watch Multiple Sources

```ts
const count = ref(0)
const message = ref('Hello')

watch([count, message], ([newCount, newMessage], [oldCount, oldMessage]) => {
  console.log(`Count: ${oldCount} → ${newCount}`)
  console.log(`Message: ${oldMessage} → ${newMessage}`)
})
```

### Watch Options

```ts
watch(count, (newVal) => {
  console.log('Changed to', newVal)
}, {
  // Exécuter immédiatement
  immediate: true,

  // Surveillance profonde
  deep: true,

  // Moment du flush
  flush: 'pre',  // 'pre' | 'post' | 'sync'

  // Flush post (après DOM update)
  flush: 'post',
})
```

### Watch avec reactive()

```ts
const state = reactive({
  count: 0,
  user: { name: 'John' },
})

// Watch une propriété
watch(() => state.count, (newVal) => {
  console.log('Count:', newVal)
})

// Watch profond (par défaut avec reactive)
watch(() => state.user, (newVal) => {
  console.log('User changed:', newVal)
}, { deep: true })
```

### Watch avec Getter Function

```ts
const count = ref(0)
const doubled = computed(() => count.value * 2)

watch(() => doubled.value, (val) => {
  console.log('Doubled:', val)
})
```

## watchEffect()

### Auto-tracking des Dépendances

```ts
import { watchEffect } from 'vue'

const count = ref(0)
const message = ref('Hello')

watchEffect(() => {
  // Track automatiquement count et message
  console.log(count.value, message.value)
})
```

### watchEffect vs watch

| | watch() | watchEffect() |
|---|---|---|
| **Dépendances** | Explicites | Automatiques |
| **Accès ancienne valeur** | Oui | Non |
| **Lazy** | Oui (par défaut) | Non (immédiat) |

### Stop un Watcher

```ts
const count = ref(0)

const stop = watch(count, (val) => {
  console.log(val)
})

// Arrêter le watcher
stop()
```

## nextTick()

### Attendre le DOM Update

```ts
import { ref, nextTick } from 'vue'

const count = ref(0)

async function increment() {
  count.value++

  // DOM pas encore mis à jour
  await nextTick()

  // DOM mis à jour, peut accéder aux éléments
  const element = document.querySelector('.count')
  console.log(element?.textContent)
}
```

## Reactive Utilities

### isRef()

```ts
import { isRef, ref, reactive } from 'vue'

const count = ref(0)
const state = reactive({ count: 0 })

isRef(count) // true
isRef(state) // false
```

### unref()

```ts
import { unref, ref } from 'vue'

const count = ref(10)
const plainValue = 20

unref(count) // 10 (unwrap)
unref(plainValue) // 20 (pas de changement)
```

### toValue()

```ts
import { toValue, ref, computed } from 'vue'

const count = ref(10)
const doubled = computed(() => count.value * 2)

toValue(count) // 10
toValue(doubled) // 20
toValue(30) // 30
```

### shallowRef()

```ts
import { shallowRef } from 'vue'

const state = shallowRef({ count: 0 })

// Pas de réactivité profonde
state.value.count++ // ❌ Ne réagit pas

// Réactivité au niveau supérieur
state.value = { count: 1 } // ✅ Réagit
```

### shallowReactive()

```ts
import { shallowReactive } from 'vue'

const state = shallowReactive({
  nested: { count: 0 },
})

// Pas de réactivité profonde
state.nested.count++ // ❌ Ne réagit pas

// Réactivité au premier niveau
state.nested = { count: 1 } // ✅ Réagit
```

### triggerRef()

```ts
import { shallowRef, triggerRef } from 'vue'

const state = shallowRef({ count: 0 })

state.value.count++ // Pas de réaction

// Force la mise à jour
triggerRef(state) // ✅ Réagit
```

### markRaw()

```ts
import { reactive, markRaw } from 'vue'

class ComplexObject {
  // ...
}

const obj = markRaw(new ComplexObject())

const state = reactive({
  obj, // Ne sera pas rendu réactif
})
```

### toRaw()

```ts
import { reactive, toRaw } from 'vue'

const state = reactive({ count: 0 })

const raw = toRaw(state) // Objet original non réactif
```

## Patterns de Réactivité

### Pattern Store Simple

```ts
// stores/counter.ts
import { ref, computed } from 'vue'

const count = ref(0)

export function useCounter() {
  const doubled = computed(() => count.value * 2)

  function increment() {
    count.value++
  }

  return {
    count,
    doubled,
    increment,
  }
}
```

### Pattern avec Readonly

```ts
import { ref, readonly } from 'vue'

const count = ref(0)

export function useCounter() {
  // Expose readonly version
  const state = readonly({
    count,
    doubled: computed(() => count.value * 2),
  })

  function increment() {
    count.value++
  }

  return { state, increment }
}
```

## Performance Tips

1. **Utilisez `shallowRef`** pour les objets complexes qui changent rarement
2. **Évitez `deep: true`** si possible, utilisez plutôt des getters
3. **Débounchez les watchers** pour les sources qui changent souvent
4. **Utilisez `computed`** pour les valeurs dérivées (mise en cache automatique)
5. **Utilisez `toRefs`** quand vous déstructurez un objet réactif
