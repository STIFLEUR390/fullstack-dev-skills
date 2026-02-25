---
name: design-systems
description: This skill should be used when the user asks to "create a design system", "design tokens", "UI consistency", "component variants", "design system documentation", or works on establishing design patterns across components. Covers design tokens, variants, component composition, consistency patterns, and UI/UX principles.
version: 1.0.0
user-invocable: true
category: design
tags: [design-system, tokens, variants, consistency, ui, ux]
related-skills: vue-js, nuxt-ui, shadcn-vue, html-css
references: references/overview.md, references/patterns.md, references/components.md
license: MIT
---

# Design Systems Skill

Guidance for creating and maintaining design systems with design tokens, variants, and consistent UI patterns.

## Quick Start

```ts
// design-system/tokens.ts
export const tokens = {
  colors: {
    primary: { DEFAULT: 'hsl(221 83% 53%)', foreground: 'hsl(0 0% 98%)' },
    secondary: { DEFAULT: 'hsl(210 40% 96%)', foreground: 'hsl(222 47% 11%)' },
  },
  spacing: {
    xs: '0.5rem',   // 8px
    sm: '0.75rem',  // 12px
    md: '1rem',     // 16px
    lg: '1.5rem',   // 24px
    xl: '2rem',     // 32px
  },
  borderRadius: {
    sm: 'calc(var(--radius) - 4px)',
    md: 'calc(var(--radius) - 2px)',
    lg: 'var(--radius)',
  },
}
```

## When to Use

Activate this skill when:
- Creating or organizing design tokens
- Defining component variants (sizes, colors, states)
- Establishing consistency patterns across components
- Building component documentation
- Working with shadcn-vue or Nuxt UI theming
- User mentions "design system", "tokens", "variants", "consistency"

## Critical Rules

1. **Single source of truth** - Design tokens must be defined in one place only
2. **Semantic naming** - Use semantic names (primary, danger) not literal names (blue, red)
3. **Variant consistency** - All interactive components should have the same variants (sm/md/lg, outline/ghost/primary)
4. **Composition over customization** - Build complex UIs from simple components
5. **Document before implement** - Always document tokens and components before using them

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Starting a design system |
| **Patterns** | [patterns.md](references/patterns.md) | Implementing patterns |
| **Components** | [components.md](references/components.md) | Building consistent components |

## Quick Reference

### Token Categories

```ts
// design-system/tokens.ts
export const tokens = {
  // Colors with light/dark mode
  colors: {
    background: 'hsl(0 0% 100%)',
    foreground: 'hsl(222 47% 11%)',
    primary: { DEFAULT: 'hsl(221 83% 53%)', foreground: 'hsl(0 0% 98%)' },
    destructive: { DEFAULT: 'hsl(0 84% 60%)', foreground: 'hsl(0 0% 98%)' },
    muted: { DEFAULT: 'hsl(210 40% 96%)', foreground: 'hsl(215 16% 47%)' },
    accent: { DEFAULT: 'hsl(210 40% 96%)', foreground: 'hsl(222 47% 11%)' },
    border: 'hsl(214 32% 91%)',
    input: 'hsl(214 32% 91%)',
    ring: 'hsl(221 83% 53%)',
  },

  // Typography scale
  fontSize: {
    xs: ['0.75rem', { lineHeight: '1rem' }],
    sm: ['0.875rem', { lineHeight: '1.25rem' }],
    base: ['1rem', { lineHeight: '1.5rem' }],
    lg: ['1.125rem', { lineHeight: '1.75rem' }],
    xl: ['1.25rem', { lineHeight: '1.75rem' }],
  },

  // Spacing scale (8px base)
  spacing: {
    0: '0',
    1: '0.25rem',   // 4px
    2: '0.5rem',    // 8px
    3: '0.75rem',   // 12px
    4: '1rem',      // 16px
    5: '1.25rem',   // 20px
    6: '1.5rem',    // 24px
    8: '2rem',      // 32px
    10: '2.5rem',   // 40px
    12: '3rem',     // 48px
  },

  // Border radius
  borderRadius: {
    none: '0',
    sm: 'calc(var(--radius) - 4px)',
    md: 'calc(var(--radius) - 2px)',
    lg: 'var(--radius)',
    xl: 'calc(var(--radius) + 4px)',
    full: '9999px',
  },

  // Shadows
  shadow: {
    sm: '0 1px 2px 0 rgb(0 0 0 / 0.05)',
    md: '0 4px 6px -1px rgb(0 0 0 / 0.1)',
    lg: '0 10px 15px -3px rgb(0 0 0 / 0.1)',
    xl: '0 20px 25px -5px rgb(0 0 0 / 0.1)',
  },

  // Animation durations
  animation: {
    fast: '150ms',
    base: '200ms',
    slow: '300ms',
  },
}
```

