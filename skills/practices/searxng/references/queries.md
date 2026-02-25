# Requêtes SearXNG

Guide pour formuler des requêtes de recherche efficaces.

## Catégories de Recherche

### Général (general)

Résultats web de recherche générale.

```bash
/search "Laravel 12 authentication setup"
/search "Nuxt 4 useFetch example"
/search "how to deploy Tauri app"
```

### IT & Développement (it)

Résultats axés sur le développement.

```bash
/search:it "Rust async await patterns"
/search:it "Docker multi-stage build"
/search:it "Vue 3 composition API tutorial"
```

### Science (science)

Articles et papiers scientifiques.

```bash
/search:science "machine learning algorithms"
/search:science "cryptography fundamentals"
```

### Files (files)

Recherche de fichiers spécifiques.

```bash
/search:files "docker-compose.yml example"
/search:files ".env configuration"
```

## Opérateurs de Recherche

### Phrase Exacte

```bash
"conventional commits format"
```

### Exclusion

```bash
Laravel migration -tutorial    # Exclut les tutoriels
React hooks -class             # Exclut les composants classe
```

### Site Spécifique

```bash
site:laravel.com "migrations"
site:tauri.app "window management"
site:github.com "nuxtor template"
site:stackoverflow.com "rust borrow checker"
```

### Langue

```bash
lang:fr "programmation Rust"
lang:en "Docker containerization"
```

### Dans le Titre

```bash
intitle:"authentication" Laravel
intitle:"Nuxt 4" deployment
```

### Dans l'URL

```bash
inurl:docs "Tauri"
inurl:blog "Laravel 12"
```

## Requêtes par Technologie

### Laravel

```bash
# Installation & Setup
"Laravel 12 installation guide"
"Laravel 12 new features bootstrap/app.php"

# Routing & Controllers
"Laravel route resource controller"
"Laravel route group middleware"

# Database & Eloquent
"Laravel 12 eloquent relationships"
"Laravel migration foreign key"
"Laravel query scope example"

# Authentication
"Laravel 12 authentication Fortify"
"Laravel Sanctum token authentication"

# API
"Laravel API resource collection"
"Laravel API versioning"

# Queue & Jobs
"Laravel queue retry with backoff"
"Laravel job chain example"
```

### Nuxt/Vue

```bash
# Setup
"Nuxt 4 installation guide"
"Nuxt 4 TypeScript setup"

# Composables
"Nuxt useAsyncData example"
"Nuxt useFetch usage"
"Nuxt composables best practices"

# Nuxt UI
"Nuxt UI component examples"
"Nuxt UI form validation"
"Nuxt UI modal dialog"

# Routing
"Nuxt dynamic routes params"
"Nuxt middleware auth"
"Nuxt page meta tags"

# Deployment
"Nuxt 4 production deployment"
"Nuxt vercel build"
```

### Rust/Tauri

```bash
# Setup
"Tauri 2 installation guide"
"Tauri 2 Nuxt integration nuxtor"

# Commands
"Tauri command example"
"Tauri command with parameters"
"Tauri async command"

# Events
"Tauri events frontend Rust"
"Tauri emit listen event"

# Window
"Tauri window management"
"Tauri create new window"

# Rust
"Rust async tokio"
"Rust Result error handling"
"Rust lifetimes explained"
```

### Docker

```bash
# Docker Compose
"Docker compose Laravel Nuxt PostgreSQL"
"Docker compose multi-stage build"

# Dockerfile
"Dockerfile PHP 8.3 fpm"
"Dockerfile Nuxt alpine"
"Docker multi-stage build optimization"

# Networking
"Docker network bridge"
"Docker compose networking"

# Volumes
"Docker named volumes"
"Docker volume persistence"
```

## Recherche de Solutions

### Par Message d'Erreur

```bash
# Copier le message exact
"SQLSTATE[23000]: Integrity constraint violation"
"Hydration mismatch client server Nuxt"
"cannot borrow as mutable"

# Parties clés de l'erreur
"Integrity constraint violation Laravel"
"borrow checker Rust"
```

### Par Problème

```bash
"Laravel N+1 query problem"
"Nuxt hydration error"
"Tauri command not found"
"Docker container exit code 1"
```

### Par Fonctionnalité

```bash
"Laravel authentication API tokens"
"Nuxt file upload example"
"Tauri file system access"
"Docker hot reload development"
```

## Templates de Requêtes

### Pour la Documentation

```bash
"<technology> <version> documentation"
"<technology> <version> <feature> guide"
```

### Pour des Exemples

```bash
"<technology> <feature> example"
"<technology> <feature> tutorial"
"<technology> best practices"
```

### Pour Debugging

```bash
"<error message> <technology>"
"<problem> how to fix <technology>"
"<technology> <error> solution"
```

### Pour Comparaison

```bash
"<technology A> vs <technology B>"
"<technology> alternative to <tool>"
```

## Astuces

1. **Soyez spécifique** : Incluez la version (Laravel 12, Nuxt 4)
2. **Citez le code** : Copiez les messages d'erreur exacts
3. **Utilisez l'anglais** : Plus de résultats en anglais
4. ->**Filtrer par site** : `site:docs.example.com` pour la doc officielle
5. **Affiner progressivement** : Commencez large, puis ajoutez des termes
