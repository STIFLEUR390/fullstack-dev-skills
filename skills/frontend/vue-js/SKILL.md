---
name: vue-js
description: This skill should be used when the user asks to "create a Vue component", "Vue 3 composable", "Vue reactivity", "computed properties", "Vue props", or works with .vue files in a Vue 3+ project. Covers Vue 3 Composition API, composables, reactivity system, components, props, emits, slots, and VueUse utilities.
version: 1.0.0
user-invocable: true
category: frontend
tags: [vue, vue3, composition-api, composables, reactivity]
related-skills: nuxt-ui, nuxt, shadcn-vue, html-css
references: references/composition-api.md, references/composables.md, references/reactivity.md, references/components.md
versions:
  vue: "3.4"
  nuxt: "3.x"
license: MIT
---

# Vue 3 Composition API Skill

Progressive guidance for Vue 3 with Composition API, reactivity, and composables.

## Quick Start

```vue
<script setup lang="ts">
import { ref, computed } from 'vue'

const count = ref(0)
const doubled = computed(() => count.value * 2)

function increment() {
  count.value++
}
</script>

<template>
  <button @click="increment">{{ count }} x 2 = {{ doubled }}</button>
</template>
```

## When to Use

Activate this skill when:
- Creating or editing `.vue` files (Vue 3 Single File Components)
- Using Composition API (`<script setup>`)
- Creating composables (reusable logic)
- Working with reactivity (ref, reactive, computed, watch)
- Defining props and emits
- Using slots
- User mentions "Vue", "composable", "ref", "reactive", "computed"

## Critical Rules

1. **`<script setup>`** - Use script setup for all new components (simpler, less boilerplate)
2. **`.value` access** - Always use `.value` when accessing refs in JavaScript (not in template)
3. **`toRefs()`** - Use when destructuring reactive objects to preserve reactivity
4. **Computed over methods** - Use `computed()` for derived state, methods for actions
5. **Typing props** - Always type props with `defineProps<T>()` or runtime declaration

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Composition API** | [composition-api.md](references/composition-api.md) | New to script setup |
| **Composables** | [composables.md](references/composables.md) | Creating reusable logic |
| **Reactivity** | [reactivity.md](references/reactivity.md) | Understanding ref vs reactive |
| **Components** | [components.md](references/components.md) | Props, emits, slots |

### Quick Templates

| Pattern | Example |
|---------|---------|
| Ref | `const count = ref(0)` |
| Reactive | `const state = reactive({ count: 0 })` |
| Computed | `const doubled = computed(() => count.value * 2)` |
| Watch | `watch(count, (newVal) => {})` |
| Composable | `function useMouse() { const x = ref(0); return { x } }` |

## Quick Reference

### Script Setup Basics

```vue
<script setup lang="ts">
import { ref, computed, watch, onMounted } from 'vue'

// Props
const props = defineProps<{
  title: string
  count?: number
}>()

// Emits
const emit = defineEmits<{
  update: [value: string]
  delete: [id: number]
}>()

// Reactive state
const count = ref(props.count ?? 0)
const user = reactive({ name: 'John', age: 30 })

// Computed
const doubleCount = computed(() => count.value * 2)

// Watch
watch(count, (newVal, oldVal) => {
  console.log(`Count changed from ${oldVal} to ${newVal}`)
})

// Lifecycle
onMounted(() => {
  console.log('Component mounted')
})

// Methods
function increment() {
  count.value++
  emit('update', count.value.toString())
}
</script>

<template>
  <div>
    <h1>{{ title }}</h1>
    <p>Count: {{ count }}</p>
    <p>Double: {{ doubleCount }}</p>
    <button @click="increment">Increment</button>
  </div>
</template>
```

### Composable Pattern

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

  onMounted(() => window.addEventListener('mousemove', update))
  onUnmounted(() => window.removeEventListener('mousemove', update))

  return { x, y }
}

// Usage in component
<script setup lang="ts">
const { x, y } = useMouse()
</script>
```

### Props and Emits

```vue
<script setup lang="ts">
// Props with TypeScript
interface Props {
  title: string
  items: string[]
  active?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  active: false
})

// Emits with TypeScript
interface Emits {
  submit: [value: string]
  cancel: []
}

const emit = defineEmits<Emits>()
</script>
```

### Slots

```vue
<!-- Parent -->
<MyComponent>
  <template #default>Content</template>
  <template #header>Header</template>
  <template #footer>Footer</template>
  <template #item="{ item }">{{ item.name }}</template>
</MyComponent>

<!-- Child -->
<template>
  <div>
    <slot name="header" />
    <slot />
    <slot name="footer" />
    <slot name="item" v-for="item in items" :item="item" />
  </div>
</template>
```

### Provide/Inject

```vue
<!-- Parent -->
<script setup lang="ts">
import { provide } from 'vue'

provide('theme', 'dark')
provide('user', reactive({ name: 'John' }))
</script>

<!-- Child -->
<script setup lang="ts">
import { inject } from 'vue'

const theme = inject<string>('theme')
const user = inject('user')
</script>
```

## VueUse Integration

VueUse is a collection of Vue Composition Utilities.

```ts
import {
  useLocalStorage,
  useMouse,
  useEventListener,
  useAsyncState,
  useFetch,
  debouncedWatch,
} from '@vueuse/core'

// Local storage
const theme = useLocalStorage('theme', 'light')

// Mouse position
const { x, y } = useMouse()

// Event listener
useEventListener(document, 'keydown', (e) => {
  if (e.key === 'Escape') close()
})

// Async state
const { state, isLoading, error } = useAsyncState(
  fetch('/api/data').then(r => r.json()),
  { data: null }
)

// Fetch
const { data, pending, error } = await useFetch('/api/data')

// Debounced watch
debouncedWatch(
  source,
  (value) => { /* ... */ },
  { debounce: 500 }
)
```

## Token Efficiency

Main skill: ~400 tokens. Each reference: ~800-1500 tokens.

## Related Skills

- **nuxt-ui**: Nuxt UI components
- **nuxt**: Nuxt framework features
- **shadcn-vue**: Alternative component library
