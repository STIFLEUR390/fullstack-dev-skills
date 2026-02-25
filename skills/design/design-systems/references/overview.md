# Design Systems - Vue d'Ensemble

Guide des design systems, design tokens et variantes pour des UI cohérents.

## Qu'est-ce qu'un Design System ?

Un design system est une collection de composants réutilisables, guidés par des normes claires, qui peuvent être assemblés pour construire n'importe quelle application.

### Bénéfices

- **Cohérence visuelle** - Même look & feel à travers toute l'application
- **Efficacité** - Composants pré-construits, pas besoin de réinventer
- **Maintenabilité** - Changements centralisés, propagés partout
- **Accessibilité** - Standards WCAG appliqués uniformément
- **Collaboration** - Designers et développeurs parlent le même langage

## Design Tokens

Les design tokens sont les décisions de design de base stockées comme variables.

### Catégories de Tokens

```ts
// design-system/tokens.ts
export const tokens = {
  // Couleurs - système HSL pour thématisation facile
  colors: {
    // Palette sémantique
    background: 'hsl(0 0% 100%)',
    foreground: 'hsl(222 47% 11%)',
    primary: 'hsl(221 83% 53%)',
    secondary: 'hsl(210 40% 96%)',
    accent: 'hsl(210 40% 96%)',
    muted: 'hsl(210 40% 96%)',
    destructive: 'hsl(0 84% 60%)',
    border: 'hsl(214 32% 91%)',
    input: 'hsl(214 32% 91%)',
    ring: 'hsl(221 83% 53%)',
  },

  // Typographie - échelle modulaire (major third 1.250)
  fontSize: {
    xs: ['0.75rem', { lineHeight: '1rem' }],      // 12px
    sm: ['0.875rem', { lineHeight: '1.25rem' }],   // 14px
    base: ['1rem', { lineHeight: '1.5rem' }],      // 16px
    lg: ['1.125rem', { lineHeight: '1.75rem' }],   // 18px
    xl: ['1.25rem', { lineHeight: '1.75rem' }],    // 20px
    '2xl': ['1.5rem', { lineHeight: '2rem' }],     // 24px
    '3xl': ['1.875rem', { lineHeight: '2.25rem' }], // 30px
    '4xl': ['2.25rem', { lineHeight: '2.5rem' }],   // 36px
  },

  // Espacement - échelle de 4px (base 8px)
  spacing: {
    0: '0',
    0.5: '0.125rem',   // 2px
    1: '0.25rem',      // 4px
    2: '0.5rem',       // 8px
    3: '0.75rem',      // 12px
    4: '1rem',         // 16px
    5: '1.25rem',      // 20px
    6: '1.5rem',       // 24px
    8: '2rem',         // 32px
    10: '2.5rem',      // 40px
    12: '3rem',        // 48px
    16: '4rem',        // 64px
    20: '5rem',        // 80px
    24: '6rem',        // 96px
  },

  // Border radius
  borderRadius: {
    none: '0',
    sm: 'calc(var(--radius) - 4px)',
    DEFAULT: 'var(--radius)',
    md: 'calc(var(--radius) - 2px)',
    lg: 'var(--radius)',
    xl: 'calc(var(--radius) + 4px)',
    full: '9999px',
  },

  // Ombres
  boxShadow: {
    sm: '0 1px 2px 0 rgb(0 0 0 / 0.05)',
    DEFAULT: '0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1)',
    md: '0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1)',
    lg: '0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1)',
    xl: '0 20px 25px -5px rgb(0 0 0 / 0.1), 0 8px 10px -6px rgb(0 0 0 / 0.1)',
  },

  // Animation
  transitionDuration: {
    DEFAULT: '150ms',
    75: '75ms',
    100: '100ms',
    150: '150ms',
    200: '200ms',
    300: '300ms',
    500: '500ms',
    700: '700ms',
  },

  // Z-index layers
  zIndex: {
    dropdown: 1000,
    sticky: 1020,
    fixed: 1030,
    modalBackdrop: 1040,
    modal: 1050,
    popover: 1060,
    tooltip: 1070,
  },
}
```

