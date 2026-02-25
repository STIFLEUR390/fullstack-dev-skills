# Tailwind CSS

Guide des classes utilitaires Tailwind CSS pour un développement rapide.

## Installation et Configuration

### Installation

```bash
# npm
npm install -D tailwindcss postcss autoprefixer
npx tailwindcss init -p

# pnpm
pnpm add -D tailwindcss postcss autoprefixer
pnpm dlx tailwindcss init -p
```

### Configuration de Base

```js
// tailwind.config.js
export default {
  content: [
    "./index.html",
    "./src/**/*.{vue,js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}
```

### Fichier CSS

```css
/* src/style.css */
@tailwind base;
@tailwind components;
@tailwind utilities;
```

## Espacement

### Padding

```html
<!-- Tous les côtés -->
<div class="p-0">No padding</div>
<div class="p-4">1rem (16px)</div>
<div class="p-8">2rem (32px)</div>

<!-- Directionnel -->
<div class="px-4">Horizontal: 1rem</div>
<div class="py-2">Vertical: 0.5rem</div>
<div class="pt-4 pb-2 px-6">Top: 1rem, Bottom: 0.5rem, X: 1.5rem</div>

<!-- Échelle complète -->
p-0   <!-- 0 -->
p-px  <!-- 1px -->
p-0.5 <!-- 0.125rem (2px) -->
p-1   <!-- 0.25rem (4px) -->
p-2   <!-- 0.5rem (8px) -->
p-3   <!-- 0.75rem (12px) -->
p-4   <!-- 1rem (16px) -->
p-5   <!-- 1.25rem (20px) -->
p-6   <!-- 1.5rem (24px) -->
p-8   <!-- 2rem (32px) -->
p-10  <!-- 2.5rem (40px) -->
p-12  <!-- 3rem (48px) -->
p-16  <!-- 4rem (64px) -->
p-20  <!-- 5rem (80px) -->
p-24  <!-- 6rem (96px) -->
```

### Margin

```html
<!-- Auto pour centrer horizontal -->
<div class="mx-auto">Centré horizontalement</div>

<!-- Les mêmes valeurs que padding -->
<div class="m-4">Margin 1rem</div>
<div class="mt-8 mb-4">Top 2rem, Bottom 1rem</div>

<!-- Margin négatif -->
<div class="-mt-4">Margin top négatif</div>
<div class="-mx-2">Margin horizontal négatif</div>
```

### Espacement entre éléments

```html
<!-- Gap pour flex et grid -->
<div class="flex gap-4">Espacement de 1rem entre enfants</div>
<div class="flex gap-x-4 gap-y-2">X: 1rem, Y: 0.5rem</div>

<div class="grid grid-cols-2 gap-4">
  <!-- Grille avec espacement -->
</div>
```

## Largeur et Hauteur

### Largeur

```html
<!-- Pourcentage -->
<div class="w-full">100%</div>
<div class="w-1/2">50%</div>
<div class="w-3/4">75%</div>
<div class="w-screen">100vw</div>

<!-- Fixe -->
<div class="w-4">1rem</div>
<div class="w-12">3rem</div>
<div class="w-64">16rem</div>

<!-- Min/Max -->
<div class="min-w-0">Min-width: 0</div>
<div class="max-w-md">Max-width: 28rem</div>
<div class="max-w-4xl mx-auto">Centré avec max-width</div>

<!-- Responsive -->
<div class="w-full md:w-1/2 lg:w-1/3">
  <!-- Full mobile, moitié tablet, tiers desktop -->
</div>
```

### Hauteur

```html
<!-- Pourcentage -->
<div class="h-full">100%</div>
<div class="h-screen">100vh</div>

<!-- Fixe -->
<div class="h-4">1rem</div>
<div class="h-12">3rem</div>
<div class="h-64">16rem</div>

<!-- Min/Max -->
<div class="min-h-screen">Min-height: 100vh</div>
<div class="min-h-0">Min-height: 0</div>
```

