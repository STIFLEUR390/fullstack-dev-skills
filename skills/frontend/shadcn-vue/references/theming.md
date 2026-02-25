# shadcn-vue - Thématisation

Guide pour personnaliser l'apparence des composants shadcn-vue.

## Système de Thème

shadcn-vue utilise des CSS variables pour le thématisation, permettant un support facile du mode sombre et des couleurs personnalisées.

## Variables CSS

### Structure des Variables

```css
/* Format HSL (Hue, Saturation, Lightness) */
:root {
  --background: 0 0% 100%;
  /*    hue    saturation lightness */
}
```

### Variable d'Arrondi

```css
:root {
  --radius: 0.5rem;
}
```

Utilisé dans les composants :

```css
border-radius: calc(var(--radius) - 4px);  /* sm */
border-radius: calc(var(--radius) - 2px);  /* md */
border-radius: var(--radius);              /* lg */
border-radius: calc(var(--radius) + 4px);  /* xl */
```

## Thèmes Par Défaut

### Zinc (Default)

```css
:root {
  --background: 0 0% 100%;
  --foreground: 240 10% 3.9%;

  --card: 0 0% 100%;
  --card-foreground: 240 10% 3.9%;

  --popover: 0 0% 100%;
  --popover-foreground: 240 10% 3.9%;

  --primary: 240 5.9% 10%;
  --primary-foreground: 0 0% 98%;

  --secondary: 240 4.8% 95.9%;
  --secondary-foreground: 240 5.9% 10%;

  --muted: 240 4.8% 95.9%;
  --muted-foreground: 240 3.8% 46.1%;

  --accent: 240 4.8% 95.9%;
  --accent-foreground: 240 5.9% 10%;

  --destructive: 0 84.2% 60.2%;
  --destructive-foreground: 0 0% 98%;

  --border: 240 5.9% 90%;
  --input: 240 5.9% 90%;
  --ring: 240 5.9% 10%;

  --radius: 0.5rem;
}
```

### Slate

```css
:root {
  --background: 0 0% 100%;
  --foreground: 222.2 84% 4.9%;

  --primary: 222.2 47.4% 11.2%;
  --primary-foreground: 210 40% 98%;

  --secondary: 210 40% 96.1%;
  --secondary-foreground: 222.2 47.4% 11.2%;

  --muted: 210 40% 96.1%;
  --muted-foreground: 215.4 16.3% 46.9%;

  --accent: 210 40% 96.1%;
  --accent-foreground: 222.2 47.4% 11.2%;

  --destructive: 0 84.2% 60.2%;
  --destructive-foreground: 210 40% 98%;

  --border: 214.3 31.8% 91.4%;
  --input: 214.3 31.8% 91.4%;
  --ring: 222.2 84% 4.9%;
}
```

## Mode Sombre

### Dark Mode avec Class

```css
.dark {
  --background: 222.2 84% 4.9%;
  --foreground: 210 40% 98%;

  --card: 222.2 84% 4.9%;
  --card-foreground: 210 40% 98%;

  --popover: 222.2 84% 4.9%;
  --popover-foreground: 210 40% 98%;

  --primary: 210 40% 98%;
  --primary-foreground: 222.2 47.4% 11.2%;

  --secondary: 217.2 32.6% 17.5%;
  --secondary-foreground: 210 40% 98%;

  --muted: 217.2 32.6% 17.5%;
  --muted-foreground: 215 20.2% 65.1%;

  --accent: 217.2 32.6% 17.5%;
  --accent-foreground: 210 40% 98%;

  --destructive: 0 62.8% 30.6%;
  --destructive-foreground: 210 40% 98%;

  --border: 217.2 32.6% 17.5%;
  --input: 217.2 32.6% 17.5%;
  --ring: 212.7 26.8% 83.9%;
}
```

### Activation du Dark Mode

#### Avec Nuxt

```ts
// nuxt.config.ts
export default defineNuxtConfig({
  modules: ['@nuxtjs/color-mode'],
  colorMode: {
    classSuffix: '',
  },
})
```

```vue
<!-- Utiliser la classe dark sur html -->
<script setup lang="ts">
const colorMode = useColorMode()

function toggleDark() {
  colorMode.preference = colorMode.preference === 'dark' ? 'light' : 'dark'
}
</script>

<template>
  <Button @click="toggleDark">
    Toggle Theme
  </Button>
</template>
```

