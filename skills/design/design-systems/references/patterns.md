# Design Systems - Patterns

Patterns de design system et meilleures pratiques.

## Pattern de Variante

Tous les composants interactifs doivent suivre le même pattern de variantes.

### Structure Standard

```ts
import { cva, type VariantProps } from 'class-variance-authority'

export const buttonVariants = cva(
  // Classes de base - toujours appliquées
  'inline-flex items-center justify-center rounded-md font-medium transition-colors',
  {
    variants: {
      // Variant visuel
      variant: {
        default: 'bg-primary text-primary-foreground hover:bg-primary/90',
        destructive: 'bg-destructive text-destructive-foreground hover:bg-destructive/90',
        outline: 'border border-input bg-background hover:bg-accent hover:text-accent-foreground',
        secondary: 'bg-secondary text-secondary-foreground hover:bg-secondary/80',
        ghost: 'hover:bg-accent hover:text-accent-foreground',
        link: 'text-primary underline-offset-4 hover:underline',
      },
      // Taille
      size: {
        default: 'h-10 px-4 py-2',
        sm: 'h-9 rounded-md px-3',
        lg: 'h-11 rounded-md px-8',
        icon: 'h-10 w-10',
      },
    },
    // Variantes par défaut
    defaultVariants: {
      variant: 'default',
      size: 'default',
    },
  }
)

// Type pour les props
export type ButtonVariants = VariantProps<typeof buttonVariants>
```

### Variantes par Type de Composant

| Composant | Variantes | Tailles |
|-----------|-----------|---------|
| Button | default, destructive, outline, secondary, ghost, link | sm, md, lg, icon |
| Input | default, error | sm, md, lg |
| Card | default, outlined, elevated | - |
| Alert | default, destructive, warning | - |
| Badge | default, destructive, outline, secondary | sm, md, lg |

## Pattern de Composition

Les composants complexes doivent être composés de composants simples.

### Exemple - Form Field

```vue
<!-- FormField.vue - Wrapper composé -->
<template>
  <div :class="cn('space-y-2', $attrs.class)">
    <FormItem v-slot="{ error }">
      <FormLabel v-if="label">{{ label }}</FormLabel>
      <FormControl>
        <slot :error="error" />
      </FormControl>
      <FormDescription v-if="description">
        {{ description }}
      </FormDescription>
      <FormMessage />
    </FormItem>
  </div>
</template>

<!-- Utilisation -->
<FormField label="Email" description="We'll never share your email">
  <template #default="{ error }">
    <Input
      type="email"
      :class="error && 'border-destructive'"
      placeholder="email@example.com"
    />
  </template>
</FormField>
```

## Pattern d'États

### États Standards

```ts
// États applicables à tous les composants interactifs
interface ComponentStates {
  // États visuels
  disabled: boolean    // Désactivé, non interactif
  loading: boolean     // En cours de chargement
  error: boolean       // État d'erreur
  success: boolean     // État de succès
  warning: boolean     // État d'avertissement

  // États d'interaction
  hover: boolean       // Souris au-dessus
  focus: boolean       // Élément focalisé
  active: boolean      // Élément actif (pressé)
}
```

### Implémentation d'États

```vue
<script setup lang="ts">
interface Props {
  disabled?: boolean
  loading?: boolean
  error?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  disabled: false,
  loading: false,
  error: false,
})

const isDisabled = computed(() => props.disabled || props.loading)
const buttonClass = computed(() => [
  'base-classes',
  props.error && 'border-destructive',
  props.loading && 'opacity-70 cursor-not-allowed',
  isDisabled.value && 'pointer-events-none opacity-50',
])
</script>

<template>
  <button :class="buttonClass" :disabled="isDisabled">
    <Spinner v-if="loading" />
    <slot v-else />
  </button>
</template>
```

## Pattern de Slot

Les composants doivent accepter des slots pour la personnalisation.

### Slots Standards

```vue
<script setup lang="ts">
// Slots à implémenter pour les composants complexes
interface ComponentSlots {
  // Slots par défaut
  default?: () => void

  // Slots nommés
  header?: () => void
  footer?: () => void
  actions?: () => void

  // Slots avec contexte
  item?: (props: { item: T, index: number }) => void
  empty?: () => void
  loading?: () => void
}
</script>

<!-- Card avec slots -->
<template>
  <div class="rounded-lg border bg-card p-6">
    <slot name="header">
      <div class="flex items-center justify-between">
        <h3 class="text-lg font-semibold">{{ title }}</h3>
        <slot name="actions" />
      </div>
    </slot>

    <div class="mt-4">
      <slot />
    </div>

    <div v-if="$slots.footer" class="mt-4 border-t pt-4">
      <slot name="footer" />
    </div>
  </div>
</template>
```

