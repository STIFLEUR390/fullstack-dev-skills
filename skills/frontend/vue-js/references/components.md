# Vue Components

Guide complet pour les composants Vue 3 : props, emits, slots, et communication.

## Composant de Base

### Single File Component (.vue)

```vue
<template>
  <div class="greeting">
    <h1>{{ message }}</h1>
    <p>Count: {{ count }}</p>
    <button @click="increment">Increment</button>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'

const message = 'Hello, World!'
const count = ref(0)

function increment() {
  count.value++
}
</script>

<style scoped>
.greeting {
  color: blue;
}
</style>
```

## Props

### Définition des Props (Runtime)

```vue
<script setup>
const props = defineProps({
  title: String,
  count: {
    type: Number,
    default: 0,
  },
  user: {
    type: Object,
    required: true,
  },
  tags: {
    type: Array,
    default: () => [],
  },
})
</script>
```

### Définition des Props (TypeScript)

```vue
<script setup lang="ts">
interface Props {
  title: string
  count?: number
  tags?: string[]
  user?: User
}

const props = withDefaults(defineProps<Props>(), {
  count: 0,
  tags: () => [],
})
</script>
```

### Props avec Validation

```vue
<script setup>
const props = defineProps({
  age: {
    type: Number,
    validator: (value) => {
      return value >= 0 && value <= 120
    },
  },
  email: {
    type: String,
    validator: (value) => {
      return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)
    },
  },
})
</script>
```

## Emits

### Définition des Emits (Runtime)

```vue
<script setup>
const emit = defineEmits(['update', 'delete', 'change'])

function handleClick() {
  emit('update', newValue)
  emit('delete', id)
}
</script>
```

### Définition des Emits (TypeScript)

```vue
<script setup lang="ts">
interface Emits {
  submit: [value: string]
  delete: [id: number]
  change: [value: number, oldValue: number]
}

const emit = defineEmits<Emits>()

function handleSubmit() {
  emit('submit', 'hello')
  emit('delete', 42)
}
</script>
```

## v-model

### Composant Input v-model

```vue
<!-- Parent.vue -->
<template>
  <MyInput v-model="message" />
  <!-- Equivalent à -->
  <MyInput :model-value="message" @update:model-value="message = $event" />
</template>

<!-- MyInput.vue -->
<script setup lang="ts>
interface Props {
  modelValue: string
}

interface Emits {
  'update:modelValue': [value: string]
}

defineProps<Props>()
const emit = defineEmits<Emits>()
</script>

<template>
  <input
    :value="modelValue"
    @input="emit('update:modelValue', ($event.target as HTMLInputElement).value)"
  />
</template>
```

### Multiple v-model

```vue
<!-- Parent.vue -->
<UserName
  v-model:first-name="first"
  v-model:last-name="last"
/>

<!-- UserName.vue -->
<script setup lang="ts">
interface Props {
  firstName: string
  lastName: string
}

interface Emits {
  'update:firstName': [value: string]
  'update:lastName': [value: string]
}

defineProps<Props>()
const emit = defineEmits<Emits>()
</script>

<template>
  <input
    :value="firstName"
    @input="emit('update:firstName', $event.target.value)"
  />
  <input
    :value="lastName"
    @input="emit('update:lastName', $event.target.value)"
  />
</template>
```

### v-model avec Modifiers

```vue
<!-- Parent.vue -->
<MyInput v-model.capitalize="message" />

<!-- MyInput.vue -->
<script setup lang="ts">
interface Props {
  modelValue: string
  modelModifiers?: { capitalize?: boolean }
}

const props = defineProps<Props>()
const emit = defineEmits<{
  'update:modelValue': [value: string]
}>()

function emitValue(e: Event) {
  let value = (e.target as HTMLInputElement).value

  if (props.modelModifiers?.capitalize) {
    value = value.charAt(0).toUpperCase() + value.slice(1)
  }

  emit('update:modelValue', value)
}
</script>

<template>
  <input :value="modelValue" @input="emitValue" />
</template>
```

