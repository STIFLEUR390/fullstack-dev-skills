---
name: debug
description: This skill should be used when the user asks to "debug this", "find the bug", "why isn't this working", "investigate error", "trace issue", "debug code", "fix bug", or needs debugging assistance. Covers debugging strategies for Laravel, Nuxt, Rust, PHP, JavaScript, Docker, and general troubleshooting techniques including breakpoints, logging, stack traces, and common debugging tools.
version: 1.0.0
user-invocable: true
category: practices
tags: [debug, troubleshooting, bug-fixing, investigation, logging]
related-skills: error-resolution, laravel, nuxt-ui, vue-js, php, testing
references: references/overview.md, references/laravel-debug.md, references/nuxt-debug.md, references/rust-debug.md, references/strategies.md
license: MIT
---

# Debug Skill

Techniques et stratégies pour déboguer efficacement vos applications.

## Quick Start

**Laravel** : `tail -f storage/logs/laravel.log` + `dump()` ou `dd()` dans le code

**Nuxt/Vue** : Ouvrir DevTools (F12) → Console, utiliser `console.log()`

**Rust/Tauri** : `RUST_LOG=debug npm run tauri dev` pour les logs Rust

## When to Use

Activez ce skill quand :
- Une erreur se produit et vous ne comprenez pas pourquoi
- Le comportement attendu n'est pas celui observé
- Vous avez besoin de tracer l'exécution du code
- Vous voulez trouver la source d'un bug
- Les tests échouent sans raison claire

## Critical Rules

1. **Isoler le problème** : Reproduire le bug de manière fiable
2. **Commencer par les logs** : Voir les messages d'erreur existants
3. **Binaire search** : Diviser pour régner (commenter/décommenter du code)
4. **Vérifier les données** : Les valeurs des variables sont-elles correctes ?
5. **Documenter** : Noter ce qui a été testé et les résultats

## Reference Guide

| Concept | Reference | Quand consulter |
|---------|-----------|-----------------|
| Laravel Debug | [laravel-debug.md](references/laravel-debug.md) | Problèmes Laravel |
| Nuxt Debug | [nuxt-debug.md](references/nuxt-debug.md) | Problèmes Nuxt/Vue |
| Rust Debug | [rust-debug.md](references/rust-debug.md) | Problèmes Tauri/Rust |
| Stratégies | [strategies.md](references/strategies.md) | Méthodologie générale |

## Quick Reference

### Laravel Debugging

```php
// Dump and die (arrête l'exécution)
dd($variable);

// Dump (continue l'exécution)
dump($variable);

// Dans les controllers
public function index(Request $request)
{
    dd($request->all());
    // ...
}

// Logging
Log::debug('Variable value', ['var' => $variable]);
Log::error('Error occurred', ['exception' => $e->getMessage()]);

// Telescope pour le debug en temps réel
php artisan telescope:install
php artisan telescope
```

### Nuxt/Vue Debugging

```typescript
// Console logging
console.log('Data:', data)
console.error('Error:', error)
console.warn('Warning:', warning)
console.table(users)  // Affiche un tableau

// Vue DevTools
app.config.devtools = true

// Composables avec debug
const { data, error, status } = await useFetch('/api/users')
console.log('Status:', status.value)
console.log('Error:', error.value)
```

### Rust Debugging

```rust
// Print debugging
println!("Debug: {:?}", variable);

// Logging avec env_logger
use log::debug;
debug!("Debug info: {}", value);

// Dans tauri.conf.json pour activer les logs
{
  "build": {
    "beforeBuildCommand": "RUST_LOG=debug npm run build"
  }
}
```

### Stratégies Générales

1. **Reproduire le bug** : Étapes précises pour reproduire
2. **Vérifier les logs** : `tail -f storage/logs/laravel.log`
3. **Isoler** : Commenter le code pour trouver la ligne fautive
4. **Valeurs intermédiaires** : Ajouter des logs aux points clés
5. **Binary search** : Diviser le code en deux, tester chaque moitié

## Outils de Debug

| Outil | Usage | Commande |
|--------|-------|----------|
| **Laravel Telescope** | Debug temps réel | `php artisan telescope` |
| **Laravel Tinker** | REPL Laravel | `php artisan tinker` |
| **Vue DevTools** | Inspector Vue | F12 → Vue |
| **Chrome DevTools** | Web debug | F12 |
| **Xdebug** | PHP step debugger | Configuration IDE |
| **Rust Analyzer** | Rust IDE support | VSCode Extension |