## Pattern de Thème

### Classes de Thème

```ts
// Classes utilitaires pour le thème
export const themeClasses = {
  // Background
  bg: {
    background: 'bg-background',
    card: 'bg-card',
    popover: 'bg-popover',
    primary: 'bg-primary',
    secondary: 'bg-secondary',
    muted: 'bg-muted',
    accent: 'bg-accent',
    destructive: 'bg-destructive',
  },

  // Texte
  text: {
    foreground: 'text-foreground',
    'card-foreground': 'text-card-foreground',
    'popover-foreground': 'text-popover-foreground',
    'primary-foreground': 'text-primary-foreground',
    'secondary-foreground': 'text-secondary-foreground',
    'muted-foreground': 'text-muted-foreground',
    'accent-foreground': 'text-accent-foreground',
    'destructive-foreground': 'text-destructive-foreground',
  },

  // Bordure
  border: {
    DEFAULT: 'border-border',
    input: 'border-input',
  },

  // Ring (focus)
  ring: 'ring-ring',
}
```

### CSS Variables

```css
/* Utilisation des variables CSS */
.component {
  background-color: hsl(var(--background));
  color: hsl(var(--foreground));
  border: 1px solid hsl(var(--border));
}

.component:hover {
  background-color: hsl(var(--accent));
  color: hsl(var(--accent-foreground));
}

.component:focus-visible {
  outline: 2px solid hsl(var(--ring));
  outline-offset: 2px;
}
```

## Patterns Anti

### À Éviter

```vue
<!-- ❌ Éviter - Styles codés en dur -->
<template>
  <button class="bg-blue-500 text-white px-4 py-2 rounded">
    Click me
  </button>
</template>

<!-- ✅ Préférer - Classes sémantiques -->
<template>
  <Button variant="primary" size="md">Click me</Button>
</template>

<!-- ❌ Éviter - Variantes personnalisées non standard -->
<template>
  <button class="bg-purple-600 hover:bg-purple-700 ...">
    Custom button
  </button>
</template>

<!-- ✅ Préférer - Étendre le système -->
<template>
  <Button :class="customClass">Custom button</Button>
</template>
```

## Héritage et Composition

```ts
// Étendre des variantes existantes
export const ghostButtonVariants = cva(
  // Réutiliser les variantes de base
  buttonVariants.base,
  {
    variants: {
      variant: {
        ghost: buttonVariants.variants.variant.ghost,
        ghostDanger: 'hover:bg-destructive hover:text-destructive-foreground',
      },
      size: buttonVariants.variants.size,
    },
  }
)
```

## Accessibilité

### États Focus

```css
/* Focus visible - uniquement pour navigation au clavier */
.focus-visible\:ring-2:focus-visible {
  outline: 2px solid hsl(var(--ring));
  outline-offset: 2px;
}

/* Focus - toujours visible (pour éléments focusables uniquement */
.focus\:ring-2:focus {
  outline: 2px solid hsl(var(--ring));
  outline-offset: 2px;
}
```

### Contraste

```ts
// Utiliser des couleurs avec contraste suffisant (WCAG AA)
const colors = {
  // Texte sur fond clair: ratio minimum 4.5:1
  foreground: 'hsl(222 47% 11%)',  // Noir/gris foncé

  // Texte sur fond foncé: ratio minimum 4.5:1
  'dark-foreground': 'hsl(210 40% 98%)', // Blanc/gris clair
}
```

## Responsive

```ts
// Breakpoints standard
const breakpoints = {
  sm: '640px',
  md: '768px',
  lg: '1024px',
  xl: '1280px',
  '2xl': '1536px',
}

// Utilisation dans les composants
const responsiveClasses = {
  padding: 'p-4 md:p-6 lg:p-8',
  text: 'text-sm md:text-base lg:text-lg',
  grid: 'grid-cols-1 md:grid-cols-2 lg:grid-cols-3',
}
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les concepts de base
- Voir [components.md](components.md) pour les composants standards
