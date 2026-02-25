# NativePHP Desktop v2

Version pour applications desktop basée sur Electron.

## Installation

```bash
composer require nativephp/electron
php artisan native:install
```

L'installation crée :
- `config/nativephp.php` - Configuration
- `resources/js/` - Frontend JavaScript (optionnel)
- `resources/app-icons/` - Icônes de l'application

## Configuration

### config/nativephp.php

```php
return [
    'app' => [
        'name' => env('NATIVE_APP_NAME', 'My App'),
        'id' => env('NATIVE_APP_ID', 'com.example.myapp'),
        'version' => env('NATIVE_APP_VERSION', '1.0.0'),
        'author' => env('NATIVE_APP_AUTHOR', 'Your Name'),
        'description' => env('NATIVE_APP_DESCRIPTION', 'My Description'),
        'copyright' => env('NATIVE_APP_COPYRIGHT', 'Copyright © 2024'),
    ],

    'window' => [
        'title' => env('NATIVE_WINDOW_TITLE', 'My App'),
        'width' => 1200,
        'height' => 800,
        'minWidth' => 400,
        'minHeight' => 300,
        'resizable' => true,
        'frame' => true,
        'transparent' => false,
        'fullscreen' => false,
        'kiosk' => false,
    ],

    'services' => [
        // Services actifs
        // 'hotkey', 'window', 'menu', 'dialog', 'notification',
        // 'tray', 'clipboard', 'screen', 'child-process'
    ],
];
```

## Window Management

### Fenêtre Principale

```php
use Native\Laravel\Facades\Window;

// Configurer la fenêtre par défaut
Window::default()
    ->title('My Application')
    ->width(1200)
    ->height(800)
    ->minWidth(800)
    ->minHeight(600)
    ->resizable(true)
    ->alwaysOnTop(false);
```

### Fenêtres Additionnelles

```php
// Ouvrir une nouvelle fenêtre
Window::open('settings')
    ->route('settings')  // Route Laravel ou URL
    ->title('Settings')
    ->width(800)
    ->height(600)
    ->resizable()
    ->minWidth(400);

// Fenêtre sans cadre (frameless)
Window::open('splash')
    ->route('splash')
    ->width(400)
    ->height(300)
    ->frame(false)
    ->resizable(false)
    ->alwaysOnTop();

// Fenêtre transparente
Window::open('widget')
    ->width(300)
    ->height(200)
    ->transparent(true)
    ->alwaysOnTop();
```

### Contrôle de Fenêtre

```php
// Depuis un contrôleur ou une action
use Native\Laravel\Facades\Window as WindowFacade;

class WindowController extends Controller
{
    public function close()
    {
        WindowFacade::close();
    }

    public function minimize()
    {
        WindowFacade::minimize();
    }

    public function maximize()
    {
        WindowFacade::maximize();
    }

    public function fullscreen()
    {
        WindowFacade::fullscreen();
    }

    public function focus()
    {
        WindowFacade::focus();
    }

    public function hide()
    {
        WindowFacade::hide();
    }

    public function show()
    {
        WindowFacade::show();
    }
}
```

## Menus

### Menu Application

```php
use Native\Laravel\Facades\Menu;

Menu::new()
    ->appMenu(
        'My App', [
            Menu::item('About')->event('app.about'),
            Menu::separator(),
            Menu::item('Hide')->accelerator('CmdOrCtrl+H'),
            Menu::item('Hide Others')->accelerator('CmdOrCtrl+Shift+H'),
            Menu::separator(),
            Menu::item('Quit')->accelerator('CmdOrCtrl+Q')->event('app.quit'),
        ]
    )
    ->submenu('File', [
        Menu::item('New')->accelerator('CmdOrCtrl+N')->event('file.new'),
        Menu::item('Open')->accelerator('CmdOrCtrl+O')->event('file.open'),
        Menu::separator(),
        Menu::item('Save')->accelerator('CmdOrCtrl+S')->event('file.save'),
        Menu::item('Save As')->accelerator('CmdOrCtrl+Shift+S')->event('file.saveAs'),
    ])
    ->submenu('Edit', [
        Menu::item('Undo')->accelerator('CmdOrCtrl+Z'),
        Menu::item('Redo')->accelerator('CmdOrCtrl+Shift+Z'),
        Menu::separator(),
        Menu::item('Cut')->accelerator('CmdOrCtrl+X'),
        Menu::item('Copy')->accelerator('CmdOrCtrl+C'),
        Menu::item('Paste')->accelerator('CmdOrCtrl+V'),
        Menu::separator(),
        Menu::item('Select All')->accelerator('CmdOrCtrl+A'),
    ])
    ->submenu('View', [
        Menu::item('Reload')->accelerator('CmdOrCtrl+R'),
        Menu::item('Toggle Developer Tools')->accelerator('CmdOrCtrl+Shift+I'),
        Menu::separator(),
        Menu::item('Toggle Full Screen')->accelerator('F11'),
    ])
    ->submenu('Window', [
        Menu::item('Minimize')->event('window.minimize'),
        Menu::item('Zoom')->event('window.zoom'),
    ])
    ->submenu('Help', [
        Menu::item('Documentation')->url('https://example.com/docs'),
        Menu::item('Report Issue')->url('https://github.com/example/issues'),
    ])
    ->register();
```

### Context Menu

```php
// Menu contextuel personnalisé
Menu::new()
    ->append(Menu::item('Copy')->event('copy'))
    ->append(Menu::item('Paste')->event('paste'))
    ->append(Menu::separator())
    ->append(Menu::item('Delete')->event('delete'))
    ->registerAsContextMenu();
```

### Menu dans System Tray