## Flexbox

### Conteneur

```html
<!-- De base -->
<div class="flex">Flex container</div>

<!-- Direction -->
<div class="flex flex-row">Ligne (par défaut)</div>
<div class="flex flex-col">Colonne</div>
<div class="flex flex-row-reverse">Ligne inversée</div>

<!-- Wrap -->
<div class="flex flex-wrap">Wrap</div>
<div class="flex flex-nowrap">No wrap</div>

<!-- Justify (axe principal) -->
<div class="flex justify-start">Début</div>
<div class="flex justify-end">Fin</div>
<div class="flex justify-center">Centré</div>
<div class="flex justify-between">Entre</div>
<div class="flex justify-around">Autour</div>
<div class="flex justify-evenly">Également espacé</div>

<!-- Align (axe secondaire) -->
<div class="flex items-start">Début</div>
<div class="flex items-end">Fin</div>
<div class="flex items-center">Centré</div>
<div class="flex items-stretch">Étiré (par défaut)</div>
<div class="flex items-baseline">Ligne de base</div>
```

### Élément

```html
<!-- Grow/Shrink -->
<div class="flex-grow">Grandit pour remplir</div>
<div class="flex-grow-0">Ne grandit pas</div>
<div class="flex-shrink">Peut rétrécir (par défaut)</div>
<div class="flex-shrink-0">Ne rétrécit pas</div>
<div class="flex-1">Grow: 1, Shrink: 1, Basis: 0%</div>

<!-- Alignement individuel -->
<div class="self-start">Aligné au début</div>
<div class="self-end">Aligné à la fin</div>
<div class="self-center">Centré</div>
```

## Grid

### Conteneur Grid

```html
<!-- Colonnes -->
<div class="grid grid-cols-2">2 colonnes égales</div>
<div class="grid grid-cols-4">4 colonnes égales</div>

<!-- Sous-grille -->
<div class="grid grid-cols-subgrid">Utilise la grille parente</div>

<!-- Largeurs explicites -->
<div class="grid grid-cols-[200px_1fr_2fr]">
  <!-- Première: 200px, Deuxième: 1fr, Troisième: 2fr -->
</div>

<!-- Auto-fit/-fill -->
<div class="grid grid-cols-[repeat(auto-fit,minmax(250px,1fr))]">
  <!-- Colonnes qui s'adaptent -->
</div>

<!-- Lignes -->
<div class="grid-rows-2">2 lignes</div>
```

### Gap

```html
<div class="grid gap-4">Espacement 1rem</div>
<div class="grid gap-x-4 gap-y-2">X: 1rem, Y: 0.5rem</div>
```

### Placement

```html
<!-- Colonne span -->
<div class="col-span-2">Occupe 2 colonnes</div>
<div class="col-span-full">Toutes les colonnes</div>

<!-- Ligne span -->
<div class="row-span-2">Occupe 2 lignes</div>

<!-- Start/End -->
<div class="col-start-2 col-end-4">Col 2 à 4</div>
<div class="row-start-1 row-end-3">Ligne 1 à 3</div>
```

## Typographie

### Taille

```html
<!-- Texte -->
<div class="text-xs">0.75rem (12px)</div>
<div class="text-sm">0.875rem (14px)</div>
<div class="text-base">1rem (16px)</div>
<div class="text-lg">1.125rem (18px)</div>
<div class="text-xl">1.25rem (20px)</div>
<div class="text-2xl">1.5rem (24px)</div>
<div class="text-3xl">1.875rem (30px)</div>
<div class="text-4xl">2.25rem (36px)</div>

<!-- Lead pour paragraphes intro -->
<p class="text-lg leading-relaxed">Texte introductif...</p>
```

### Poids