#### Avec Vue Simple

```vue
<script setup lang="ts>
import { useDark, useToggle } from '@vueuse/core'

const isDark = useDark()
const toggleDark = useToggle(isDark)
</script>

<template>
  <Button @click="toggleDark">
    Toggle Theme
  </Button>
</template>
```

## Couleurs Personnalisées

### Créer une Palette de Marque

```css
:root {
  /* Couleur de marque personnalisée (violet) */
  --primary: 262 83% 58%;
  --primary-foreground: 210 40% 98%;

  /* Dérivés de la couleur primaire */
  --ring: 262 83% 58%;

  /* Variantes de couleur primaire */
  --primary-light: 262 83% 68%;
  --primary-dark: 262 83% 48%;
}
```

### Utilisation dans les Composants

```vue
<template>
  <!-- Utiliser les variables personnalisées -->
  <Button class="bg-primary hover:bg-primary-dark">
    Custom Primary
  </Button>
</template>

<style scoped>
.button {
  background-color: hsl(var(--primary));
}
.button:hover {
  background-color: hsl(var(--primary-dark));
}
</style>
```

## Thèmes Multiples

### Définir Plusieurs Thèmes

```css
/* Thème par défaut (zinc) */
:root {
  --background: 0 0% 100%;
  /* ... */
}

/* Thème bleu */
[data-theme="blue"] {
  --primary: 217 91% 60%;
  --primary-foreground: 0 0% 98%;
}

/* Thème vert */
[data-theme="green"] {
  --primary: 142 76% 36%;
  --primary-foreground: 0 0% 98%;
}

/* Thème rose */
[data-theme="rose"] {
  --primary: 350 89% 60%;
  --primary-foreground: 0 0% 98%;
}
```

### Changement de Thème

```vue
<script setup lang="ts">
const currentTheme = ref('zinc')

function setTheme(theme: string) {
  currentTheme.value = theme
  document.documentElement.setAttribute('data-theme', theme)
}

const themes = ['zinc', 'blue', 'green', 'rose']
</script>

<template>
  <div>
    <Button
      v-for="theme in themes"
      :key="theme"
      :variant="currentTheme === theme ? 'default' : 'outline'"
      @click="setTheme(theme)"
    >
      {{ theme }}
    </Button>
  </div>
</template>
```

## Utilitaires Tailwind

### Extension de la Configuration

```js
// tailwind.config.js
module.exports = {
  theme: {
    extend: {
      colors: {
        border: 'hsl(var(--border))',
        input: 'hsl(var(--input))',
        ring: 'hsl(var(--ring))',
        background: 'hsl(var(--background))',
        foreground: 'hsl(var(--foreground))',
        primary: {
          DEFAULT: 'hsl(var(--primary))',
          foreground: 'hsl(var(--primary-foreground))',
        },
        secondary: {
          DEFAULT: 'hsl(var(--secondary))',
          foreground: 'hsl(var(--secondary-foreground))',
        },
        destructive: {
          DEFAULT: 'hsl(var(--destructive))',
          foreground: 'hsl(var(--destructive-foreground))',
        },
        muted: {
          DEFAULT: 'hsl(var(--muted))',
          foreground: 'hsl(var(--muted-foreground))',
        },
        accent: {
          DEFAULT: 'hsl(var(--accent))',
          foreground: 'hsl(var(--accent-foreground))',
        },
        popover: {
          DEFAULT: 'hsl(var(--popover))',
          foreground: 'hsl(var(--popover-foreground))',
        },
        card: {
          DEFAULT: 'hsl(var(--card))',
          foreground: 'hsl(var(--card-foreground))',
        },
      },
      borderRadius: {
        lg: 'var(--radius)',
        md: 'calc(var(--radius) - 2px)',
        sm: 'calc(var(--radius) - 4px)',
      },
    },
  },
}
```

## Styles Globaux

```css
/* assets/css/index.css */
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  * {
    @apply border-border;
  }

  body {
    @apply bg-background text-foreground;
  }
}
```

## Checklist de Thématisation

- [ ] Définir les variables CSS pour :root
- [ ] Définir les variables pour .dark
- [ ] Configurer Tailwind pour utiliser les variables
- [ ] Tester le light mode
- [ ] Tester le dark mode
- [ ] Vérifier le contraste des couleurs
- [ ] Tester tous les composants avec les nouveaux thèmes
