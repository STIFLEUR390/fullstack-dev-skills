# Nuxt UI v4 Overview

Nuxt UI est une bibliothèque de composants Vue 3 pour Nuxt, construite avec Tailwind CSS et Headless UI.

## Installation

```bash
# Nuxt 3
npx nuxi@latest module add ui

# Nuxt 4
npm install @nuxt/ui
```

```ts
// nuxt.config.ts
export default defineNuxtConfig({
  modules: ['@nuxt/ui'],
})
```

## Caractéristiques Principales

### 1. Composants Préfixés

Tous les composants commencent par `U` :

```vue
<UButton>Click me</UButton>
<UInput v-model="email" />
<UModal v-model="isOpen">Content</UModal>
```

### 2. Tailwind Variants

Utilisation de l'API Tailwind Variants pour le styling :

```vue
<UButton
  color="primary"
  variant="solid"
  size="md"
  icon="i-heroicons-star"
>
  Button
</UButton>
```

### 3. Thème Configurable

Configuration via `app.config.ts` :

```ts
export default defineAppConfig({
  ui: {
    primary: 'green',
    gray: 'slate',
  }
})
```

### 4. Support TypeScript

Tous les composants sont typés avec TypeScript.

### 5. Accessibilité

Composants accessibles par défaut (ARIA, keyboard navigation).

## Catégories de Composants

### Form Components
- `Form`, `FormField`, `Input`, `InputNumber`, `InputMenu`, `InputTags`, `InputDate`, `InputTime`, `PinInput`
- `Select`, `SelectMenu`, `Checkbox`, `CheckboxGroup`, `RadioGroup`, `Switch`, `Slider`
- `Textarea`, `FileUpload`, `ColorPicker`, `Calendar`

### Data Components
- `Table`, `Accordion`, `Carousel`, `Timeline`, `Tree`, `Empty`, `Skeleton`
- `Marquee`, `ScrollArea`, `Progress`, `Chip`, `Badge`, `Avatar`, `AvatarGroup`

### Overlay Components
- `Modal`, `Slideover`, `Drawer`, `Popover`, `DropdownMenu`, `ContextMenu`, `Tooltip`, `Toast`

### Navigation Components
- `NavigationMenu`, `Tabs`, `Breadcrumb`, `Pagination`, `Link`, `CommandPalette`, `Stepper`

### Layout Components
- `App`, `Container`, `Header`, `Footer`, `Main`, `Page`, `Separator`

### Dashboard Components
- `DashboardSidebar`, `DashboardNavbar`, `DashboardPanel`, `DashboardToolbar`
- `DashboardSidebar`, `DashboardSearch`, `DashboardSidebarGroup`

### Page Components
- `PageHero`, `PageHeader`, `PageBody`, `PageSection`, `PageColumns`, `PageGrid`, `PageList`
- `PageFeature`, `PageCTA`, `PageCard`, `PageLinks`, `PageLogos`

### Content Components
- `ContentNavigation`, `ContentSearch`, `ContentTOC`, `ContentSurround`

### Color Mode Components
- `ColorModeButton`, `ColorModeSwitch`, `ColorModeSelect`, `ColorModeAvatar`, `ColorModeImage`

### I18n Components
- `LocaleSelect`

### Chat Components
- `ChatMessages`, `ChatMessage`, `ChatPrompt`, `ChatPromptSubmit`, `ChatPalette`

### Editor Components
- `Editor`, `EditorToolbar`, `EditorMentionMenu`, `EditorEmojiMenu`, `EditorSuggestionMenu`, `EditorDragHandle`

### Element Components
- `Button`, `Avatar`, `Badge`, `Card`, `Collapsible`, `Container`, `Divider`, `Icon`, `Kbd`
- `Skeleton`, `Separator`, `User`

### Pricing Components
- `PricingPlan`, `PricingPlans`, `PricingTable`

### Blog Components
- `BlogPost`, `BlogPosts`

### Changelog Components
- `ChangelogVersion`, `ChangelogVersions`

### Auth Components
- `AuthForm`

### Error Components
- `Error`

## Configuration

### Couleurs Primaires

```ts
// app.config.ts
export default defineAppConfig({
  ui: {
    primary: 'red',
    primaryYellow: 'yellow',
    primaryGreen: 'green',
  }
})
```

### Couleurs Gray

```ts
export default defineAppConfig({
  ui: {
    gray: 'slate', // ou 'cool', 'zinc', 'neutral', 'stone'
  }
})
```

### Thème Global

```ts
export default defineAppConfig({
  ui: {
    // Configuration globale
  }
})
```

## Props Communes

### Color
- `primary`, `secondary`, `accent`, `neutral`, `info`, `success`, `warning`, `error`

### Variant
- `solid` - Rempli avec la couleur
- `soft` - Fond clair avec texte coloré
- `outline` - Bordure colorée
- `subtle` - Fond gris avec texte gris
- `ghost` - Transparent avec hover
- `link` - Style lien

### Size
- `xs`, `sm`, `md`, `lg`, `xl`

### Icon
- `icon` - Nom de l'icône Heroicons ou Iconify

## Utilisation des Icons

```vue
<!-- Heroicons (i-heroicons-*) -->
<UButton icon="i-heroicons-star" />
<UButton icon="i-heroicons-arrow-left" />

<!-- Iconify -->
<UButton icon="i-mdi-home" />
<UButton icon="i-logos-vue" />

<!-- Custom -->
<UButton icon="i-custom-my-icon" />
```

## Next Steps

- Voir [components.md](components.md) pour la liste complète des composants
- Voir [theming.md](theming.md) pour personnaliser le thème
- Voir [forms.md](forms.md) pour les formulaires avec validation
