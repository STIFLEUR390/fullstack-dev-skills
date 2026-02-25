# HTML Sémantique

Guide des éléments HTML5 sémantiques pour une meilleure accessibilité et SEO.

## Pourquoi le HTML Sémantique ?

Le HTML sémantique améliore :
- **Accessibilité** - Les lecteurs d'écran comprennent la structure
- **SEO** - Les moteurs de recherche comprennent le contenu
- **Maintenabilité** - Le code est plus lisible et structuré
- **Styling** - Plus facile à cibler avec CSS

## Hiérarchie des Titres

```html
<!-- Un seul h1 par page -->
<h1>Titre principal de la page</h1>

<article>
  <h2>Section principale</h2>
  <p>Contenu...</p>

  <h3>Sous-section</h3>
  <p>Contenu...</p>

  <h3>Autre sous-section</h3>
  <p>Contenu...</p>

  <h4>Sous-sous-section</h4>
  <p>Contenu...</p>
</article>

<section>
  <h2>Autre section principale</h2>
  <p>Contenu...</p>
</section>

<!-- ❌ Mauvais : saut de niveau -->
<h1>Titre</h1>
<h3>Sous-titre</h3>  <!-- Pas de h2! -->

<!-- ✅ Bon : hiérarchie correcte -->
<h1>Titre</h1>
<h2>Sous-titre</h2>
```

## Éléments Structurels

### header

```html
<!-- En-tête de page -->
<header class="site-header">
  <nav>
    <a href="/">Logo</a>
    <ul>
      <li><a href="/about">À propos</a></li>
      <li><a href="/contact">Contact</a></li>
    </ul>
  </nav>
</header>

<!-- En-tête d'article -->
<article>
  <header>
    <h1>Titre de l'article</h1>
    <p>Publié le <time datetime="2024-01-15">15 janvier 2024</time></p>
    <address>Par <a href="/authors/john">John Doe</a></address>
  </header>
</article>
```

### nav

```html
<!-- Navigation principale -->
<nav aria-label="Navigation principale">
  <ul>
    <li><a href="/">Accueil</a></li>
    <li><a href="/products">Produits</a></li>
    <li><a href="/about">À propos</a></li>
    <li><a href="/contact">Contact</a></li>
  </ul>
</nav>

<!-- Navigation secondaire -->
<nav aria-label="Navigation secondaire">
  <a href="/sitemap">Plan du site</a>
  <a href="/accessibility">Accessibilité</a>
</nav>
```

### main

```html
<!-- Contenu principal unique par page -->
<main>
  <article>
    <h1>Article principal</h1>
    <p>Contenu principal de la page...</p>
  </article>
</main>
```

### article

```html
<!-- Article autonome (peut être distribué) -->
<article>
  <header>
    <h1>Comment apprendre Vue.js</h1>
    <time datetime="2024-01-15">15 janvier 2024</time>
  </header>

  <p>Contenu de l'article...</p>

  <footer>
    <p>Partagé: 125 fois</p>
  </footer>
</article>

<!-- Articles imbriqués (commentaires) -->
<article>
  <h1>Article principal</h1>
  <p>Contenu...</p>

  <article class="comment">
    <header>
      <p>Par <strong>User123</strong></p>
      <time datetime="2024-01-16T10:30">16 janvier à 10:30</time>
    </header>
    <p>Super article !</p>
  </article>
</article>
```

### section

```html
<!-- Section thématique -->
<section>
  <h2>Nos services</h2>
  <p>Description des services...</p>
</section>

<section>
  <h2>Nos tarifs</h2>
  <p>Description des tarifs...</p>
</section>

<!-- Section avec identifiant pour navigation -->
<section id="contact">
  <h2>Contactez-nous</h2>
  <p>Formulaire de contact...</p>
</section>
```

### aside

```html
<!-- Contenu connexe ou complémentaire -->
<aside class="sidebar">
  <h3>Articles connexes</h3>
  <ul>
    <li><a href="/article1">Article 1</a></li>
    <li><a href="/article2">Article 2</a></li>
  </ul>
</aside>

<!-- Encadré dans un article -->
<article>
  <h1>Article principal</h1>
  <p>Contenu...</p>

  <aside>
    <h3>Note</h3>
    <p>Information complémentaire...</p>
  </aside>
</article>
```

### footer

```html
<!-- Pied de page de site -->
<footer class="site-footer">
  <p>&copy; 2024 Mon Site. Tous droits réservés.</p>
  <nav aria-label="Navigation de pied de page">
    <a href="/privacy">Confidentialité</a>
    <a href="/terms">Conditions</a>
    <a href="/cookies">Cookies</a>
  </nav>
  <address>
    Contact: <a href="mailto:info@example.com">info@example.com</a>
  </address>
</footer>

<!-- Pied de page d'article -->
<article>
  <h1>Article</h1>
  <p>Contenu...</p>

  <footer>
    <p>Publié dans: <a href="/category/tech">Technologie</a></p>
    <p>Tags: <a href="/tags/vue">Vue</a>, <a href="/tags/nuxt">Nuxt</a></p>
  </footer>
</article>
```

## Éléments de Contenu

