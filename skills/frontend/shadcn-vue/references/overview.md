# shadcn-vue - Vue d'Ensemble

Introduction à shadcn-vue, une bibliothèque de composants copier-coller basée sur Radix Vue.

## Qu'est-ce que shadcn-vue ?

shadcn-vue n'est pas une bibliothèque de composants typique que vous installez via npm. C'est une collection de composants que vous copiez dans votre projet.

### Approche "Copy-Paste"

```
❌ Approche traditionnelle :
npm install shadcn-vue
import { Button } from 'shadcn-vue'

✅ Approche shadcn-vue :
pnpm dlx shadcn-vue@latest add button
# Le composant est copié dans votre projet
import { Button } from '@/components/ui/button'
```

### Avantages

- **Propriété totale** - Vous possédez le code, modifiez-le comme vous voulez
- **Pas de dépendances** - Le code est dans votre projet
- **TypeScript** - Support complet de TypeScript
- **Thématisation** - Facilement personnalisable via CSS variables
- **Accessibilité** - Basé sur Radix Vue (primitives accessibles)

## Installation

### Prérequis

```bash
# Node.js 20+
# Vue 3.4+
# Nuxt 3+
# Tailwind CSS
```

### Configuration Initiale

```bash
# 1. Initialiser shadcn-vue
pnpm dlx shadcn-vue@latest init

# Questions interactives :
# Would you like to use TypeScript? Yes
# Which framework are you using? Nuxt / Vite
# Which style would you like to use? Default / New York
# Which color theme would you like to use? Slate / Zinc / Neutral / Stone
# Where is your global CSS file? assets/css/index.css
# Would you like to use CSS variables for colors? Yes
# Where is your tailwind.config.js? tailwind.config.js
# Configure the import alias for components: @/components
# Configure the import alias for utils: @/lib/utils
```

### Fichier components.json

```json
{
  "$schema": "https://shadcn-vue.com/schema.json",
  "style": "new-york",
  "typescript": true,
  "tailwind": {
    "css": "assets/css/index.css",
    "baseColor": "zinc",
    "cssVariables": true
  },
  "framework": "nuxt",
  "aliases": {
    "components": "@/components",
    "utils": "@/lib/utils"
  }
}
```

## Structure de Projet

Après l'installation, votre projet aura cette structure :

```
your-project/
├── components/
│   └── ui/
│       ├── button/
│       │   ├── Button.vue
│       │   └── index.ts
│       ├── input/
│       ├── card/
│       └── ...
├── lib/
│   └── utils.ts
├── assets/
│   └── css/
│       └── index.css
└── tailwind.config.js
```

### Utilitaires

```ts
// lib/utils.ts
import { type ClassValue, clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}
```

## Ajout de Composants

```bash
# Ajouter un composant
pnpm dlx shadcn-vue@latest add button

# Ajouter plusieurs composants
pnpm dlx shadcn-vue@latest add button input card

# Liste des composants disponibles
pnpm dlx shadcn-vue@latest add
# (sans arguments, affiche la liste interactive)
```

### Composants Ajoutés

Chaque composant ajouté crée :
1. Le fichier Vue du composant
2. Un fichier index.ts pour les exports

```ts
// components/ui/button/index.ts
export { default as Button } from './Button.vue'
```

## Utilisation

### Import depuis les Composants UI

```vue
<script setup lang="ts">
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
</script>

<template>
  <Card>
    <CardHeader>
      <CardTitle>Welcome</CardTitle>
    </CardHeader>
    <CardContent>
      <Input placeholder="Enter text" />
      <Button>Submit</Button>
    </CardContent>
  </Card>
</template>
```

### Auto-import avec Nuxt

Si vous utilisez Nuxt, les composants peuvent être auto-importés :

```vue
<!-- Pas besoin d'importer -->
<template>
  <Button>Click me</Button>
</template>
```

## Personnalisation

### Modifier un Composant

Puisque les composants sont dans votre projet, vous pouvez les modifier directement :

```vue
<!-- components/ui/button/Button.vue -->
<script setup lang="ts">
// Ajoutez vos props personnalisées
interface Props {
  variant?: 'default' | 'custom'
  // Ajoutez une nouvelle variante
}

// Modifiez les styles comme vous voulez
</script>
```

### Surcharger les Styles

```css
/* assets/css/index.css */
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  :root {
    /* Vos couleurs personnalisées */
    --primary: 210 100% 50%;
    /* ... */
  }
}
```

## Composants Disponibles

### Formulaires
- Input, Textarea, Select
- Checkbox, Radio Group
- Switch
- Label
- Form (avec VeeValidate/Zod)

### Navigation
- Tabs
- Breadcrumb
- Navigation Menu
- Pagination
- Scroll Area

### Feedback
- Alert
- Toast (Sonner)
- Progress
- Spinner
- Skeleton

### Surfaces
- Dialog (Modal)
- Sheet (Side panel)
- Popover
- Tooltip
- Hover Card
- Alert Dialog

### Data Display
- Table
- Card
- Accordion
- Collapsible
- Separator

### Autres
- Button
- Badge
- Avatar
- Calendar
- Command (Palette command)
- Context Menu
- Dropdown Menu
- Menubar
- Resizable
- Slider
- Toggle

## Compatibilité

### Frameworks

| Framework | Support |
|-----------|---------|
| Nuxt 3 | ✅ Natif |
| Vite + Vue | ✅ Natif |
| Vue Router | ✅ Compatible |

### Libraries

| Library | Support |
|---------|---------|
| Radix Vue | ✅ Système de base |
| Headless UI | ⚠️ Alternative |
| Element Plus | ⚠️ Alternative |
| PrimeVue | ⚠️ Alternative |

## Mise à Jour

```bash
# Mettre à jour un composant
pnpm dlx shadcn-vue@latest add button --overwrite

# Cela écrasera votre version avec la dernière
# ⚠️ Attention: vos modifications seront perdues
```

## Bonnes Pratiques

1. **Versionez vos modifications** - Utilisez git pour tracker vos changements
2. **Ne modifiez pas trop** - Préférez les props et slots pour la personnalisation
3. **Contribuez** - Si vous trouvez un bug, ouvrez une issue sur GitHub
4. **Documentez** - Gardez une trace de vos personnalisations

## Ressources

- Site officiel : https://www.shadcn-vue.com
- GitHub : https://github.com/radix-vue/shadcn-vue
- Composants : https://www.shadcn-vue.com/docs/components

## Prochaines Étapes

- Voir [components.md](components.md) pour les détails des composants
- Voir [theming.md](theming.md) pour la personnalisation
