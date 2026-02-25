# HTML & CSS - Vue d'Ensemble

Guide des fondamentaux HTML5 et CSS3 pour le développement web moderne.

## HTML5

### Structure de Base

```html
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="description" content="Description de la page pour les moteurs de recherche">
  <title>Titre de la page</title>

  <!-- Open Graph pour les réseaux sociaux -->
  <meta property="og:title" content="Titre">
  <meta property="og:description" content="Description">
  <meta property="og:image" content="/image.jpg">

  <!-- Favicon -->
  <link rel="icon" type="image/svg+xml" href="/favicon.svg">

  <!-- Stylesheets -->
  <link rel="stylesheet" href="/styles.css">
</head>
<body>
  <!-- Contenu de la page -->
</body>
</html>
```

### Éléments Sémantiques

```html
<body>
  <!-- En-tête du site -->
  <header>
    <nav>
      <a href="/">Logo</a>
      <ul>
        <li><a href="/page1">Page 1</a></li>
        <li><a href="/page2">Page 2</a></li>
      </ul>
    </nav>
  </header>

  <!-- Navigation principale -->
  <nav aria-label="Navigation principale">
    <!-- Liens de navigation -->
  </nav>

  <!-- Contenu principal -->
  <main>
    <!-- Section d'article -->
    <article>
      <header>
        <h1>Titre de l'article</h1>
        <time datetime="2024-01-15">15 janvier 2024</time>
      </header>

      <section>
        <h2>Sous-titre</h2>
        <p>Contenu de l'article...</p>
      </section>

      <aside>
        <h3>Encadré</h3>
        <p>Contenu connexe...</p>
      </aside>
    </article>

    <!-- Section de commentaires -->
    <section id="comments">
      <h2>Commentaires</h2>
      <!-- Liste de commentaires -->
    </section>
  </main>

  <!-- Barre latérale -->
  <aside>
    <h3>Liens connexes</h3>
    <ul>
      <li><a href="/link1">Lien 1</a></li>
      <li><a href="/link2">Lien 2</a></li>
    </ul>
  </aside>

  <!-- Pied de page -->
  <footer>
    <p>&copy; 2024 Mon Site</p>
    <nav aria-label="Navigation de pied de page">
      <a href="/privacy">Confidentialité</a>
      <a href="/terms">Conditions</a>
    </nav>
  </footer>
</body>
```

### Métadonnées Importantes

```html
<head>
  <!-- SEO de base -->
  <meta name="description" content="Description concise et pertinente">
  <meta name="keywords" content="mots, clés, pertinents">
  <meta name="author" content="Auteur du contenu">

  <!-- Open Graph (Facebook, LinkedIn) -->
  <meta property="og:type" content="website">
  <meta property="og:url" content="https://example.com/page">
  <meta property="og:title" content="Titre de la page">
  <meta property="og:description" content="Description de la page">
  <meta property="og:image" content="https://example.com/image.jpg">

  <!-- Twitter Card -->
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="Titre de la page">
  <meta name="twitter:description" content="Description de la page">
  <meta name="twitter:image" content="https://example.com/image.jpg">

  <!-- Canonical URL -->
  <link rel="canonical" href="https://example.com/page">

  <!-- Alternatives de langue -->
  <link rel="alternate" hreflang="fr" href="https://example.com/fr/page">
  <link rel="alternate" hreflang="en" href="https://example.com/en/page">

  <!-- Favicon -->
  <link rel="icon" type="image/svg+xml" href="/favicon.svg">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png">

  <!-- Theme color pour mobile -->
  <meta name="theme-color" content="#000000">

  <!-- Viewport -->
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
```

## CSS3

### Sélecteurs

```css
/* Sélecteur de classe */
.button { }

/* Sélecteur d'ID */
#header { }

/* Sélecteur d'attribut */
input[type="text"] { }
a[href^="https"] { }
[data-theme="dark"] { }

/* Sélecteurs de pseudo-classe */
a:hover { }
button:focus { }
input:focus-visible { }
input:checked { }
tr:nth-child(even) { }

/* Sélecteurs de pseudo-élément */
::before { }
::after { }
::placeholder { }

/* Combinateurs */
/* Descendant */
header nav a { }

/* Enfant direct */
ul > li { }

/* Frère adjacent */
h2 + p { }

/* Frère général */
h2 ~ p { }

/* Chaînage */
.button.primary.large { }
```

### Box Model

