---
name: nativephp
description: This skill should be used when the user asks to "create a NativePHP app", "build a desktop app with Laravel", "NativePHP window management", "NativePHP menu", "NativePHP notification", "NativePHP dialog", "create mobile app with PHP", "NativePHP Android", "NativePHP iOS", or works with nativephp.com documentation. Covers NativePHP v2 for desktop (Electron-based) and v3 for mobile (iOS/Android), installation, window management, menus, dialogs, notifications, system tray, hot reload, building, and deployment.
version: 1.0.0
user-invocable: true
category: cross-platform
tags: [nativephp, laravel, desktop, mobile, electron, ios, android, php]
related-skills: laravel, php, tauri
references: references/overview.md, references/desktop-v2.md, references/mobile-v3.md, references/patterns.md, references/gotchas.md
versions:
  nativephp-desktop: "2.0"
  nativephp-mobile: "3.0"
  laravel: "12.0"
  php: "8.3"
license: MIT
---

# NativePHP Skill

Framework pour créer des applications desktop (v2) et mobile (v3) natives avec PHP et Laravel.

## Quick Start

**Desktop (v2)**: `composer require nativephp/electron && php artisan native:install` puis `php artisan native:serve`

**Mobile (v3)**: `composer require nativephp/mobile && php artisan native:mobile:install` puis utiliser l'app Jump pour tester

## When to Use

Activez ce skill quand :
- Créer ou modifier une app NativePHP (desktop ou mobile)
- Utiliser des APIs natives (fenêtres, menus, notifications, system tray)
- Builder ou déployer une app NativePHP
- Configurer hot reload ou debugging
- Travailler avec `config/nativephp.php`

## Critical Rules

1. **Toujours vérifier la version** : Desktop v2 (Electron) vs Mobile v3 (iOS/Android)
2. **PHP 8.3+ et Laravel 11+ requis** : NativePHP ne fonctionne pas avec les anciennes versions
3. **Hot reload automatique** : `native:serve` (desktop) ou Jump app (mobile)
4. **Pas de web server pour mobile** : PHP runtime embarqué, pas besoin de serveur

## Reference Guide

| Concept | Reference | Quand consulter |
|---------|-----------|-----------------|
| Installation & Setup | [overview.md](references/overview.md) | Première installation |
| Desktop v2 (Electron) | [desktop-v2.md](references/desktop-v2.md) | App desktop Windows/macOS/Linux |
| Mobile v3 (iOS/Android) | [mobile-v3.md](references/mobile-v3.md) | App mobile native |
| Patterns & Best Practices | [patterns.md](references/patterns.md) | Architecture et patterns |
| Pièges courants | [gotchas.md](references/gotchas.md) | Debugging et problèmes |

## Quick Reference

### Desktop v2 Commands
```bash
php artisan native:serve        # Dev server avec hot reload
php artisan native:build        # Build pour production
php artisan native:dist         # Créer le distribuable
php artisan native:install      # Première installation
```

### Mobile v3 Commands
```bash
php artisan native:mobile:install    # Installation mobile
php artisan native:mobile:build      # Build APK/IPA
# Utiliser l'app Jump pour tester sur device
```

### Window Management
```php
use Native\Laravel\Facades\Window;

// Créer une fenêtre
Window::open('settings')
    ->title('Settings')
    ->width(800)
    ->height(600)
    ->resizable()
    ->minWidth(400);

// Fenêtre principale
Window::default()
    ->title('My App')
    ->width(1200)
    ->height(800);
```

### Menus
```php
use Native\Laravel\Facades\Menu;

Menu::new()
    ->menu('File', [
        Menu::item('New')->onClick('newFile'),
        Menu::item('Open')->onClick('openFile'),
        Menu::separator(),
        Menu::item('Quit')->onClick('quit')->accelerator('CmdOrCtrl+Q'),
    ])
    ->menu('Edit', [
        Menu::item('Undo')->accelerator('CmdOrCtrl+Z'),
        Menu::item('Redo')->accelerator('CmdOrCtrl+Shift+Z'),
    ])
    ->register();
```

### Notifications
```php
use Native\Laravel\Facades\Notifications;

Notifications::new()
    ->title('Hello')
    ->body('Notification from Laravel!')
    ->show();
```

### Dialogs
```php
use Native\Laravel\Facades\Dialog;

// Message dialog
Dialog::new()
    ->title('Confirm')
    ->message('Are you sure?')
    ->buttons(['Cancel', 'OK'])
    ->show();

// File dialog
Dialog::new()
    ->title('Select a file')
    ->forFiles()
    ->asSave()
    ->show();
```

### System Tray
```php
use Native\Laravel\Facades\Tray;

Tray::new()
    ->icon(resource_path('icons/tray-icon.png'))
    ->title('My App')
    ->menu([
        Menu::item('Show')->onClick('showWindow'),
        Menu::item('Quit')->onClick('quit'),
    ])
    ->create();
```

## Configuration

### config/nativephp.php
```php
return [
    'app' => [
        'name' => env('NATIVE_APP_NAME', 'My App'),
        'id' => env('NATIVE_APP_ID', 'com.myapp.app'),
        'version' => env('NATIVE_APP_VERSION', '1.0.0'),
    ],
    'window' => [
        'title' => env('NATIVE_WINDOW_TITLE', 'My App'),
        'width' => 1200,
        'height' => 800,
        'resizable' => true,
        'fullscreen' => false,
    ],
    'services' => [
        // Enabled services: hotkey, window, menu, etc.
    ],
];
```

## Resources

- [Documentation Desktop v2](https://nativephp.com/docs/desktop/2)
- [Documentation Mobile v3](https://nativephp.com/docs/mobile/3)
- [GitHub](https://github.com/nativephp/desktop)
