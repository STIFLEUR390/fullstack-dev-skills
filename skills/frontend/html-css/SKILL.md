---
name: html-css
description: This skill should be used when the user asks to "create HTML structure", "semantic HTML", "CSS layout", "responsive design", "Tailwind CSS", "flexbox", "grid layout", or works with .html files or Tailwind classes. Covers HTML5 semantic markup, CSS3 layouts (flexbox, grid), responsive design, and Tailwind CSS utility classes.
version: 1.0.0
user-invocable: true
category: frontend
tags: [html, css, semantic, responsive, tailwind, flexbox, grid]
related-skills: vue-js, nuxt-ui, shadcn-vue, design-systems
references: references/overview.md, references/semantic-html.md, references/tailwind.md
license: MIT
---

# HTML & CSS Skill

Guidance for semantic HTML5, modern CSS layouts, responsive design, and Tailwind CSS.

## Quick Start

```html
<!-- Semantic HTML5 structure -->
<header class="border-b px-4 py-3">
  <nav class="mx-auto flex max-w-7xl items-center justify-between">
    <a href="/" class="text-xl font-bold">Logo</a>
    <ul class="flex gap-4">
      <li><a href="/about" class="hover:text-primary">About</a></li>
      <li><a href="/contact" class="hover:text-primary">Contact</a></li>
    </ul>
  </nav>
</header>

<main class="mx-auto max-w-7xl px-4 py-8">
  <article class="prose prose-slate">
    <h1>Page Title</h1>
    <p>Content goes here...</p>
  </article>
</main>
```

## When to Use

Activate this skill when:
- Creating or editing HTML structure
- Writing CSS for layouts (flexbox, grid)
- Implementing responsive design
- Using Tailwind CSS utility classes
- Ensuring semantic markup and accessibility
- User mentions "HTML", "CSS", "responsive", "layout"

## Critical Rules

1. **Semantic HTML** - Use proper semantic elements (header, nav, main, article, footer)
2. **Accessibility first** - Always include proper ARIA labels and alt text
3. **Mobile-first** - Start with mobile styles, use min-width breakpoints
4. **Utility-first** - Prefer Tailwind utilities over custom CSS
5. **Consistent spacing** - Use spacing scale (0.25rem / 4px base unit)

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | HTML/CSS fundamentals |
| **Semantic HTML** | [semantic-html.md](references/semantic-html.md) | Choosing right elements |
| **Tailwind** | [tailwind.md](references/tailwind.md) | Using Tailwind utilities |

## Quick Reference

### Semantic HTML5 Structure

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Page Title</title>
</head>
<body>
  <!-- Site header -->
  <header>
    <nav>
      <a href="/">Logo</a>
      <ul>
        <li><a href="/page1">Page 1</a></li>
        <li><a href="/page2">Page 2</a></li>
      </ul>
    </nav>
  </header>

  <!-- Main content -->
  <main>
    <article>
      <header>
        <h1>Article Title</h1>
        <time datetime="2024-01-01">January 1, 2024</time>
      </header>
      <section>
        <h2>Section Heading</h2>
        <p>Content...</p>
      </section>
    </article>

    <aside>
      <h3>Sidebar</h3>
      <!-- Sidebar content -->
    </aside>
  </main>

  <!-- Site footer -->
  <footer>
    <p>&copy; 2024 Site Name</p>
  </footer>
</body>
</html>
```

### Tailwind CSS Spacing Scale

```html
<!-- Spacing scale (4px / 0.25rem base) -->
<div class="p-0">   <!-- padding: 0 -->
<div class="p-1">   <!-- padding: 0.25rem (4px) -->
<div class="p-2">   <!-- padding: 0.5rem (8px) -->
<div class="p-4">   <!-- padding: 1rem (16px) -->
<div class="p-6">   <!-- padding: 1.5rem (24px) -->
<div class="p-8">   <!-- padding: 2rem (32px) -->
<div class="p-12">  <!-- padding: 3rem (48px) -->

<!-- Directional spacing -->
<div class="px-4">  <!-- horizontal padding -->
<div class="py-2">  <!-- vertical padding -->
<div class="mt-4">  <!-- margin-top -->
<div class="mb-8">  <!-- margin-bottom -->
```

### Flexbox Layouts

```html
<!-- Horizontal flex container -->
<div class="flex items-center gap-4">
  <div>Item 1</div>
  <div>Item 2</div>
  <div>Item 3</div>