```html
<div class="font-thin">100</div>
<div class="font-extralight">200</div>
<div class="font-light">300</div>
<div class="font-normal">400</div>
<div class="font-medium">500</div>
<div class="font-semibold">600</div>
<div class="font-bold">700</div>
<div class="font-extrabold">800</div>
<div class="font-black">900</div>
```

### Alignement

```html
<div class="text-left">Gauche</div>
<div class="text-center">Centré</div>
<div class="text-right">Droite</div>
<div class="text-justify">Justifié</div>
```

### Couleur

```html
<!-- Couleur du texte -->
<div class="text-gray-900">Gris foncé</div>
<div class="text-blue-500">Bleu</div>
<div class="text-red-600">Rouge</div>

<!-- Opacité -->
<div class="text-blue-500/50">Bleu 50% opacité</div>
<div class="text-black/20">Noir 20% opacité</div>

<!-- Couleur d'arrière-plan -->
<div class="bg-white">Fond blanc</div>
<div class="bg-gray-100">Fond gris clair</div>
<div class="bg-blue-500">Fond bleu</div>
```

### Décoration

```html
<!-- Soulignement -->
<div class="underline">Souligné</div>
<div class="underline decoration-dotted">Pointillé</div>
<div class="underline decoration-wavy">Ondulé</div>
<div class="underline decoration-2">Épaisseur 2px</div>

<!-- Autre -->
<div class="line-through">Barré</div>
<div class="no-underline">Pas de soulignement</div>
```

## Bordures

### Largeur

```html
<div class="border">Border 1px</div>
<div class="border-2">Border 2px</div>
<div class="border-4">Border 4px</div>
<div class="border-x-4">Border horizontal 4px</div>
<div class="border-y-2">Border vertical 2px</div>
```

### Couleur

```html
<div class="border-gray-300">Bordure grise</div>
<div class="border-red-500">Bordure rouge</div>
<div class="border-blue-500/50">Bordure bleue 50%</div>
```

### Radius

```html
<div class="rounded-none">Pas de radius</div>
<div class="rounded-sm">Petit</div>
<div class="rounded">Normal (0.25rem)</div>
<div class="rounded-md">Moyen (0.375rem)</div>
<div class="rounded-lg">Grand (0.5rem)</div>
<div class="rounded-xl">Très grand (0.75rem)</div>
<div class="rounded-2xl">Extra grand (1rem)</div>
<div class="rounded-full">Plein (9999px)</div>

<!-- Directionnel -->
<div class="rounded-t-lg">Haut gauche et droite</div>
<div class="rounded-b-md">Bas gauche et droite</div>
<div class="rounded-r-full">Droite</div>
<div class="rounded-l-full">Gauche</div>
```

## Couleurs

### Couleurs de Base

```html
<!-- Gray -->
bg-gray-50, bg-gray-100, ..., bg-gray-900
text-gray-50, text-gray-100, ..., text-gray-900

<!-- Red -->
bg-red-50, bg-red-100, ..., bg-red-900
text-red-50, text-red-100, ..., text-red-900

<!-- Blue, Green, Yellow, Orange, Purple, Pink... -->
<!-- Même schéma pour toutes les couleurs -->
```

### Opacité

```html
<!-- Slash notation -->
<div class="bg-blue-500/50">Bleu 50%</div>
<div class="text-black/20">Noir 20%</div>

<!-- Opacity -->
<div class="opacity-100">100% (par défaut)</div>
<div class="opacity-75">75%</div>
<div class="opacity-50">50%</div>
<div class="opacity-25">25%</div>
<div class="opacity-0">0% (invisible)</div>
```

## Background

### Image

```html
<!-- Image de fond -->
<div class="bg-[url('/image.jpg')]">Image</div>

<!-- Taille -->
<div class="bg-cover">Cover</div>
<div class="bg-contain">Contain</div>

<!-- Position -->
<div class="bg-center">Centré</div>
<div class="bg-top">En haut</div>

<!-- Répétition -->
<div class="bg-no-repeat">Pas de répétition</div>
<div class="bg-repeat-x">Répétition horizontale</div>
```

