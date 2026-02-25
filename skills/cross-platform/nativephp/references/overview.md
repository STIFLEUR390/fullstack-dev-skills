# NativePHP - Vue d'Ensemble

NativePHP est un framework qui permet de créer des applications **desktop** (v2) et **mobile** (v3) natives en utilisant PHP et Laravel.

## Versions

| Version | Type | Plateformes | Backend |
|---------|------|-------------|---------|
| **v2** | Desktop | Windows, macOS, Linux | Electron |
| **v3** | Mobile | iOS, Android | PHP runtime embarqué |

## Prérequis

- **PHP 8.3+**
- **Laravel 11+** (ou Laravel 12)
- **Node.js** (pour desktop v2 - Electron)
- **Xcode** (pour build iOS, v3)
- **Android Studio** (pour build Android, v3)

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    NativePHP Application                     │
├─────────────────────────────────────────────────────────────┤
│  Frontend (Vue.js / React / Blade / Livewire)               │
├─────────────────────────────────────────────────────────────┤
│  Laravel Application (Routes, Controllers, Models)           │
├─────────────────────────────────────────────────────────────┤
│  NativePHP Facades (Window, Menu, Dialog, Notification)     │
├─────────────────────────────────────────────────────────────┤
│  Native Bridge (Desktop: Electron / Mobile: Native APIs)    │
├─────────────────────────────────────────────────────────────┤
│  Platform (Windows/macOS/Linux / iOS/Android)               │
└─────────────────────────────────────────────────────────────┘
```

## Installation

### Desktop v2 (Electron)

```bash
# 1. Installer le package
composer require nativephp/electron

# 2. Publier la configuration
php artisan native:install

# 3. Lancer le serveur de développement
php artisan native:serve

# 4. Build pour production
php artisan native:build
```

### Mobile v3 (iOS/Android)

```bash
# 1. Installer le package
composer require nativephp/mobile

# 2. Publier la configuration
php artisan native:mobile:install

# 3. Tester avec l'app Jump (dispo sur App Store et Play Store)
# Jump se connecte à votre environnement de dev

# 4. Build pour production
php artisan native:mobile:build
```

## Concepts Fondamentaux

### 1. Facades API

NativePHP fournit des facades Laravel pour interagir avec les APIs natives :

```php
use Native\Laravel\Facades\Window;
use Native\Laravel\Facades\Menu;
use Native\Laravel\Facades\Dialog;
use Native\Laravel\Facades\Notifications;
use Native\Laravel\Facades\Tray;
use Native\Laravel\Facades\Clipboard;
use Native\Laravel\Facades\GlobalShortcut;
```

### 2. Configuration

La configuration se fait dans `config/nativephp.php` :

```php
return [
    'app' => [
        'name' => 'My Application',
        'id' => 'com.example.myapp',
        'version' => '1.0.0',
    ],
    'window' => [
        'title' => 'My App',
        'width' => 1200,
        'height' => 800,
        'resizable' => true,
        'frame' => true,
        'transparent' => false,
    ],
    'services' => [
        // Services à activer
    ],
];
```

### 3. Hot Reload

**Desktop**: `php artisan native:serve` avec hot reload automatique

**Mobile**: Utiliser l'app Jump qui se connecte à votre environnement de développement

## Services Disponibles

| Service | Desktop v2 | Mobile v3 | Description |
|---------|------------|-----------|-------------|
| Window | ✅ | ✅ | Gestion des fenêtres |
| Menu | ✅ | ✅ | Menus application |
| Dialog | ✅ | ✅ | Boîtes de dialogue |
| Notifications | ✅ | ✅ | Notifications système |
| System Tray | ✅ | ❌ | Icône zone de notification |
| Clipboard | ✅ | ✅ | Presse-papiers |
| Global Shortcuts | ✅ | ❌ | Raccourcis clavier globaux |
| Screen | ✅ | ❌ | Informations écran |
| File System | ✅ | ✅ | Accès fichiers système |

## Workflow de Développement

### Desktop
```
1. Créer projet Laravel
2. Installer nativephp/electron
3. Configurer config/nativephp.php
4. Développer l'app (Laravel + frontend)
5. php artisan native:serve (dev)
6. php artisan native:build (production)
7. Distribuer les exécutables
```

### Mobile
```
1. Créer projet Laravel
2. Installer nativephp/mobile
3. Configurer config/nativephp.php
4. Développer l'app (Laravel + frontend)
5. Tester avec Jump app
6. php artisan native:mobile:build (production)
7. Publier sur stores
```

## Différences Desktop vs Mobile

| Caractéristique | Desktop v2 | Mobile v3 |
|-----------------|------------|-----------|
| Runtime | Electron | PHP natif |
| Taille bundle | ~100MB | ~15MB |
| Web server | Oui | Non (embarqué) |
| System Tray | Oui | Non |
| Global Shortcuts | Oui | Non |
| Touch gestures | Limité | Natif |
| App Store | Non | Oui (Apple/Google) |

## Bonnes Pratiques

1. **Séparer la logique**: Garder le code métier dans Laravel, utiliser les facades NativePHP uniquement pour l'interaction UI native
2. **Gérer les états**: Utiliser le localStorage ou une base SQLite pour les données offline
3. **Responsive design**: UI qui s'adapte aux différentes tailles d'écran
4. **Gestion des erreurs**: Toujours gérer les permissions refusées (notifications, fichiers, etc.)
5. **Testing**: Tester sur toutes les plateformes cibles avant release

## Ressources

- [Desktop v2 Docs](https://nativephp.com/docs/desktop/2)
- [Mobile v3 Docs](https://nativephp.com/docs/mobile/3)
- [GitHub Desktop](https://github.com/nativephp/desktop)
- [GitHub Mobile](https://github.com/nativephp/mobile)
