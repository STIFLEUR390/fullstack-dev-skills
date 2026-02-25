---
name: nuxt-ui
description: This skill should be used when the user asks to "create a Nuxt UI component", "use Nuxt UI button", "Nuxt UI form", "Nuxt UI modal", "Nuxt UI table", or works with Nuxt UI components in a Nuxt 3+ project. Covers Nuxt UI v4 components with Tailwind Variants theming, forms, modals, tables, dashboards, and data display.
version: 1.0.0
user-invocable: true
category: frontend
tags: [nuxt, vue, ui, components, tailwind, dashboard]
related-skills: vue-js, nuxt, shadcn-vue, html-css
references: references/overview.md, references/components.md, references/theming.md, references/forms.md
versions:
  nuxt-ui: "4.0"
  nuxt: "3.x"
  vue: "3.x"
license: MIT
---

# Nuxt UI Component Skill

Progressive guidance for Nuxt UI v4 components with Tailwind Variants theming.

## Quick Start

```vue
<template>
  <UContainer>
    <UPage>
      <UPageHeader title="Welcome" />
      <UPageBody>
        <UButton>Click me</UButton>
      </UPageBody>
    </UPage>
  </UContainer>
</template>
```

## When to Use

Activate this skill when:
- Creating or editing `.vue` files in a Nuxt project with Nuxt UI
- Using Nuxt UI components (UButton, UForm, UModal, UTable, etc.)
- Working with Nuxt UI theming and variants
- Building dashboards with Nuxt UI
- Creating forms with validation
- Displaying data with tables, lists, or cards
- User mentions "Nuxt UI", "UButton", "UForm", "UTable"

## Critical Rules

1. **Prefixed components** - All Nuxt UI components start with `U` (UButton, UForm, UModal)
2. **Tailwind Variants** - Use variant API for styling (color, size, variant props)
3. **Form validation** - Use UForm with zod schemas for validation
4. **Modals/Drawers** - Use `v-model` for state management
5. **MCP for docs** - Use Nuxt UI MCP for up-to-date component docs

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Starting with Nuxt UI |
| **Components** | [components.md](references/components.md) | Finding the right component |
| **Theming** | [theming.md](references/theming.md) | Customizing colors and styles |
| **Forms** | [forms.md](references/forms.md) | Building forms with validation |

### Component Categories

| Category | Components | Example |
|----------|-----------|---------|
| **Form** | Form, Input, Select, Checkbox, Radio, Switch, Slider | Form validation |
| **Data** | Table, Accordion, Carousel, Timeline, Tree, Empty | Data display |
| **Overlay** | Modal, Slideover, Drawer, Popover, DropdownMenu, ContextMenu | Popups |
| **Navigation** | NavigationMenu, Tabs, Breadcrumb, Pagination, Link | Navigation |
| **Dashboard** | DashboardSidebar, DashboardNavbar, DashboardPanel | Admin panels |
| **Layout** | App, Container, Header, Footer, Main, Page | Layout structure |
| **Chat** | ChatMessages, ChatPrompt, ChatPalette | AI chat interfaces |
| **Editor** | Editor, EditorToolbar, EditorMentionMenu | Rich text editing |

## Quick Reference

### Common Components

```vue
<!-- Button -->
<UButton color="primary" variant="solid" size="md">
  Click me
</UButton>

<!-- Form with validation -->
<UForm :state="state" :schema="schema" @submit="onSubmit">
  <UInput v-model="state.email" label="Email" />
  <UButton type="submit">Submit</UButton>
</UForm>

<!-- Modal -->
<UModal v-model="isOpen">
  <UCard>
    <template #header>Title</template>
    <p>Content</p>
  </UCard>
</UModal>

<!-- Table -->
<UTable :rows="rows" :columns="columns" />

<!-- Badge -->
<UBadge color="green" variant="subtle">Active</UBadge>

<!-- Card -->
<UCard>
  <template #header>Title</template>
  <p>Content</p>
  <template #footer>Footer</template>
</UCard>
```

### Theming

```vue
<!-- Custom color -->
<UButton color="my-custom" />

<!-- Variant -->
<UButton variant="soft" />
<UButton variant="outline" />
<UButton variant="ghost" />

<!-- Size -->
<UButton size="xs" />
<UButton size="sm" />
<UButton size="md" />
<UButton size="lg" />
<UButton size="xl" />
```

### Dashboard Layout

```vue
<template>
  <UDashboardPage>
    <UDashboardPanel>
      <UDashboardSidebar />
    </UDashboardPanel>
    <UDashboardPanel>
      <UDashboardNavbar />
      <UDashboardToolbar />
    </UDashboardPanel>
  </UDashboardPage>
</template>
```

## Nuxt UI MCP Integration

This skill uses the Nuxt UI MCP server to fetch up-to-date documentation:

**Available MCP tools:**
- `mcp__nuxt-ui-remote__list-components` - List all components
- `mcp__nuxt-ui-remote__get-component` - Get component documentation
- `mcp__nuxt-ui-remote__get-component-metadata` - Get component props/slots/events
- `mcp__nuxt-ui-remote__list-examples` - List code examples
- `mcp__nuxt-ui-remote__get-example` - Get specific example

**When fetching docs:**
1. Use `list-components` to find the component
2. Use `get-component` for full documentation
3. Use `get-component-metadata` for API reference

## Token Efficiency

Main skill: ~400 tokens. Each reference: ~800-1500 tokens. Only load relevant references.

## Related Skills

- **vue-js**: Vue 3 Composition API and reactivity
- **nuxt**: Nuxt 3/4 server-side features
- **shadcn-vue**: Alternative component library
- **html-css**: HTML5 and CSS3 patterns
