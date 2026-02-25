# Vue 3 Composition API

Guide complet de l'API de Composition Vue 3 avec `<script setup>`.

## Script Setup

### Syntaxe de Base

```vue
<script setup lang="ts">
import { ref } from 'vue'

// Toutes les variables définies ici sont accessibles dans le template
const count = ref(0)
</script>

<template>
  <div>{{ count }}</div>
</template>
```

### Avantages de `<script setup>`

1. **Moins de boilerplate** - Pas de `export default`, `setup()`, `return`
2. **Meilleure performance** - Code plus optimisé
3. **TypeScript natif** - Support des types amélioré
4. **Props typés** - Interface TypeScript pour les props

## Reactive State

### ref()

```ts
import { ref } from 'vue'

// Primitives (number, string, boolean)
const count = ref(0)
const message = ref('Hello')
const isActive = ref(true)

// Accès nécessite .value
count.value++
console.log(message.value)

// Dans le template, pas besoin de .value
// <template>{{ count }}</template>
```

### reactive()

```ts
import { reactive } from 'vue'

// Objects and arrays
const state = reactive({
  count: 0,
  user: {
    name: 'John',
    age: 30,
  },
})

// Pas besoin de .value
state.count++
state.user.name = 'Jane'
```

### ref() vs reactive()

| | ref() | reactive() |
|---|---|---|
| **Primitives** | ✅ Oui | ❌ Non |
| **Objects** | ✅ Oui | ✅ Oui |
| **Reassignment** | ✅ Oui | ❌ Non |
| **Destructuring** | ⚠️ toRefs() | ⚠️ toRefs() |

```ts
// ❌ Perds la réactivité
const { count, user } = reactive(state)
count++ // Ne réagit pas

// ✅ Préserve la réactivité
import { toRefs } from 'vue'
const { count, user } = toRefs(state)
count.value++ // Réagit
```

### computed()

```ts
import { ref, computed } from 'vue'

const count = ref(0)

// Read-only computed
const doubled = computed(() => count.value * 2)

// Writable computed
const fullName = computed({
  get: () => `${firstName.value} ${lastName.value}`,
  set: (value) => {
    [firstName.value, lastName.value] = value.split(' ')
  },
})
```

### watch() et watchEffect()

```ts
import { ref, watch, watchEffect } from 'vue'

const count = ref(0)
const message = ref('Hello')

// watch - surveille des sources spécifiques
watch(count, (newVal, oldVal) => {
  console.log(`Count changed from ${oldVal} to ${newVal}`)
})

// Multiple sources
watch([count, message], ([newCount, newMessage]) => {
  console.log(newCount, newMessage)
})

// Options
watch(count, (val) => {
  console.log(val)
}, {
  immediate: true,    // Exécuter immédiatement
  deep: true,         // Surveillance profonde
  flush: 'post',      // 'pre' | 'post' | 'sync'
})

// watchEffect - exécute immédiatement et surveille automatiquement
watchEffect(() => {
  console.log(`Count is ${count.value}`)
})
```

## Lifecycle Hooks

```ts
import {
  onMounted,
  onBeforeMount,
  onUpdated,
  onBeforeUpdate,
  onUnmounted,
  onBeforeUnmount,
  onActivated,
  onDeactivated,
  onErrorCaptured,
} from 'vue'

onMounted(() => {
  console.log('Component mounted')
})

onBeforeMount(() => {
  console.log('Before mount')
})

onUpdated(() => {
  console.log('Component updated')
})

onBeforeUpdate(() => {
  console.log('Before update')
})

onUnmounted(() => {
  console.log('Component unmounted')
})

onBeforeUnmount(() => {
  console.log('Before unmount')
})
```

## Template Refs

```vue
<script setup lang="ts">
import { ref, onMounted } from 'vue'

// Crée une ref template
const inputRef = ref<HTMLInputElement>()

onMounted(() => {
  // Focus sur l'input
  inputRef.value?.focus()
})
</script>

<template>
  <input ref="inputRef" />
</template>
```

## Props

### Runtime Declaration

```vue
<script setup lang="ts">
const props = defineProps({
  title: String,
  count: {
    type: Number,
    default: 0,
  },
  user: {
    type: Object as PropType<User>,
    required: true,
  },
})
</script>
```

### TypeScript Declaration (Recommandé)

```vue
<script setup lang="ts">
interface Props {
  title: string
  count?: number
  tags?: string[]
}

const props = withDefaults(defineProps<Props>(), {
  count: 0,
  tags: () => [],
})
</script>
```

## Emits

### Runtime Declaration

```ts
const emit = defineEmits(['update', 'delete', 'change'])

emit('update', newValue)
```

### TypeScript Declaration (Recommandé)

