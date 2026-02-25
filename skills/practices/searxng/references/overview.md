# SearXNG - Vue d'Ensemble

Moteur de recherche respectueux de la vie privée pour trouver de la documentation et des ressources.

## Qu'est-ce que SearXNG

SearXNG est un métamoteur de recherche qui agrège plusieurs moteurs (Google, Bing, DuckDuckGo, Brave) tout en respectant votre vie privée :

- **Pas de tracking** : Ne collecte pas vos données
- **Pas de profilage** : Ne crée pas de profil utilisateur
- **Open source** : Code transparent et auditable
- **Multi-sources** : Résultats de plusieurs moteurs
- **Catégories** : Recherche par type (general, IT, files, etc.)

## Catégories de Recherche

| Catégorie | Description | Exemple |
|-----------|-------------|---------|
| `general` | Web général | Recherche standard |
| `it` | Informatique/développement | Documentation technique |
| `science` | Articles scientifiques | Papiers de recherche |
| `files` | Fichiers et documents | PDF, DOCX, etc. |
| `images` | Images | Recherche d'images |
| `videos` | Vidéos | YouTube, Vimeo |
| `news` | Actualités | Tech news |
| `music` | Musique | Streaming audio |

## Syntaxe de Recherche

### Recherche Simple

```
Laravel 12 authentication
Nuxt 4 useFetch example
```

### Recherche Avancée

```
# Phrase exacte
"conventional commits format"

# Exclusion
Laravel migration -tutorial

# Site spécifique
site:laravel.com "migrations"

# Langue
lang:fr "programmation Rust"

# Dans le titre
intitle:"authentication" Laravel

# Dans l'URL
inurl:docs "Tauri"

# Combinaison
site:github.com "laravel" "docker-compose" inurl:example
```

## Workflow de Recherche Efficace

1. **Définir ce que vous cherchez**
   - Problème spécifique ?
   - Documentation ?
   - Exemple de code ?

2. **Formuler la requête**
   - Inclure la version (Laravel 12, Nuxt 4)
   - Utiliser les termes techniques précis
   - Citer les messages d'erreur exacts

3. **Analyser les résultats**
   - Prioriser les sources officielles
   - Vérifier la date du contenu
   - Comparer plusieurs sources

4. **Extraire l'information**
   - Comprendre la solution
   - Adapter à votre contexte
   - Tester la solution

## Sources Prioritaires

Les résultats de SearXNG proviennent de multiples sources et sont classés par :

- **Score principal** : Pertinence de la réponse
- **Source reputation** : Confiance dans la source
- **Coverage** : Nombre de sources mentionnant le résultat

Sources courantes pour le développement :
- **Documentation officielle** : laravel.com, nuxt.com, tauri.app
- **Stack Overflow** : Questions/réponses techniques
- **GitHub** : Code et exemples
- **DEV.to / Medium** : Tutoriels et articles
- **Blogs officiels** : Release notes, guides

## Bonnes Pratiques

1. **Soyez spécifiques** : "Tauri 2 command example" pas "Tauri help"
2. **Incluez la version** : "Laravel 12" pas "Laravel"
3. **Citez les erreurs** : Copiez le message exact
4. **Filtrez par site** : `site:docs.example.com` pour la doc officielle
5. **Utilisez les catégories** : `:it` pour les sujets techniques
