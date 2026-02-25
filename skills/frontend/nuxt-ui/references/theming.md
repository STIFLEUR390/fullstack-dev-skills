# Nuxt UI Theming

Guide pour personnaliser l'apparence des composants Nuxt UI.

## Configuration Globale

### app.config.ts

```ts
// app.config.ts
export default defineAppConfig({
  ui: {
    // Couleur primaire
    primary: 'red',
    primaryYellow: 'yellow',
    primaryGreen: 'green',

    // Couleur gray (pour neutre)
    gray: 'slate', // 'slate' | 'cool' | 'zinc' | 'neutral' | 'stone'

    // Configuration du mode couleur
    colors: {
      primary: {
        50: '#fef2f2',
        100: '#fee2e2',
        200: '#fecaca',
        300: '#fca5a5',
        400: '#f87171',
        500: '#ef4444',
        600: '#dc2626',
        700: '#b91c1c',
        800: '#991b1b',
        900: '#7f1d1d',
        950: '#450a0a',
      }
    }
  }
})
```

## Couleurs Disponibles

### Couleurs Primaires

- `red`
- `orange`
- `amber`
- `yellow`
- `lime`
- `green`
- `emerald`
- `teal`
- `cyan`
- `sky`
- `blue`
- `indigo`
- `violet`
- `purple`
- `fuchsia`
- `pink`
- `rose`

### Couleurs Gray

- `slate` (par défaut)
- `cool`
- `zinc`
- `neutral`
- `stone`

### Couleurs Sémantiques

- `primary`
- `secondary`
- `accent`
- `neutral`
- `info`
- `success`
- `warning`
- `error`

## Variants

### Variantes Disponibles

```vue
<UButton variant="solid">Solid</UButton>
<UButton variant="soft">Soft</UButton>
<UButton variant="outline">Outline</UButton>
<UButton variant="subtle">Subtle</UButton>
<UButton variant="ghost">Ghost</UButton>
<UButton variant="link">Link</UButton>
```

### Description des Variants

| Variant | Description |
|---------|-------------|
| `solid` | Fond coloré, texte blanc |
| `soft` | Fond pastel, texte coloré |
| `outline` | Bordure colorée, fond transparent |
| `subtle` | Fond gris, texte gris |
| `ghost` | Transparent, hover grisé |
| `link` | Style lien texte |

## Tailles

### Tailles Disponibles

```vue
<UButton size="2xs">2XS</UButton>
<UButton size="xs">XS</UButton>
<UButton size="sm">SM</UButton>
<UButton size="md">MD</UButton>
<UButton size="lg">LG</UButton>
<UButton size="xl">XL</UButton>
```

## Personnalisation par Composant

### Surcharge de Style

```ts
// app.config.ts
export default defineAppConfig({
  ui: {
    button: {
      base: 'inline-flex items-center justify-center',
      rounded: 'rounded-md',
      font: 'font-medium',
      size: {
        xs: 'text-xs px-2 py-1',
        sm: 'text-sm px-3 py-1.5',
        md: 'text-sm px-4 py-2',
        lg: 'text-base px-5 py-2.5',
        xl: 'text-lg px-6 py-3',
      },
      color: {
        primary: {
          solid: 'bg-primary-500 hover:bg-primary-600 text-white',
          soft: 'bg-primary-100 text-primary-700',
          outline: 'border-primary-500 text-primary-500',
          ghost: 'hover:bg-primary-50 text-primary-500',
          link: 'text-primary-500 hover:text-primary-600',
        }
      }
    }
  }
})
```

### Personnalisation Card

```ts
export default defineAppConfig({
  ui: {
    card: {
      base: '',
      rounded: 'rounded-lg',
      divide: 'divide-y divide-gray-200 dark:divide-gray-800',
      container: 'bg-white dark:bg-gray-900',
      body: {
        base: '',
        padding: 'p-4',
      },
      header: {
        base: '',
        padding: 'px-4 py-3',
      },
      footer: {
        base: '',
        padding: 'px-4 py-3',
      }
    }
  }
})
```