```ts
interface Emits {
  submit: [value: string]
  delete: [id: number]
  change: [value: number, oldValue: number]
}

const emit = defineEmits<Emits>()

emit('submit', 'hello')
emit('delete', 42)
```

## Expose

```vue
<script setup lang="ts">
import { ref } from 'vue'

const count = ref(0)
const doubleCount = computed(() => count.value * 2)

function increment() {
  count.value++
}

// Expose aux parents via template refs
defineExpose({
  count,
  doubleCount,
  increment,
})
</script>
```

## Provide/Inject

```vue
<!-- Parent.vue -->
<script setup lang="ts">
import { provide, ref, readonly } from 'vue'

const theme = ref('light')

// Provide la valeur
provide('theme', readonly(theme))
provide('toggleTheme', () => {
  theme.value = theme.value === 'light' ? 'dark' : 'light'
})
</script>

<!-- Child.vue -->
<script setup lang="ts">
import { inject } from 'vue'

// Injection avec valeur par défaut
const theme = inject<string>('theme', 'light')
const toggleTheme = inject<(() => void)>('toggleTheme')
</script>
```

## Slots

### Named Slots

```vue
<!-- Parent.vue -->
<template>
  <MyComponent>
    <template #header>
      <h1>Header Content</h1>
    </template>

    <template #default>
      <p>Main Content</p>
    </template>

    <template #footer>
      <p>Footer Content</p>
    </template>
  </MyComponent>
</template>

<!-- MyComponent.vue -->
<template>
  <div>
    <slot name="header" />
    <slot />
    <slot name="footer" />
  </div>
</template>
```

### Scoped Slots

```vue
<!-- Parent.vue -->
<template>
  <MyComponent>
    <template #item="{ item, index }">
      <span>{{ index }}: {{ item.name }}</span>
    </template>
  </MyComponent>
</template>

<!-- MyComponent.vue -->
<template>
  <div v-for="(item, index) in items" :key="item.id">
    <slot name="item" :item="item" :index="index" />
  </div>
</template>
```

### Dynamic Slots

```vue
<template>
  <MyComponent>
    <template #[dynamicSlotName]>
      Content
    </template>
  </MyComponent>
</template>
```

## Directives

### v-model

```vue
<!-- Input -->
<input v-model="message" />

<!-- Modifiers -->
<input v-model.trim="message" />
<input v-model.number="count" />
<input v-model.lazy="email" />

<!-- Multiple v-model -->
<UserName
  v-model:first-name="first"
  v-model:last-name="last"
/>
```

### v-if / v-else-if / v-else

```vue
<div v-if="type === 'A'">A</div>
<div v-else-if="type === 'B'">B</div>
<div v-else>Other</div>
```

### v-show

```vue
<!-- Toujours dans le DOM, utilise CSS display -->
<div v-show="isVisible">Content</div>
```

### v-for

```vue
<!-- Array -->
<li v-for="item in items" :key="item.id">
  {{ item.name }}
</li>

<!-- Object -->
<li v-for="(value, key) in object" :key="key">
  {{ key }}: {{ value }}
</li>

<!-- Range -->
<span v-for="n in 10" :key="n">{{ n }}</span>
```

### v-on / @

```vue
<!-- Event handler -->
<button @click="doSomething">Click</button>

<!-- Modifiers -->
<form @submit.prevent="onSubmit">
  <input @keydown.enter="onEnter" />
</form>
```

### v-bind / :

```vue
<!-- Attribute binding -->
<img :src="imageSrc" :alt="imageAlt" />

<!-- Class binding -->
<div :class="{ active: isActive }">...</div>
<div :class="[activeClass, errorClass]">...</div>

<!-- Style binding -->
<div :style="{ color: activeColor, fontSize: fontSize + 'px' }">
```

## Transitions

```vue
<template>
  <Transition name="fade">
    <p v-if="show">Hello</p>
  </Transition>
</template>

<style>
.fade-enter-active, .fade-leave-active {
  transition: opacity 0.3s ease;
}

.fade-enter-from, .fade-leave-to {
  opacity: 0;
}
</style>
```

## Teleport

```vue
<Teleport to="body">
  <div class="modal">
    Modal content
  </div>
</Teleport>
```

## Suspense

```vue
<Suspense>
  <template #default>
    <AsyncComponent />
  </template>
  <template #fallback>
    <div>Loading...</div>
  </template>
</Suspense>
```

## Async Components

```ts
import { defineAsyncComponent } from 'vue'

const AsyncComp = defineAsyncComponent(() =>
  import('./components/AsyncComp.vue')
)

// Avec options
const AsyncCompWithOptions = defineAsyncComponent({
  loader: () => import('./components/AsyncComp.vue'),
  delay: 200,
  timeout: 3000,
  errorComponent: ErrorComponent,
  loadingComponent: LoadingComponent,
})
```