### Gradient

```html
<!-- Linéaire -->
<div class="bg-gradient-to-r from-blue-500 to-purple-500">
  <!-- Gauche à droite -->
</div>
<div class="bg-gradient-to-t from-green-400 to-blue-500">
  <!-- Bas à haut -->
</div>

<!-- Directions: to-r, to-l, to-t, to-b, to-tr, to-tl, to-br, to-bl -->
<!-- from-[color] -> Couleur de départ -->
<!-- via-[color] -> Couleur intermédiaire -->
<!-- to-[color] -> Couleur de fin -->
```

## État

### Hover

```html
<button class="bg-blue-500 hover:bg-blue-700">
  <!-- Bleu 500 -> Bleu 700 au survol -->
</button>

<a class="text-gray-900 hover:text-blue-500 underline hover:decoration-2">
  <!-- Gris -> Bleu, soulignement change -->
</a>
```

### Focus

```html
<input class="focus:outline-none focus:ring-2 focus:ring-blue-500">
<!-- Pas d'outline par défaut, ring bleu au focus -->

<button class="focus-visible:ring-2">
  <!-- Ring uniquement pour focus au clavier -->
</button>
```

### Active et Disabled

```html
<button class="active:scale-95">
  <!-- Réduit à 95% quand pressé -->
</button>

<button disabled class="disabled:opacity-50 disabled:cursor-not-allowed">
  <!-- 50% opacité, curseur interdit quand désactivé -->
</button>
```

## Responsive

### Breakpoints

```html
<!-- sm: 640px -->
<!-- md: 768px -->
<!-- lg: 1024px -->
<!-- xl: 1280px -->
<!-- 2xl: 1536px -->

<div class="w-full md:w-1/2 lg:w-1/3">
  <!-- Full mobile, moitié tablet, tiers desktop -->
</div>

<div class="text-sm md:text-base lg:text-lg">
  <!-- Taille de texte responsive -->
</div>
```

## Positions

```html
<!-- Relative -->
<div class="relative">Position normale avec référence absolue</div>

<!-- Absolute -->
<div class="absolute top-0 right-0">En haut à droite du parent relatif</div>

<!-- Fixed -->
<div class="fixed bottom-4 right-4">Fixé en bas à droite de l'écran</div>

<!-- Sticky -->
<div class="sticky top-0">Reste en haut quand on scroll</div>
```

## Z-Index

```html
<div class="z-0">Z-index 0</div>
<div class="z-10">Z-index 10</div>
<div class="z-20">Z-index 20</div>
<div class="z-30">Z-index 30</div>
<div class="z-40">Z-index 40</div>
<div class="z-50">Z-index 50</div>
<div class="z-auto">Auto (par défaut)</div>

<!-- Négatif -->
<div class="-z-10">Derrière le contenu normal</div>
```

## Display

```html
<div class="block">Block</div>
<div class="inline-block">Inline-block</div>
<div class="inline">Inline</div>
<div class="hidden">Hidden (display: none)</div>

<!-- Responsive display -->
<div class="hidden md:block">Caché mobile, visible desktop</div>
<div class="block md:hidden">Visible mobile, caché desktop</div>
```

## Overflow

```html
<div class="overflow-auto">Scroll si nécessaire</div>
<div class="overflow-hidden">Caché</div>
<div class="overflow-visible">Visible (par défaut)</div>
<div class="overflow-scroll">Toujours scroll</div>

<!-- Directionnel -->
<div class="overflow-x-auto">Scroll horizontal</div>
<div class="overflow-y-hidden">Cache le débordement vertical</div>
```

## Opacity et Visibility

```html
<div class="opacity-0">Invisible mais occupe l'espace</div>
<div class="invisible">Invisible mais occupe l'espace</div>
<div class="hidden">Caché, n'occupe pas l'espace</div>
```

## Transformations