```php
use Native\Laravel\Facades\Tray;

Tray::new()
    ->icon(resource_path('app-icons/tray.png'))
    ->title('My App')
    ->menu([
        Menu::item('Show')->event('tray.show'),
        Menu::item('Hide')->event('tray.hide'),
        Menu::separator(),
        Menu::item('Quit')->event('tray.quit'),
    ])
    ->create();
```

## Dialogs

### Message Dialog

```php
use Native\Laravel\Facades\Dialog;

// Simple message
Dialog::new()
    ->title('Information')
    ->message('Operation completed successfully!')
    ->show();

// Confirmation
Dialog::new()
    ->title('Confirm Action')
    ->message('Are you sure you want to delete this file?')
    ->buttons(['Cancel', 'Delete'])
    ->defaultButton(0)
    ->cancelButton(0)
    ->show();

// Avertissement
Dialog::new()
    ->title('Warning')
    ->message('This action cannot be undone!')
    ->type('warning')
    ->show();

// Erreur
Dialog::new()
    ->title('Error')
    ->message('An error occurred while processing your request.')
    ->type('error')
    ->show();
```

### File Dialog

```php
// Ouvrir un fichier
$file = Dialog::new()
    ->title('Select a file')
    ->forFiles()
    ->asOpen()
    ->show();

// Ouvrir plusieurs fichiers
$files = Dialog::new()
    ->title('Select files')
    ->forFiles()
    ->asOpen()
    ->multiple()
    ->show();

// Sauvegarder un fichier
$path = Dialog::new()
    ->title('Save file')
    ->forFiles()
    ->asSave()
    ->defaultPath('document.txt')
    ->show();

// Sélectionner un dossier
$folder = Dialog::new()
    ->title('Select a folder')
    ->forFolders()
    ->show();
```

## Notifications

```php
use Native\Laravel\Facades\Notifications;

// Notification simple
Notifications::new()
    ->title('New Message')
    ->body('You have received a new message from John.')
    ->show();

// Notification avec timeout
Notifications::new()
    ->title('Download Complete')
    ->body('Your file has been downloaded successfully.')
    ->timeout(5000)  // 5 secondes
    ->show();

// Notification avec clic
Notifications::new()
    ->title('Update Available')
    ->body('A new version of the app is available.')
    ->onClick(route('update'))
    ->show();

// Supprimer notification
Notifications::delete($notificationId);
```

## Clipboard

```php
use Native\Laravel\Facades\Clipboard;

// Lire le texte
$text = Clipboard::text();

// Écrire du texte
Clipboard::text('Hello, World!');

// Lire une image
$image = Clipboard::image();

// Écrire une image
Clipboard::image($imagePath);

// Effacer le presse-papiers
Clipboard::clear();
```

## Global Shortcuts

```php
use Native\Laravel\Facades\GlobalShortcut;

// Enregistrer un raccourci global
GlobalShortcut::register('CmdOrCtrl+Shift+S', function () {
    // Action à exécuter
    Log::info('Shortcut triggered');
});

// Avec une route
GlobalShortcut::register('CmdOrCtrl+Shift+N', route('notes.new'));

// Désenregistrer
GlobalShortcut::unregister('CmdOrCtrl+Shift+S');

// Désenregistrer tous
GlobalShortcut::unregisterAll();
```

## Screen

```php
use Native\Laravel\Facades\Screen;

// Obtenir tous les écrans
$screens = Screen::all();

// Écran principal
$primaryScreen = Screen::primary();

// Dimensions de l'écran
$width = Screen::width();
$height = Screen::height();

// Position du curseur
$point = Screen::cursorPosition();
$x = $point->x;
$y = $point->y;
```

## Child Processes

```php
use Native\Laravel\ChildProcess;

// Lancer un processus
$process = ChildProcess::start('node', ['script.js']);

$process->onData(function ($data) {
    Log::info('Process output: ' . $data);
});

$process->onError(function ($error) {
    Log::error('Process error: ' . $error);
});

$process->onExit(function ($code) {
    Log::info('Process exited with code: ' . $code);
});

// Arrêter un processus
$process->stop();
```

## Commandes Artisan

```bash
# Lancer le serveur de développement
php artisan native:serve

# Build pour la plateforme actuelle
php artisan native:build

# Build pour toutes les plateformes
php artisan native:build --all

# Créer le distribuable
php artisan native:dist

# Vider le cache
php artisan native:clear
```

## Events

Les événements déclenchés par NativePHP :

```php
// Dans EventServiceProvider
protected $listen = [
    \Native\Laravel\Events\AppStarted::class => [
        AppStartedListener::class,
    ],
    \Native\Laravel\Events\AppReady::class => [
        AppReadyListener::class,
    ],
    \Native\Laravel\Events\AppClosing::class => [
        AppClosingListener::class,
    ],
];
```

## Déploiement

### macOS

```bash
# Build pour macOS
php artisan native:build --target macos

# Signer l'app (nécessaire pour distribution)
codesign --deep --force --verify --verbose \
    --sign "Developer ID Application: Your Name" \
    build/mac/MyApp.app
```

### Windows

```bash
# Build pour Windows
php artisan native:build --target windows

# L'installeur est créé dans build/windows/
```

### Linux

```bash
# Build pour Linux (AppImage, deb, rpm)
php artisan native:build --target linux

# L'AppImage est créé dans build/linux/
```

## Debugging

```bash
# Ouvrir les DevTools (F12 ou Cmd+Option+I)
php artisan native:serve --debug

# Activer les logs
LOG_LEVEL=debug
```

## Ressources

- [Documentation Desktop v2](https://nativephp.com/docs/desktop/2)
- [Upgrade Guide](https://nativephp.com/docs/desktop/2/upgrade-guide)
- [GitHub](https://github.com/nativephp/desktop)