### Component Variants Pattern

```ts
// design-system/variants.ts
import { cva } from 'class-variance-authority'

export const buttonVariants = cva(
  // Base classes - always applied
  'inline-flex items-center justify-center rounded-md text-sm font-medium transition-colors focus-visible:outline-none focus-visible:ring-2 disabled:pointer-events-none disabled:opacity-50',
  {
    variants: {
      // Visual style variant
      variant: {
        default: 'bg-primary text-primary-foreground hover:bg-primary/90',
        destructive: 'bg-destructive text-destructive-foreground hover:bg-destructive/90',
        outline: 'border border-input bg-background hover:bg-accent hover:text-accent-foreground',
        secondary: 'bg-secondary text-secondary-foreground hover:bg-secondary/80',
        ghost: 'hover:bg-accent hover:text-accent-foreground',
        link: 'text-primary underline-offset-4 hover:underline',
      },
      // Size variant
      size: {
        default: 'h-10 px-4 py-2',
        sm: 'h-9 rounded-md px-3',
        lg: 'h-11 rounded-md px-8',
        icon: 'h-10 w-10',
      },
    },
    // Default variants
    defaultVariants: {
      variant: 'default',
      size: 'default',
    },
  }
)
```

### CSS Variables for Theme

```css
/* :root - Light mode (default) */
:root {
  --background: 0 0% 100%;
  --foreground: 222 47% 11%;
  --primary: 221 83% 53%;
  --primary-foreground: 0 0% 98%;
  --secondary: 210 40% 96%;
  --secondary-foreground: 222 47% 11%;
  --muted: 210 40% 96%;
  --muted-foreground: 215 16% 47%;
  --accent: 210 40% 96%;
  --accent-foreground: 222 47% 11%;
  --destructive: 0 84% 60%;
  --destructive-foreground: 0 0% 98%;
  --border: 214 32% 91%;
  --input: 214 32% 91%;
  --ring: 221 83% 53%;
  --radius: 0.5rem;
}

/* Dark mode */
.dark {
  --background: 222 47% 11%;
  --foreground: 210 40% 98%;
  --primary: 217 91% 60%;
  --primary-foreground: 0 0% 98%;
  --secondary: 217 33% 17%;
  --secondary-foreground: 210 40% 98%;
  --muted: 217 33% 17%;
  --muted-foreground: 215 20% 65%;
  --accent: 217 33% 17%;
  --accent-foreground: 210 40% 98%;
  --destructive: 0 62% 30%;
  --destructive-foreground: 210 40% 98%;
  --border: 217 33% 17%;
  --input: 217 33% 17%;
  --ring: 224 76% 48%;
}
```

### Composable Components

```vue
<!-- Button.vue - Base button with variants -->
<script setup lang="ts">
import { cva, type VariantProps } from 'class-variance-authority'

const buttonVariants = cva(
  'inline-flex items-center justify-center rounded-md font-medium transition-colors',
  {
    variants: {
      variant: {
        default: 'bg-primary text-primary-foreground',
        ghost: 'hover:bg-accent',
        outline: 'border border-input',
      },
      size: {
        sm: 'h-8 px-3 text-sm',
        md: 'h-10 px-4',
        lg: 'h-12 px-6 text-lg',
      },
    },
    defaultVariants: {
      variant: 'default',
      size: 'md',
    },
  }
)

interface Props {
  variant?: VariantProps<typeof buttonVariants>['variant']
  size?: VariantProps<typeof buttonVariants>['size']
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'default',
  size: 'md',
})
</script>

<template>
  <button :class="buttonVariants({ variant: props.variant, size: props.size })">
    <slot />
  </button>
</template>
```

## Related Skills

- **vue-js**: Vue composition API for components
- **nuxt-ui**: Pre-built component library
- **shadcn-vue**: Alternative component library with variants
- **html-css**: Tailwind CSS utilities