```html
<!-- Scale -->
<div class="scale-0">0%</div>
<div class="scale-50">50%</div>
<div class="scale-75">75%</div>
<div class="scale-90">90%</div>
<div class="scale-95">95%</div>
<div class="scale-100">100% (par défaut)</div>
<div class="scale-105">105%</div>
<div class="scale-110">110%</div>
<div class="scale-125">125%</div>
<div class="scale-150">150%</div>

<!-- Rotation -->
<div class="rotate-0">0deg</div>
<div class="rotate-45">45deg</div>
<div class="rotate-90">90deg</div>
<div class="rotate-180">180deg</div>
<div class="-rotate-45">-45deg</div>

<!-- Au survol -->
<div class="hover:scale-105">Agrandit au survol</div>
<div class="hover:rotate-90">Tourne au survol</div>
```

## Transitions

```html
<!-- Durée -->
<div class="transition-none">Pas de transition</div>
<div class="transition-all">Toutes les propriétés</div>
<div class="transition">Toutes les propriétés (150ms par défaut)</div>
<div class="transition-colors">Couleurs seulement</div>
<div class="transition-opacity">Opacité seulement</div>
<div class="transition-shadow">Ombres seulement</div>
<div class="transition-transform">Transformations seulement</div>

<!-- Durée -->
<div class="duration-75">75ms</div>
<div class="duration-100">100ms</div>
<div class="duration-150">150ms (par défaut)</div>
<div class="duration-200">200ms</div>
<div class="duration-300">300ms</div>
<div class="duration-500">500ms</div>
<div class="duration-700">700ms</div>
<div class="duration-1000">1000ms</div>

<!-- Timing function -->
<div class="ease-linear">Linéaire</div>
<div class="ease-in">Entrée</div>
<div class="ease-out">Sortie</div>
<div class="ease-in-out">Entrée et sortie</div>

<!-- Exemple complet -->
<button class="transition-all duration-300 ease-in-out hover:bg-blue-700">
  <!-- Transition fluide sur toutes les propriétés -->
</button>
```

## Shadows

```html
<div class="shadow-sm">Petite ombre</div>
<div class="shadow">Ombre normale</div>
<div class="shadow-md">Ombre moyenne</div>
<div class="shadow-lg">Grande ombre</div>
<div class="shadow-xl">Très grande ombre</div>
<div class="shadow-2xl">Extra grande ombre</div>
<div class="shadow-none">Pas d'ombre</div>

<!-- Couleur d'ombre -->
<div class="shadow-lg shadow-red-500/50">
  <!-- Grande ombre rouge semi-transparente -->
</div>
```

## Liste des Classes Courantes

```html
<!-- Centrer un élément -->
<div class="flex items-center justify-center min-h-screen">
  <!-- Centré horizontalement et verticalement -->
</div>

<!-- Carte standard -->
<div class="rounded-lg border bg-white p-6 shadow-md">
  <!-- Card avec bordure, ombre, padding -->
</div>

<!-- Bouton primaire -->
<button class="rounded bg-blue-500 px-4 py-2 text-white hover:bg-blue-700">
  <!-- Bouton bleu standard -->
</button>

<!-- Input -->
<input class="w-full rounded border border-gray-300 px-3 py-2 focus:border-blue-500 focus:outline-none focus:ring-1 focus:ring-blue-500">
  <!-- Input standard avec styles de focus -->
</input>
```

## Customisation

### extend dans config

```js
// tailwind.config.js
export default {
  theme: {
    extend: {
      colors: {
        'brand': '#3b82f6',
        'brand-dark': '#1d4ed8',
      },
      spacing: {
        '128': '32rem',
        '144': '36rem',
      },
      fontFamily: {
        'sans': ['Inter', 'sans-serif'],
        'mono': ['Fira Code', 'monospace'],
      },
    },
  },
}
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour HTML/CSS de base
- Consulter la documentation officielle Tailwind : https://tailwindcss.com/docs