## Slots

### Default Slot

```vue
<!-- Parent.vue -->
<MyComponent>
  <p>Default content</p>
</MyComponent>

<!-- MyComponent.vue -->
<template>
  <div>
    <slot />
  </div>
</template>
```

### Named Slots

```vue
<!-- Parent.vue -->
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

<!-- MyComponent.vue -->
<template>
  <div>
    <header>
      <slot name="header" />
    </header>
    <main>
      <slot />
    </main>
    <footer>
      <slot name="footer" />
    </footer>
  </div>
</template>
```

### Scoped Slots

```vue
<!-- Parent.vue -->
<MyComponent>
  <template #default="{ item, index }">
    <span>{{ index }}: {{ item.name }}</span>
  </template>
</MyComponent>

<!-- MyComponent.vue -->
<script setup lang="ts">
defineProps<{
  items: Array<{ id: number; name: string }>
}>()
</script>

<template>
  <div v-for="(item, index) in items" :key="item.id">
    <slot :item="item" :index="index" />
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

<script setup lang="ts">
const dynamicSlotName = ref('header')
</script>
```

## Provide/Inject

### Provide

```vue
<!-- Parent.vue -->
<script setup lang="ts">
import { provide, ref, readonly } from 'vue'

const theme = ref('light')

provide('theme', readonly(theme))
provide('toggleTheme', () => {
  theme.value = theme.value === 'light' ? 'dark' : 'light'
})
</script>
```

### Inject

```vue
<!-- Child.vue -->
<script setup lang="ts">
import { inject } from 'vue'

const theme = inject<string>('theme', 'light')
const toggleTheme = inject<(() => void)>('toggleTheme')
</script>
```

### Provide/Inject avec Symboles (Type-safe)

```ts
// keys.ts
import type { InjectionKey } from 'vue'

export interface Theme {
  value: 'light' | 'dark'
  toggle: () => void
}

export const ThemeKey: InjectionKey<Theme> = Symbol('theme')
```

```vue
<!-- Provider.vue -->
<script setup lang="ts">
import { provide } from 'vue'
import { ThemeKey } from './keys'

const theme = ref('light')

provide(ThemeKey, {
  value: theme,
  toggle: () => {
    theme.value = theme.value === 'light' ? 'dark' : 'light'
  },
})
</script>

<!-- Consumer.vue -->
<script setup lang="ts">
import { inject } from 'vue'
import { ThemeKey } from './keys'

const theme = inject(ThemeKey)!
// theme.value et theme.toggle sont typés
</script>
```

## Template Refs

### Ref sur Élément DOM

```vue
<script setup lang="ts">
import { ref, onMounted } from 'vue'

const inputRef = ref<HTMLInputElement>()

onMounted(() => {
  inputRef.value?.focus()
})
</script>

<template>
  <input ref="inputRef" />
</template>
```

### Ref sur Composant

```vue
<!-- Parent.vue -->
<script setup lang="ts">
import { ref } from 'vue'
import MyComponent from './MyComponent.vue'

const childRef = ref<InstanceType<typeof MyComponent>>()

function callChildMethod() {
  childRef.value?.doSomething()
}
</script>

<template>
  <MyComponent ref="childRef" />
</template>

<!-- MyComponent.vue -->
<script setup lang="ts">
function doSomething() {
  console.log('Doing something')
}

// Expose aux parents
defineExpose({
  doSomething,
})
</script>
```

## Lifecycle Hooks

```vue
<script setup lang="ts">
import {
  onBeforeMount,
  onMounted,
  onBeforeUpdate,
  onUpdated,
  onBeforeUnmount,
  onUnmounted,
  onActivated,
  onDeactivated,
  onErrorCaptured,
} from 'vue'

onBeforeMount(() => {
  console.log('Before mount')
})

onMounted(() => {
  console.log('Mounted')
})

onBeforeUpdate(() => {
  console.log('Before update')
})

onUpdated(() => {
  console.log('Updated')
})

onBeforeUnmount(() => {
  console.log('Before unmount')
})

onUnmounted(() => {
  console.log('Unmounted')
})

onActivated(() => {
  console.log('Activated (keep-alive)')
})

onDeactivated(() => {
  console.log('Deactivated (keep-alive)')
})

onErrorCaptured((err, instance, info) => {
  console.error('Error captured:', err)
  return false // Propage l'erreur
})
</script>
```