### figure et figcaption

```html
<!-- Image avec légende -->
<figure>
  <img src="sunset.jpg" alt="Coucher de soleil sur la plage">
  <figcaption>Fig 1. Coucher de soleil à Nice, août 2023</figcaption>
</figure>

<!-- Code avec légende -->
<figure>
  <pre><code>function hello() {
  console.log('Hello World!');
}</code></pre>
  <figcaption>Fig 2. Fonction hello en JavaScript</figcaption>
</figure>
```

### time

```html
<!-- Date lisible par machine -->
<time datetime="2024-01-15">15 janvier 2024</time>

<!-- Date et heure -->
<time datetime="2024-01-15T14:30">15 janvier 2024 à 14h30</time>

<!-- Date relative -->
<time datetime="2024-01-15">il y a 2 jours</time>

<!-- Durée -->
<time datetime="PT2H30M">2 heures 30 minutes</time>
```

### mark

```html
<!-- Texte surligné pour pertinence -->
<p>
  Le <mark>HTML sémantique</mark> améliore l'accessibilité et le SEO.
</p>
```

### abbr et dfn

```html
<!-- Abréviation -->
<abbr title="HyperText Markup Language">HTML</abbr>

<!-- Définition -->
<p>
  <dfn id="html">HTML</dfn> est un langage de balisage...
  Plus loin, on peut y faire référence avec <a href="#html">l'HTML</a>.
</p>
```

### data

```html
<!-- Données lisibles par machine -->
<p>
  Score: <data value="95">95%</data>
</p>

<p>
  Prix: <data value="29.99" unit="EUR">29,99 €</data>
</p>
```

## Formulaires

```html
<!-- Association explicite label-input -->
<label for="email">Email</label>
<input id="email" type="email" name="email" required>

<!-- Association implicite (moins accessible) -->
<label>
  Email
  <input type="email" name="email" required>
</label>

<!-- Groupe de champs -->
<fieldset>
  <legend>Coordonnées</legend>

  <div>
    <label for="name">Nom</label>
    <input id="name" type="text" name="name">
  </div>

  <div>
    <label for="email">Email</label>
    <input id="email" type="email" name="email">
  </div>
</fieldset>

<!-- Select avec optgroup -->
<label for="country">Pays</label>
<select id="country" name="country">
  <optgroup label="Europe">
    <option value="fr">France</option>
    <option value="de">Allemagne</option>
  </optgroup>
  <optgroup label="Amérique">
    <option value="us">États-Unis</option>
    <option value="ca">Canada</option>
  </optgroup>
</select>
```

## Tables

```html
<table>
  <caption>Liste des utilisateurs</caption>

  <thead>
    <tr>
      <th scope="col">Nom</th>
      <th scope="col">Email</th>
      <th scope="col">Rôle</th>
    </tr>
  </thead>

  <tbody>
    <tr>
      <th scope="row">John Doe</th>
      <td>john@example.com</td>
      <td>Admin</td>
    </tr>
    <tr>
      <th scope="row">Jane Smith</th>
      <td>jane@example.com</td>
      <td>User</td>
    </tr>
  </tbody>

  <tfoot>
    <tr>
      <td colspan="3">Total: 2 utilisateurs</td>
    </tr>
  </tfoot>
</table>
```

## Accessibilité

### ARIA Labels

```html
<!-- Liens sans texte explicite -->
<a href="/page" aria-label="Voir la page précédente">
  <Icon name="arrow-left" />
</a>

<!-- Boutons avec icônes -->
<button aria-label="Fermer la fenêtre">
  <Icon name="close" />
</button>

<!-- Navigation avec label -->
<nav aria-label="Navigation principale">
  <!-- Liens -->
</nav>

<!-- Régions live pour mises à jour dynamiques -->
<div aria-live="polite" aria-atomic="true">
  <p>{{ message }}</p>
</div>

<!-- États et propriétés -->
<button aria-expanded="false" aria-controls="menu">
  Menu
</button>
<div id="menu" hidden>
  <!-- Menu items -->
</div>
```

### Skip Links

```html
<body>
  <!-- Lien d'évitement pour navigation clavier -->
  <a href="#main-content" class="skip-link">
    Aller au contenu principal
  </a>

  <header>...</header>

  <main id="main-content">
    <!-- Contenu principal -->
  </main>
</body>

<style>
.skip-link {
  position: absolute;
  top: -40px;
  left: 0;
  padding: 8px;
  background: #000;
  color: #fff;
  text-decoration: none;
}

.skip-link:focus {
  top: 0;
}
</style>
```

## Checklist

- [ ] Un seul `<h1>` par page
- [ ] Hiérarchie de titres sans saut de niveau
- [ ] `<main>` pour le contenu principal
- [ ] `<nav>` avec `aria-label` descriptif
- [ ] `<label>` associé à chaque `<input>`
- [ ] `alt` descriptif pour chaque `<img>`
- [ ] `[hidden]` ou `aria-hidden` pour contenu décoratif
- [ ] `lang` attribute sur `<html>`
- [ ] Structure correcte `<thead>`, `<tbody>`, `<tfoot>` pour les tables
