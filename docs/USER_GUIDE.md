# Guide d'Utilisation des Skills Fullstack Dev

Guide complet pour utiliser les skills **fullstack-dev-skills** dans Claude Code.

## Table des Matières

1. [Introduction](#introduction)
2. [Installation](#installation)
3. [Structure des Skills](#structure-des-skills)
4. [Utilisation des Skills](#utilisation-des-skills)
5. [Skills par Catégorie](#skills-par-catégorie)
6. [Bonnes Pratiques](#bonnes-pratiques)
7. [Dépannage](#dépannage)

---

## Introduction

Les **fullstack-dev-skills** sont une collection de 17 skills professionnels pour Claude Code, conçus pour un développeur fullstack travaillant avec :

- **Laravel 11+** - Framework PHP
- **Nuxt UI v4** - Composants Vue
- **Vue.js 3** - Composition API
- **PHP 8.3+** - Types modernes
- **MySQL 8+** & **PostgreSQL 16+** - Bases de données
- **Docker** - Conteneurs
- **Git** - Workflows
- **REST API** & **GraphQL** - APIs
- **Testing**, **Security**, **Code Review**, **Documentation**
- **shadcn-vue**, **Design Systems**

---

## Installation

### 1. Cloner le Projet

```bash
cd /home/herold/Téléchargements/claude-skills/github
cd fullstack-dev-skills
```

### 2. Synchroniser vers Claude Code

```bash
./scripts/sync-skills.sh
```

### 3. Redémarrer Claude Code

Fermez et rouvrez Claude Code pour charger les nouveaux skills.

---

## Structure des Skills

Chaque skill suit cette structure :

```
skills/<category>/<skill-name>/
├── SKILL.md                    # Point d'entrée (~300-500 tokens)
└── references/                 # Documentation détaillée
    ├── overview.md             # Vue d'ensemble
    ├── patterns.md             # Patterns et anti-patterns
    ├── gotchas.md              # Pièges courants
    └── templates/              # Templates de code
        ├── basic.md
        └── advanced.md
```

### Fichier SKILL.md

Le fichier `SKILL.md` contient :

- **Frontmatter YAML** - Métadonnées du skill
- **Quick Start** - Exemple rapide
- **When to Use** - Quand utiliser le skill
- **Critical Rules** - Règles à respecter
- **Reference Guide** - Liens vers les fichiers de référence
- **Quick Reference** - Exemples de code

### Fichiers references

Les fichiers dans `references/` sont chargés à la demande selon le contexte :

- **overview.md** - Vue d'ensemble de la technologie
- **patterns.md** - Patterns de conception
- **gotchas.md** - Erreurs courantes et solutions
- **templates/** - Code complet à copier-coller

---

## Utilisation des Skills

### Activation Automatique

Les skills s'activent automatiquement selon le contexte :

```bash
# Claude détecte que vous travaillez sur Laravel
# → Le skill Laravel est activé automatiquement

# Claude voit des fichiers .vue
# → Le skill Vue.js est activé automatiquement

# Vous mentionnez "API design"
# → Le skill API est activé
```

### Invocation Manuelle

Vous pouvez aussi invoquer un skill directement :

```
Utilise le skill Laravel pour créer un contrôleur pour la gestion des utilisateurs.
```

---

## Skills par Catégorie

### Backend

#### Laravel

**Quand l'utiliser :**
- Création de contrôleurs, modèles, migrations
- Définition de routes et middlewares
- Utilisation d'Actions, Form Requests, Resources
- Files queues, events, testing

**Exemples :**
```bash
/laravel:model Créer un modèle User avec relations
/laravel:controller Générer un contrôleur avec Action injection
/laravel:migrate Créer une migration pour la table orders
```

**Fichiers de référence :**
- `overview.md` - Vue d'ensemble Laravel 11+
- `patterns.md` - Patterns (Actions, Services, Repositories)
- `gotchas.md` - Pièges courants
- `templates/` - Controllers, Models, Migrations, etc.

---

#### PHP

**Quand l'utiliser :**
- Classes PHP 8.3+ avec types
- Design patterns en PHP
- Standard library PHP

**Exemples :**
```bash
/php:class Créer une classe PHP avec readonly properties
/php:function Créer une fonction PHP typée
```

---

#### GraphQL

**Quand l'utiliser :**
- Schéma GraphQL avec Lighthouse
- Définition de types, queries, mutations
- Resolvers optimisés avec @lazy

**Exemples :**
```bash
/graphql:schema Définir un schéma GraphQL
/graphql:resolver Créer un resolver avec dataloader
```

---

#### REST API

**Quand l'utiliser :**
- Design d'API RESTful
- Validation des données
- Gestion des erreurs
- Versioning d'API

**Exemples :**
```bash
/api:design Concevoir une ressource API
/api:errors Gérer les erreurs d'API
```

---

### Database

#### MySQL

**Quand l'utiliser :**
- Schéma MySQL 8+
- Queries optimisées
- Indexes et performance

**Exemples :**
```bash
/mysql:table Créer une table MySQL avec indexes
/mysql:query Écrire une query MySQL optimisée
/mysql:index Ajouter un index sur une colonne
```

---

#### PostgreSQL

**Quand l'utiliser :**
- PostgreSQL 16+ avec JSONB
- Types avancés (arrays, hstore)
- Extensions (pgcrypto, PostGIS)

**Exemples :**
```bash
/postgresql:jsonb Utiliser JSONB pour des données flexibles
/postgresql:array Créer et interroger des arrays PostgreSQL
```

---

### Frontend

#### Nuxt UI

**Quand l'utiliser :**
- Composants Nuxt UI v4
- Formulaires avec validation
- Theming avec Tailwind Variants

**Exemples :**
```bash
/ui:button Créer un bouton Nuxt UI personnalisé
/ui:form Créer un formulaire avec validation Zod
/ui:modal Utiliser un modal pour afficher du contenu
```

---

#### Vue.js

**Quand l'utiliser :**
- Vue 3 Composition API
- Composables réutilisables
- Système de réactivité

**Exemples :**
```bash
/vue:component Créer un composant avec script setup
/vue:composable Créer un composable réutilisable
/vue:reactive Utiliser ref, reactive, computed
```

---

#### shadcn-vue

**Quand l'utiliser :**
- Composants shadcn-vue accessibles
- Radix Vue primitives
- Copy-paste depuis shadcn-vue.com

**Exemples :**
```bash
/shadcn:add Ajouter un composant shadcn-vue
/shadcn:custom Personnaliser un composant
```

---

#### HTML/CSS

**Quand l'utiliser :**
- HTML5 sémantique
- CSS3 moderne
- Tailwind CSS utilities

**Exemples :**
```bash
/html:structure Créer une structure HTML sémantique
/css:layout Créer un layout avec Flexbox/Grid
/tailwind:utility Utiliser les utilitaires Tailwind
```

---

### DevOps

#### Docker

**Quand l'utiliser :**
- Dockerfiles multi-stage
- Docker Compose pour le développement
- Optimisation des images

**Exemples :**
```bash
/docker:file Créer un Dockerfile optimisé
/docker:compose Créer un docker-compose.yml
```

---

### Practices

#### Git

**Quand l'utiliser :**
- Git workflows (feature branches, Gitflow)
- Conventional commits
- Rebase et merge conflicts

**Exemples :**
```bash
/git:branch Créer une branche feature
/git:commit Créer un commit conventionnel
/git:rebase Faire un rebase interactif
```

---

#### Testing

**Quand l'utiliser :**
- Pest (Laravel)
- Vitest (Nuxt)
- Playwright (E2E)
- TDD/BDD workflows

**Exemples :**
```bash
/test:pest Écrire un test Pest Laravel
/test:vitest Créer un test Vitest
/test:e2e Créer un test Playwright
```

---

#### Security

**Quand l'utiliser :**
- OWASP Top 10
- Laravel auth & validation
- Encryption et hashing

**Exemples :**
```bash
/security:audit Auditer la sécurité d'une application
/security:owasp Appliquer les principes OWASP
```

---

#### Code Review

**Quand l'utiliser :**
- Patterns de review
- Checklist de vérification
- Feedback constructif

**Exemples :**
```bash
/review:pr Faire une review de PR
/review:code Review un code spécifique
```

---

#### Documentation

**Quand l'utiliser :**
- Documentation API (PHPDoc)
- README.md
- Comments de code

**Exemples :**
```bash
/docs:api Documenter une API REST
/docs:readme Créer un README pour un projet
/docs:phpdoc Ajouter PHPDoc à une classe
```

---

## Bonnes Pratiques

### 1. Start Small

Commencez par utiliser 2-3 skills et ajoutez-en progressivement.

**Recommandé pour commencer :**
1. **Laravel** - Framework principal backend
2. **Nuxt UI** - Composants frontend
3. **Git** - Workflow de développement

### 2. Laissez Claude Décider

Claude est intelligent - il choisira le bon skill automatiquement selon :

- Le langage du fichier (.php → Laravel, .vue → Vue.js)
- Le contexte (migration → Laravel ou DB)
- Vos requêtes ("API" → skill API)

### 3. Références Progressives

Les skills chargent les références seulement au besoin :

```
SKILL.md (toujours chargé, ~400 tokens)
    ↓
references/overview.md (si besoin, ~1000 tokens)
    ↓
references/patterns.md (si besoin, ~1500 tokens)
```

### 4. Combinez les Skills

Les skills peuvent se référencer mutuellement :

- **Laravel** → **MySQL/PostgreSQL** pour les migrations
- **Vue.js** → **Nuxt UI** pour les composants
- **API** → **Laravel** pour l'implémentation

---

## Dépannage

### Skills ne s'activent pas

```bash
# 1. Vérifiez la synchronisation
ls ~/.claude/skills/fullstack-dev-skills/

# 2. Re-synchronisez
cd /home/herold/Téléchargements/claude-skills/github/fullstack-dev-skills
./scripts/sync-skills.sh

# 3. Redémarrez Claude Code
```

### Documentation non chargée

Les références sont chargées à la demande. Si une référence n'est pas chargée :

1. Vérifiez que le fichier existe
2. Le nom du fichier dans `references:` doit correspondre

### Conflits avec d'autres Skills

Si vous avez d'autres skills installés, assurez-vous que :

- Les noms sont uniques
- Les frontmatter ne sont pas en conflit

---

## Exemples d'Utilisation

### Scénario 1 : Créer une API Laravel complète

```
Utilise les skills Laravel et API REST pour créer une API RESTful complète pour une application de gestion de livres avec :

1. Routes avec versioning
2. Contrôleurs minces avec Actions
3. Validation des requêtes
4. Resources pour les réponses
5. Gestion des erreurs
```

### Scénario 2 : Créer un Dashboard Nuxt UI

```
Utilise les skills Nuxt UI et Vue.js pour créer un dashboard avec :

1. Layout avec Sidebar et Navbar
2. Table de données avec pagination
3. Filtres et tri
4. Modal pour les formulaires
5. Notifications toast
```

### Scénario 3 : Mettre en place une stratégie de tests

```
Utilise les skills Testing et Git pour :

1. Configurer Pest pour Laravel
2. Configurer Vitest pour Nuxt
3. Créer des tests E2E avec Playwright
4. Configurer conventional commits pour les branches de tests
```

---

## Ressources

### Documentation du Projet

- `README.md` - Documentation principale
- `docs/SKILL-TEMPLATE.md` - Template de création de skills
- `.claude-plugin/marketplace.json` - Liste de tous les skills

### Scripts Utilitaires

- `scripts/sync-skills.sh` - Synchronisation vers ~/.claude/skills/
- `scripts/validate-skills.sh` - Validation de la structure
- `scripts/sync-context7.sh` - Synchronisation Context7

---

## Prochaines Étapes

1. ✅ **Installation** - Skills synchronisés dans Claude Code
2. ✅ **Utilisation** - Commencez à utiliser les skills dans vos tâches
3. ⏳ **Personnalisation** - Adaptez les skills selon vos besoins
4. ⏳ **Contribution** - Partagez vos améliorations !

---

**Bonne utilisation de vos skills ! 🚀**