### Personnalisation Form

```ts
export default defineAppConfig({
  ui: {
    form: {
      field: {
        base: '',
        label: 'block text-sm font-medium text-gray-700 dark:text-gray-200 mb-1',
        description: 'text-sm text-gray-500 dark:text-gray-400 mt-1',
        error: 'text-sm text-red-500 dark:text-red-400 mt-1',
        hint: 'text-sm text-gray-500 dark:text-gray-400 mt-1',
        help: 'text-sm text-gray-500 dark:text-gray-400 mt-1',
      }
    },
    input: {
      base: 'block w-full',
      rounded: 'rounded-md',
      placeholder: 'placeholder-gray-400 dark:placeholder-gray-500',
      color: {
        white: {
          base: 'border-gray-300 dark:border-gray-700 focus:border-primary-500 focus:ring-primary-500 dark:focus:border-primary-400 dark:focus:ring-primary-400',
        }
      }
    }
  }
})
```

## Thème Dark

### Configuration Dark Mode

```ts
// nuxt.config.ts
export default defineNuxtConfig({
  modules: ['@nuxt/ui'],
  colorMode: {
    classSuffix: '',
  }
})
```

### Styles Dark Personnalisés

```vue
<template>
  <UButton
    class="dark:bg-primary-600 dark:hover:bg-primary-700"
  >
    Custom Dark
  </UButton>
</template>
```

## CSS Variables

Nuxt UI utilise des CSS variables pour le thème. Vous pouvez les surcharger :

```css
/* app.vue */
<style>
:root {
  --color-primary-50: #fef2f2;
  --color-primary-500: #ef4444;
  --color-primary-900: #7f1d1d;
}

.dark {
  --color-primary-50: #450a0a;
  --color-primary-500: #ef4444;
  --color-primary-900: #fef2f2;
}
</style>
```

## Icons

### Configuration Icons

Nuxt UI utilise Heroicons par défaut, mais supporte Iconify.

```vue
<!-- Heroicons (par défaut) -->
<UButton icon="i-heroicons-star" />

<!-- Iconify -->
<UButton icon="i-mdi-home" />
<UButton icon="i-logos-vue" />

<!-- Custom -->
<UButton icon="i-custom-my-icon" />
```

### Personnalisation des Icons Par Défaut

```ts
// app.config.ts
export default defineAppConfig({
  ui: {
    menu: {
      icon: {
        base: 'w-5 h-5',
        active: 'text-primary-500',
        inactive: 'text-gray-400 dark:text-gray-500'
      }
    }
  }
})
```

## Animations

### Transitions

```vue
<Transition
  enter-active-class="transition duration-200 ease-out"
  enter-from-class="transform scale-95 opacity-0"
  enter-to-class="transform scale-100 opacity-100"
  leave-active-class="transition duration-150 ease-in"
  leave-from-class="transform scale-100 opacity-100"
  leave-to-class="transform scale-95 opacity-0"
>
  <div v-if="show">Content</div>
</Transition>
```

## Exemple Complet

```ts
// app.config.ts
export default defineAppConfig({
  ui: {
    primary: 'green',
    gray: 'slate',
    colors: {
      primary: {
        50: '#f0fdf4',
        100: '#dcfce7',
        200: '#bbf7d0',
        300: '#86efac',
        400: '#4ade80',
        500: '#22c55e',
        600: '#16a34a',
        700: '#15803d',
        800: '#166534',
        900: '#14532d',
        950: '#052e16',
      }
    }
  }
})
```

## Ressources

- [Nuxt UI Theming](https://ui.nuxt.com/theming)
- [Tailwind CSS Colors](https://tailwindcss.com/docs/customizing-colors)
- [Heroicons](https://heroicons.com/)