## Variantes de Composants

Les variantes permettent aux composants d'avoir différents styles tout en gardant la cohérence.

### Structure de Variante

```ts
// Variante standard pour tous les composants interactifs
{
  variant: 'default' | 'outline' | 'ghost' | 'destructive',
  size: 'sm' | 'md' | 'lg' | 'xl',
  state: 'default' | 'hover' | 'active' | 'disabled'
}
```

### Variantes Standards

```ts
// Variantes visuelles
const variants = {
  // Primary - action principale
  primary: 'bg-primary text-primary-foreground hover:bg-primary/90',

  // Secondary - action secondaire
  secondary: 'bg-secondary text-secondary-foreground hover:bg-secondary/80',

  // Outline - bordure visible
  outline: 'border border-input bg-background hover:bg-accent hover:text-accent-foreground',

  // Ghost - transparent avec hover
  ghost: 'hover:bg-accent hover:text-accent-foreground',

  // Destructive - action destructive
  destructive: 'bg-destructive text-destructive-foreground hover:bg-destructive/90',

  // Link - style lien
  link: 'text-primary underline-offset-4 hover:underline',
}

// Variantes de taille
const sizes = {
  sm: 'h-8 px-3 text-sm',
  md: 'h-10 px-4 py-2',
  lg: 'h-12 px-8 text-lg',
  xl: 'h-14 px-10 text-xl',
}
```

## Thématisation

### Light / Dark Mode

```css
/* :root - Light mode (default) */
:root {
  --background: 0 0% 100%;
  --foreground: 222 47% 11%;

  --card: 0 0% 100%;
  --card-foreground: 222 47% 11%;

  --popover: 0 0% 100%;
  --popover-foreground: 222 47% 11%;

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

  --card: 222 47% 11%;
  --card-foreground: 210 40% 98%;

  --popover: 222 47% 11%;
  --popover-foreground: 210 40% 98%;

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

## Composants de Base

### Structure de Composant

```vue
<script setup lang="ts">
import { cva, type VariantProps } from 'class-variance-authority'

// Définition des variantes
const buttonVariants = cva(
  // Classes de base - toujours appliquées
  'inline-flex items-center justify-center rounded-md font-medium transition-colors focus-visible:outline-none focus-visible:ring-2 disabled:pointer-events-none disabled:opacity-50',
  {
    variants: {
      variant: {
        default: 'bg-primary text-primary-foreground',
        destructive: 'bg-destructive text-destructive-foreground',
        outline: 'border border-input',
        ghost: 'hover:bg-accent',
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
  disabled?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  variant: 'default',
  size: 'md',
  disabled: false,
})
</script>

<template>
  <button
    :class="buttonVariants({ variant: props.variant, size: props.size })"
    :disabled="disabled"
  >
    <slot />
  </button>
</template>
```

## Guidelines

### Nommage Sémantique

```ts
// ❌ Mauvais - nommage littéral
const colors = {
  blue: 'hsl(221 83% 53%)',
  red: 'hsl(0 84% 60%)',
  gray: 'hsl(210 40% 96%)',
}

// ✅ Bon - nommage sémantique
const colors = {
  primary: 'hsl(221 83% 53%)',
  destructive: 'hsl(0 84% 60%)',
  muted: 'hsl(210 40% 96%)',
}
```

### Composition de Composants

```vue
<!-- Construire des UIs complexes à partir de composants simples -->
<template>
  <Card>
    <CardHeader>
      <CardTitle>User Profile</CardTitle>
      <CardDescription>Manage your account settings</CardDescription>
    </CardHeader>
    <CardContent>
      <form class="flex flex-col gap-4">
        <FormItem>
          <FormLabel>Name</FormLabel>
          <Input />
        </FormItem>
        <FormItem>
          <FormLabel>Email</FormLabel>
          <Input type="email" />
        </FormItem>
        <Button type="submit">Save Changes</Button>
      </form>
    </CardContent>
  </Card>
</template>
```

## Prochaines Étapes

- Voir [patterns.md](patterns.md) pour les patterns avancés
- Voir [components.md](components.md) pour les composants standards