```css
.box {
  /* Largeur du contenu */
  width: 300px;

  /* Hauteur du contenu */
  height: 200px;

  /* Padding interne */
  padding: 16px;
  padding-top: 8px;
  padding-right: 16px;
  padding-bottom: 8px;
  padding-left: 16px;
  /* Shorthand: top right bottom left */
  padding: 8px 16px 8px 16px;
  /* Shorthand: vertical horizontal */
  padding: 8px 16px;

  /* Bordure */
  border: 1px solid #ccc;
  border-width: 1px;
  border-style: solid;
  border-color: #ccc;
  border-radius: 4px;

  /* Marge externe */
  margin: 16px;
  margin: 8px 16px;  /* vertical horizontal */
  margin: auto;      /* Centrage horizontal */

  /* Box sizing */
  box-sizing: content-box;  /* Par défaut */
  box-sizing: border-box;   /* Inclut padding et border dans width/height */
}
```

### Flexbox

```css
/* Conteneur flex */
.flex-container {
  display: flex;
  flex-direction: row;         /* row | row-reverse | column | column-reverse */
  flex-wrap: nowrap;           /* nowrap | wrap | wrap-reverse */
  justify-content: flex-start; /* flex-start | flex-end | center | space-between | space-around | space-evenly */
  align-items: stretch;        /* flex-start | flex-end | center | stretch | baseline */
  gap: 16px;                   /* Espace entre les éléments */
  row-gap: 8px;
  column-gap: 16px;
}

/* Élément flex */
.flex-item {
  flex-grow: 0;      /* 0 = ne grandit pas, 1 = grandit pour remplir */
  flex-shrink: 1;    /* 1 = peut rétrécir, 0 = ne rétrécit pas */
  flex-basis: auto;  /* Taille de base : auto | width | content */
  flex: 0 1 auto;    /* Shorthand */

  align-self: auto;  /* Override align-items : auto | flex-start | flex-end | center */
}

/* Patterns courants */
/* Centrage horizontal et vertical */
.center {
  display: flex;
  justify-content: center;
  align-items: center;
}

/* Barre de navigation */
.navbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

/* Grille simple */
.grid {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
}
.grid > * {
  flex: 1 1 200px;  /* Minimum 200px, grandit et rétrécit */
}
```

### CSS Grid

```css
/* Conteneur grid */
.grid-container {
  display: grid;
  grid-template-columns: 1fr 1fr 1fr;  /* 3 colonnes égales */
  grid-template-rows: auto 1fr;        /* 2 lignes */
  gap: 16px;

  /* Unités alternatives */
  grid-template-columns: repeat(3, 1fr);           /* Répète 3 fois */
  grid-template-columns: 200px 1fr 2fr;           /* Tailles fixes et flexibles */
  grid-template-columns: minmax(200px, 1fr);      /* Min 200px, max 1fr */

  /* Nommer les zones */
  grid-template-areas:
    "header header header"
    "sidebar main main"
    "footer footer footer";
}

/* Élément grid */
.grid-item {
  grid-column: 1 / 3;      /* De la ligne 1 à 3 */
  grid-row: 1 / 2;         /* De la colonne 1 à 2 */
  grid-area: main;         /* Par nom de zone */

  justify-self: start;     /* Alignement horizontal */
  align-self: start;       /* Alignement vertical */
  place-self: start end;   /* Shorthand */
}

/* Patterns courants */
/* Grille responsive */
.responsive-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 16px;
}

/* Grille avec sidebar */
.layout {
  display: grid;
  grid-template-columns: 250px 1fr;
  grid-template-rows: auto 1fr auto;
  grid-template-areas:
    "header header"
    "sidebar main"
    "footer footer";
  min-height: 100vh;
}
```

## Positionnement

```css
/* Static (par défaut) */
.static {
  position: static;
}

/* Relative - par rapport à sa position normale */
.relative {
  position: relative;
  top: 10px;
  left: 20px;
}

/* Absolute - par rapport au parent positionné */
.absolute {
  position: absolute;
  top: 0;
  right: 0;
}

/* Fixed - par rapport à la fenêtre */
.fixed {
  position: fixed;
  bottom: 20px;
  right: 20px;
}

/* Sticky - reste visible lors du scroll */
.sticky {
  position: sticky;
  top: 0;
}

/* Z-index */
.layer-1 { z-index: 1; }
.layer-2 { z-index: 2; }
.modal { z-index: 1000; }
```

## Prochaines Étapes

- Voir [semantic-html.md](semantic-html.md) pour les éléments sémantiques
- Voir [tailwind.md](tailwind.md) pour les classes utilitaires
