---
name: nuxt-ui
description: This skill should be used when the user asks to "create a Nuxt UI component", "use Nuxt UI", "add a modal", "build a form with Nuxt UI", "implement a table", or works with .vue files using @nuxt/ui. Covers Nuxt UI v4 components, Tailwind Variants theming, forms, modals, tables, and data display.
version: 1.0.0
user-invocable: true
category: frontend
tags: [nuxt, vue, ui, components, tailwind, nuxt-ui]
related-skills: vue-js, shadcn-vue, html-css, design-systems
references: references/overview.md, references/components.md, references/theming.md
versions:
  nuxt: 4.x
  nuxt-ui: 3.x/4.x
license: MIT
---

# Nuxt UI

## Quick Start

Nuxt UI is a UI library for Nuxt 4 built with Tailwind CSS and Headless UI. Install via `npx nuxi@latest module add ui` and start building components.

\`\`\`vue
<script setup lang="ts">
const items = [
  { label: 'Dashboard', icon: 'i-lucide-dashboard' },
  { label: 'Users', icon: 'i-lucide-users' },
]
</script>

<template>
  <UContainer>
    <UNavigationMenu :items="items" />
  </UContainer>
</template>
\`\`\`

## When to Use

Activate this skill when:
- Creating or editing `.vue` files using `@nuxt/ui` components
- Working with `U` prefix components (UButton, UModal, UForm, etc.)
- User mentions "Nuxt UI", "@nuxt/ui", "UButton", "UModal"
- Building forms, modals, tables, or data displays
- Configuring Nuxt UI theming or colors
- Using Tailwind Variants for component styling

## Critical Rules

1. **Nuxt UI Prefix** - All Nuxt UI components use the `U` prefix (UButton, UModal, UForm)
2. **Icon Naming** - Icons use `i-{collection}-{name}` format (e.g., `i-lucide-home`)
3. **Auto-imports** - Components and composables are auto-imported, no manual imports needed
4. **TypeScript** - Nuxt UI has full TypeScript support, use it for better DX
5. **Theme Config** - Configure colors in `nuxt.config.ts` under `ui` key

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | When starting with Nuxt UI |
| **Components** | [components.md](references/components.md) | When using specific components |
| **Theming** | [theming.md](references/theming.md) | When customizing colors/styles |

## Quick Reference

### Button Component

\`\`\`vue
<UButton>Default</UButton>
<UButton color="primary">Primary</UButton>
<UButton variant="soft" icon="i-lucide-plus">Add</UButton>
<UButton size="lg" block>Block Button</UButton>
\`\`\`

### Modal

\`\`\`vue
<script setup lang="ts">
const isOpen = ref(false)
</script>

<template>
  <UButton @click="isOpen = true">Open</UButton>

  <UModal v-model="isOpen">
    <UCard>
      <template #header>Header</template>
      <p>Content</p>
    </UCard>
  </UModal>
</template>
\`\`\`

### Form with Validation

\`\`\`vue
<script setup lang="ts">
const state = reactive({
  email: undefined,
  password: undefined,
})

const validate = (state: any) => {
  const errors = []
  if (!state.email) errors.push({ path: 'email', message: 'Required' })
  return errors
}
</script>

<template>
  <UForm :state="state" :validate="validate">
    <UFormGroup label="Email" name="email">
      <UInput v-model="state.email" type="email" />
    </UFormGroup>

    <UButton type="submit">Submit</UButton>
  </UForm>
</template>
\`\`\`

### Table

\`\`\`vue
<script setup lang="ts">
const columns = [{
  key: 'name',
  label: 'Name'
}, {
  key: 'email',
  label: 'Email'
}]

const people = [{
  id: 1,
  name: 'John Doe',
  email: 'john@example.com'
}]
</script>

<template>
  <UTable :columns="columns" :rows="people" />
</template>
\`\`\`

## Related Skills

- **vue-js**: Vue 3 Composition API fundamentals
- **shadcn-vue**: Alternative component library
- **html-css**: Tailwind CSS utilities
- **design-systems**: Design tokens and consistency