## Async Components

```ts
import { defineAsyncComponent } from 'vue'

// Async component basique
const AsyncComp = defineAsyncComponent(() =>
  import('./components/AsyncComp.vue')
)

// Avec options
const AsyncCompWithOptions = defineAsyncComponent({
  loader: () => import('./components/AsyncComp.vue'),
  loadingComponent: LoadingComponent,
  errorComponent: ErrorComponent,
  delay: 200,
  timeout: 3000,
  suspensible: false,
})
```

### Avec Suspense

```vue
<template>
  <Suspense>
    <template #default>
      <AsyncComponent />
    </template>
    <template #fallback>
      <div>Loading...</div>
    </template>
  </Suspense>
</template>
```

## Component Communication Patterns

### Parent → Child (Props)

```vue
<!-- Parent -->
<Child :message="parentMessage" />

<!-- Child -->
<script setup>
defineProps<{ message: string }>()
</script>
```

### Child → Parent (Emit)

```vue
<!-- Parent -->
<Child @update="handleUpdate" />

<!-- Child -->
<script setup>
const emit = defineEmits<{
  update: [value: string]
}>()

function notify() {
  emit('update', 'new value')
}
</script>
```

### Bidirectional (v-model)

```vue
<!-- Parent -->
<Child v-model:value="data" />

<!-- Child -->
<script setup>
defineProps<{ value: string }>()
const emit = defineEmits<{
  'update:value': [value: string]
}>()
</script>
```

### Sibling (via Parent)

```vue
<!-- Parent -->
<template>
  <Child1 @update="handleUpdate" />
  <Child2 :data="sharedData" />
</template>

<script setup>
const sharedData = ref('')

function handleUpdate(value) {
  sharedData.value = value
}
</script>
```

### Deep Child/Any (Provide/Inject)

```vue
<!-- Ancestor -->
<script setup>
provide('shared', ref('data'))
</script>

<!-- Any descendant -->
<script setup>
const data = inject('shared')
</script>
```

### Any (Store/Pinia)

```ts
// stores/counter.ts
import { defineStore } from 'pinia'

export const useCounterStore = defineStore('counter', {
  state: () => ({ count: 0 }),
  actions: {
    increment() {
      this.count++
    },
  },
})
```

```vue
<!-- Any component -->
<script setup>
import { useCounterStore } from '@/stores/counter'

const counter = useCounterStore()
counter.count++
counter.increment()
</script>
```

## Dynamic Components

```vue
<template>
  <component
    :is="currentComponent"
    :prop="value"
    @event="handleEvent"
  />
</template>

<script setup lang="ts">
import { ref, markRaw } from 'vue'
import ComponentA from './ComponentA.vue'
import ComponentB from './ComponentB.vue'

const currentComponent = markRaw(ComponentA)

function switchComponent() {
  currentComponent.value = ComponentB
}
</script>
```

## Keep-Alive

```vue
<template>
  <KeepAlive :max="10">
    <component :is="currentComponent" />
  </KeepAlive>
</template>
```

## Teleport

```vue
<Teleport to="body">
  <div class="modal">
    Modal content
  </div>
</Teleport>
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

## Best Practices

1. **Props down, events up** - Flux de données unidirectionnel
2. **Typed props/emits** - Toujours utiliser TypeScript
3. **Expose minimal** - N'exposez que ce qui est nécessaire
4. **Fragments** - Utilisez `<template>` pour éviter les wrappers inutiles
5. **Scoped slots** - Préférez les scoped slots pour la flexibilité
6. **v-model** - Utilisez pour les inputs avec état bidirectionnel
7. **Provide/Inject** - Pour les configurations globales, pas les données