</div>

<!-- Center content -->
<div class="flex items-center justify-center min-h-screen">
  <div>Centered</div>
</div>

<!-- Space between -->
<div class="flex justify-between">
  <div>Left</div>
  <div>Right</div>
</div>

<!-- Vertical flex -->
<div class="flex flex-col gap-2">
  <div>Item 1</div>
  <div>Item 2</div>
  <div>Item 3</div>
</div>

<!-- Responsive flex direction -->
<div class="flex flex-col md:flex-row gap-4">
  <div>Column on mobile, row on desktop</div>
</div>
```

### CSS Grid Layout

```html
<!-- Two column grid -->
<div class="grid grid-cols-2 gap-4">
  <div>1</div>
  <div>2</div>
  <div>3</div>
  <div>4</div>
</div>

<!-- Responsive grid -->
<div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
  <!-- 1 col on mobile, 2 on tablet, 4 on desktop -->
</div>

<!-- Auto-fit grid -->
<div class="grid grid-cols-[repeat(auto-fit,minmax(250px,1fr))] gap-4">
  <!-- Columns that fit, min 250px each -->
</div>

<!-- Named grid areas -->
<div class="grid grid-cols-[200px_1fr] grid-rows-[auto_1fr] gap-4">
  <header class="col-span-2">Header</header>
  <aside>Sidebar</aside>
  <main>Main content</main>
</div>
```

### Responsive Design Patterns

```html
<!-- Mobile-first with breakpoints -->
<div class="w-full md:w-1/2 lg:w-1/3 p-4">
  <!-- Full width on mobile, half on tablet, third on desktop -->
</div>

<!-- Hide/show elements -->
<div class="hidden md:block">
  <!-- Hidden on mobile, visible on tablet+ -->
</div>

<div class="block md:hidden">
  <!-- Visible on mobile only -->
</div>

<!-- Responsive spacing -->
<div class="p-4 md:p-8 lg:p-12">
  <!-- More padding on larger screens -->
</div>

<!-- Responsive text -->
<h1 class="text-2xl md:text-4xl lg:text-5xl">
  Responsive heading
</h1>
```

### Common Tailwind Patterns

```html
<!-- Card -->
<div class="rounded-lg border bg-card p-6 shadow-sm">
  <h3 class="text-lg font-semibold">Card Title</h3>
  <p class="text-muted-foreground">Card description</p>
</div>

<!-- Button -->
<button class="inline-flex items-center justify-center rounded-md bg-primary px-4 py-2 text-sm font-medium text-primary-foreground hover:bg-primary/90">
  Click me
</button>

<!-- Input -->
<input
  type="text"
  class="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
  placeholder="Enter text..."
/>

<!-- Badge -->
<span class="inline-flex items-center rounded-full bg-primary px-2.5 py-0.5 text-xs font-medium text-primary-foreground">
  Badge
</span>

<!-- Alert -->
<div class="rounded-lg border p-4">
  <h5 class="mb-2 font-medium">Alert title</h5>
  <p class="text-sm text-muted-foreground">Alert description</p>
</div>
```

### Accessibility

```html
<!-- Proper heading hierarchy -->
<h1>Page title</h1>
  <h2>Section title</h2>
    <h3>Subsection title</h3>

<!-- Form labels -->
<label for="email">Email</label>
<input id="email" type="email" />

<!-- ARIA labels -->
<button aria-label="Close dialog">×</button>
<div role="status" aria-live="polite">Status message</div>

<!-- Alt text for images -->
<img src="photo.jpg" alt="Description of the image" />

<!-- Skip navigation link -->
<a href="#main-content" class="sr-only focus:not-sr-only">
  Skip to main content
</a>

<!-- Semantic buttons vs links -->
<a href="/page">Navigate to page</a>
<button type="button">Perform action</button>
```

## Related Skills

- **vue-js**: Vue component structure
- **nuxt-ui**: Pre-built components
- **shadcn-vue**: Copy-paste components
- **design-systems**: Design tokens and consistency
