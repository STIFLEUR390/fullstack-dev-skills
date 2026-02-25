---
name: searxng
description: This skill should be used when the user asks to "search", "find information", "look up", "research", "find documentation", "web search", or needs to find information online. Uses SearXNG privacy-focused search engine to find relevant documentation, examples, solutions, and resources from multiple search engines while respecting user privacy.
version: 1.0.0
user-invocable: true
category: practices
tags: [search, research, documentation, web-search, searxng, privacy]
related-skills: debug, error-resolution, laravel, nuxt-ui
references: references/overview.md, references/queries.md, references/sources.md
license: MIT
---

# Search SearXNG Skill

Recherche d'informations en ligne via le moteur de recherche respectueux de la vie privée SearXNG.

## Quick Start

`/search <votre requête>` ou `/search:code <terme de code>`

## When to Use

Activez ce skill quand :
- Vous cherchez de la documentation
- Vous avez besoin d'exemples de code
- Vous voulez trouver des solutions à un problème
- Vous cherchez des tutoriels ou guides
- Vous avez besoin d'informations sur une technologie

## Comment Poser une Question

### Questions Efficaces

✅ **Bons exemples** :
- "Laravel 12 authentication setup"
- "Nuxt 4 useFetch example"
- "Tauri 2 window management"
- "Rust async await patterns"

❌ **Moins efficaces** :
- "comment faire un truc"
- "ça marche pas"
- "aidez moi"

### Opérateurs de Recherche

```
"exact phrase"        # Recherche exacte
exclude              # Exclut ce mot
site:example.com     # Recherche sur un site spécifique
lang:fr              # Recherche en français
intitle:titre        # Titre contenant "titre"
inurl:path           # URL contenant "path"
```

## Sources de Recherche

SearXNG agrège plusieurs sources :
- **Général** : Google, Bing, DuckDuckGo, Brave
- **Développement** : Stack Overflow, GitHub, DEV.to, Medium
- **Documentation** : ReadTheDocs, official docs
- **Actualités** : Tech blogs, release notes

## Catégories Disponibles

| Catégorie | Description | Recherche |
|-----------|-------------|-----------|
| `general` | Résultats web généraux | Par défaut |
| `science` | Articles scientifiques | `:science` |
| `files` | Fichiers et documents | `:files` |
| `images` | Images | `:images` |
| `videos` | Vidéos | `:videos` |
| `music` | Musique | `:music` |
| `it` | Informatique/développement | `:it` |
| `news` | Actualités | `:news` |
| `social media` | Réseaux sociaux | `:social` |

## Quick Reference

### Recherche par Technologie

```bash
# Laravel
/search "Laravel 12 authentication tutorial"
/search "Laravel eloquent relationship example"
/search site:laravel.com/docs "migrations"

# Nuxt
/search "Nuxt 4 useAsyncData example"
/search "Nuxt UI component usage"
/search site:nuxt.com "composables"

# Rust/Tauri
/search "Tauri 2 command example"
/search "Rust async tokio tutorial"
/search site:doc.rust-lang.org "async"

# Docker
/search "Docker Compose Laravel Nuxt"
/search "multi-stage build optimization"
```

### Recherche de Solutions

```
# Par message d'erreur
/search "SQLSTATE[23000] Integrity constraint violation"

# Par problème
/search "Nuxt hydration mismatch client server"

# Par fonctionnalité
/search "Laravel queue retry with backoff"
```

## Workflow de Recherche Efficace

```
1. Définir ce que vous cherchez
   ↓
2. Formuler une requête précise
   ↓
3. Analyser les résultats (top 5-10)
   ↓
4. Sélectionner les sources pertinentes
   ↓
5. Extraire l'information utile
   ↓
6. Vérifier et appliquer
```

## Tips

1. **Soyez spécifiques** : "Laravel 12 authentication" pas juste "auth"
2. **Utilisez les catégories** : `:it` pour les sujets tech
3. **Filtrez par site** : `site:laravel.com` pour la doc officielle
4. **Citez les erreurs** : Copiez le message d'erreur exact
5. **Précisez la version** : "Tauri 2" pas "Tauri"

## Résultats Prioritaires

SearXNG classe les résultats par pertinence avec :
- **Score principal** : Pertinence globale
- **Source réputation** : Confiance dans la source
- **Coverage** : Nombre de sources mentionnant le résultat
