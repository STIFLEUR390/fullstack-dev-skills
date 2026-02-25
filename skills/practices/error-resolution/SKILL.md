---
name: error-resolution
description: This skill should be used when encountering errors, exceptions, or failures that need resolution. Can ask clarifying questions to understand context, error messages, stack traces, and reproduction steps before providing solutions. Covers Laravel exceptions, Nuxt errors, Rust panics, JavaScript errors, Docker issues, and general troubleshooting with the ability to ask for more information when needed.
version: 1.0.0
user-invocable: true
category: practices
tags: [error-resolution, troubleshooting, exceptions, errors, problem-solving]
related-skills: debug, laravel, nuxt-ui, vue-js, php, docker
references: references/overview.md, references/laravel-errors.md, references/nuxt-errors.md, references/rust-errors.md, references/common-errors.md
license: MIT
---

# Error Resolution Skill

Résout les erreurs en analysant le contexte et proposant des solutions.

## Quick Start

Quand vous rencontrez une erreur, fournissez:
1. **Le message d'erreur complet**
2. **La stack trace** si disponible
3. **Le code concerné**
4. **Les étapes pour reproduire**

## When to Use

Activez ce skill quand :
- Une erreur s'affiche (PHP, JS, Rust, etc.)
- Une exception est levée
- Un crash se produit
- Un test échoue
- Le comportement est inattendu

## Approche de Résolution

```
1. Comprendre l'erreur
   ↓
2. Analyser le contexte
   ↓
3. Identifier la cause racine
   ↓
4. Proposer des solutions
   ↓
5. Vérifier la résolution
```

## Questions Fréquentes

Si l'erreur n'est pas claire, ce skill peut poser:

- **Quelle action avez-vous effectuée ?**
- **Quel est le message d'erreur complet ?**
- **Quels sont les derniers changements ?**
- **Quelle est votre environnement ?** (OS, versions)
- **Est-ce reproductible ?**
- **Qu'attendiez-vous vs qu'avez-vous obtenu ?**

## Types d'Erreurs

### Laravel

```php
// Erreurs courantes
Illuminate\Database\QueryException        // SQL errors
Illuminate\Validation\ValidationException // Validation errors
Illuminate\Auth\AuthenticationException    // Auth errors
Symfony\Component\HttpKernel\Exception\NotFoundHttpException // 404
```

### Nuxt/Vue

```javascript
// Erreurs courantes
ReferenceError                              // Variable undefined
TypeError                                   // Type error
500 Server Error                             // API error
404 Not Found                                // Route not found
Hydration mismatch                           // Nuxt SSR issue
```

### Rust

```rust
// Erreurs courantes
panic!("...")                                // Explicit panic
unwrap() on None/Err                         // Unwrap panic
? operator returning Err                     // Propagated error
borrow checker error                         // Ownership issue
```

## Stratégies de Résolution

### 1. Lire le Message d'Erreur

```
❌ "Erreur SQL"
✅ "SQLSTATE[23000]: Integrity constraint violation: 1048 Column 'email' cannot be null"
```

### 2. Suivre la Stack Trace

```
Error: Call to undefined method App\Models\User::foobar()
    in /app/Models/User.php:42
    #42 /app/Controllers/UserController.php:15
    #15 /app/routes/web.php:8
```

Regarder d'abord la **première ligne** après "Error" - c'est la cause.

### 3. Vérifier les Versions

```bash
# Laravel
php artisan --version
composer show laravel/framework

# Nuxt
npm list nuxt

# Rust
rustc --version
```

### 4. Chercher dans les Logs

```bash
# Laravel
tail -f storage/logs/laravel.log

# Nginx/Docker
docker logs -f container-name

# Rust (avec RUST_LOG)
RUST_LOG=debug cargo run
```

## Solutions par Type d'Erreur

### Null/Undefined

```
Laravel:  Utiliser ?? ou ?-> au lieu de ->
Nuxt:     Utiliser optional chaining (?.) ou ??
Rust:     Utiliser Option<?> et unwrap_or()
```

### Type Errors

```
PHP:      Vérifier les types PHPDoc
JS/TS:    Utiliser TypeScript, vérifier les interfaces
Rust:     Vérifier les types, utiliser as_ref()
```

### Import/Require

```
Laravel:  Vérifier composer.json + composer dump-autoload
Nuxt:    Vérifier nuxt.config.ts + auto-imports
Rust:    Vérifier Cargo.toml + use statements
```

## Quand Demander de l'Aide

Si après investigation l'erreur persiste:
1. Documenter ce qui a été testé
2. Fournir un exemple minimal reproductible
3. Inclure les versions de toutes les dépendances
4. Expliquer le résultat attendu vs obtenu
