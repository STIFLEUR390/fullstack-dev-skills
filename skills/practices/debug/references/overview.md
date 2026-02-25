# Debug - Vue d'Ensemble

Techniques et outils pour déboguer vos applications.

## Approche Systématique

```
1. Comprendre → 2. Reproduire → 3. Isoler → 4. Corriger → 5. Vérifier
```

## Outils par Technologie

### Laravel

| Outil | Usage | Commande |
|-------|-------|----------|
| **dd()** | Dump and die | `dd($variable)` |
| **dump()** | Dump sans arrêt | `dump($variable)` |
| **Log** | Logging dans fichier | `Log::debug()` |
| **Telescope** | Debug temps réel | `php artisan telescope` |
| **Tinker** | REPL interactif | `php artisan tinker` |
| **Debugbar** | Barre de debug | Package laravel-debugbar |

### Nuxt/Vue

| Outil | Usage | Méthode |
|-------|-------|---------|
| **console.log** | Logging | `console.log(data)` |
| **DevTools** | Inspector Vue | F12 → Vue |
| **useDevtools** | Activer DevTools | `app.config.devtools = true` |
| **Nuxt DevTools** | Extension Nuxt | Installation navigateur |

### Rust/Tauri

| Outil | Usage | Configuration |
|-------|-------|---------------|
| **println!** | Print debugging | `println!("{:?}", var)` |
| **log::debug!** | Logging structuré | `RUST_LOG=debug` |
| **Rust Analyzer** | IDE support | Extension VSCode |

### Docker

| Outil | Usage | Commande |
|-------|-------|----------|
| **logs** | Voir logs conteneur | `docker logs -f container` |
| **exec** | Exécuter commande | `docker-compose exec app bash` |
| **inspect** | Inspecter conteneur | `docker inspect container` |

## Patterns de Debug

### 1. Binary Search

Commenter la moitié du code pour isoler le problème.

### 2. Minimal Reproducible Example

Créer le plus petit exemple qui reproduit le bug.

### 3. Rubber Ducking

Expliquer le code à haute voix pour structurer sa pensée.

### 4. Logging Stratégique

Ajouter des logs aux points de décision clés.

### 5. Differential Debugging

Comparer ce qui marche vs ce qui ne marche pas.
