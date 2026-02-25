# NativePHP Patterns

## Patterns Recommandés

### 1. Service Pattern pour les APIs natives

Créer des services Laravel pour encapsuler l'interaction avec NativePHP.

```php
// app/Services/Native/WindowService.php
namespace App\Services\Native;

use Native\Laravel\Facades\Window;

class WindowService
{
    public function openSettings(): void
    {
        Window::open('settings')
            ->route('settings')
            ->title('Settings')
            ->width(800)
            ->height(600)
            ->resizable()
            ->minWidth(400);
    }

    public function openAbout(): void
    {
        Window::open('about')
            ->route('about')
            ->title('About')
            ->width(500)
            ->height(400)
            ->resizable(false);
    }

    public function closeAllWindows(): void
    {
        Window::closeAll();
    }
}

// Utilisation
app(WindowService::class)->openSettings();
```

### 2. Event-Driven Architecture

Utiliser les événements Laravel pour la communication entre le frontend et le backend.

```php
// app/Events/NativeEvent.php
namespace App\Events;

class NativeEvent
{
    public function __construct(
        public readonly string $event,
        public readonly array $data = []
    ) {}
}

// app/Listeners/NativeEventListener.php
namespace App\Listeners;

class NativeEventListener
{
    public function handle(NativeEvent $event): void
    {
        match ($event->event) {
            'window.open' => $this->openWindow($event->data),
            'notification.show' => $this->showNotification($event->data),
            'dialog.confirm' => $this->showDialog($event->data),
            default => null,
        };
    }

    private function openWindow(array $data): void
    {
        Window::open($data['window'])->route($data['route']);
    }

    // ...
}
```

### 3. Configuration per Environment

Différentes configurations pour dev et prod.

```php
// config/nativephp.php
return [
    'app' => [
        'name' => env('NATIVE_APP_NAME', 'My App'),
        'id' => env('NATIVE_APP_ID', 'com.example.myapp'),
    ],

    'window' => [
        'title' => env('NATIVE_WINDOW_TITLE', 'My App'),
        'width' => env('NATIVE_WINDOW_WIDTH', 1200),
        'height' => env('NATIVE_WINDOW_HEIGHT', 800),
    ],

    'development' => env('NATIVE_DEV_MODE', false),
];
```

### 4. Hot Reload Pattern

Activer le hot reload seulement en développement.

```php
// app/Providers/NativeServiceProvider.php
public function boot(): void
{
    if (config('nativephp.development')) {
        // Enable hot reload
        Artisan::call('native:serve');
    }
}
```

### 5. Menu Builder Pattern

Construire les menus de façon programmatique.

```php
// app/Services/Native/MenuBuilder.php
namespace App\Services\Native;

use Native\Laravel\Facades\Menu;

class MenuBuilder
{
    public function buildMainMenu(): void
    {
        Menu::new()
            ->appMenu($this->appMenuItems())
            ->submenus($this->submenus())
            ->register();
    }

    protected function appMenuItems(): array
    {
        return [
            Menu::item('About')->event('app.about'),
            Menu::separator(),
            Menu::item('Quit')->accelerator('CmdOrCtrl+Q')->event('app.quit'),
        ];
    }

    protected function submenus(): array
    {
        return [
            'File' => $this->fileMenu(),
            'Edit' => $this->editMenu(),
            'View' => $this->viewMenu(),
        ];
    }

    protected function fileMenu(): array
    {
        return [
            Menu::item('New')->accelerator('CmdOrCtrl+N')->event('file.new'),
            Menu::item('Open')->accelerator('CmdOrCtrl+O')->event('file.open'),
            Menu::separator(),
            Menu::item('Save')->accelerator('CmdOrCtrl+S')->event('file.save'),
        ];
    }

    // ...
}
```

### 6. Action Pattern pour les callbacks

Utiliser des classes Action pour gérer les callbacks des menus.

```php
// app/Actions/Native/OpenSettingsAction.php
namespace App\Actions\Native;

class OpenSettingsAction
{
    public function __invoke(): void
    {
        Window::open('settings')->route('settings');
    }
}

// Dans les routes
Route::native('settings', OpenSettingsAction::class);
```

### 7. Repository Pattern pour Offline Data

Stocker les données offline avec SQLite.

```php
// app/Repositories/OfflineRepository.php
namespace App\Repositories;

use Illuminate\Support\Facades\DB;

class OfflineRepository
{
    public function save(array $data): void
    {
        DB::connection('sqlite')
            ->table('offline_data')
            ->insert($data);
    }

    public function getAll(): array
    {
        return DB::connection('sqlite')
            ->table('offline_data')
            ->get()
            ->toArray();
    }

    public function sync(): void
    {
        $data = $this->getAll();

        foreach ($data as $item) {
            // Sync with server
            Http::post('https://api.example.com/sync', $item);
        }

        // Clear synced data
        DB::connection('sqlite')
            ->table('offline_data')
            ->delete();
    }
}
```

### 8. Factory Pattern pour Windows

Créer des fenêtres avec une factory.

```php
// app/Factories/WindowFactory.php
namespace App\Factories;

use Native\Laravel\Facades\Window;

class WindowFactory
{
    public static function create(string $type, array $options = []): void
    {
        $config = match ($type) {
            'settings' => [
                'route' => 'settings',
                'title' => 'Settings',
                'width' => 800,
                'height' => 600,
                'resizable' => true,
            ],
            'about' => [
                'route' => 'about',
                'title' => 'About',
                'width' => 500,
                'height' => 400,
                'resizable' => false,
            ],
            'editor' => [
                'route' => 'editor',
                'title' => 'Editor',
                'width' => 1200,
                'height' => 800,
                'resizable' => true,
                'minWidth' => 800,
                'minHeight' => 600,
            ],
            default => null,
        };

        if ($config === null) {
            return;
        }

        Window::open($type)
            ->route($config['route'])
            ->title($config['title'])
            ->width($options['width'] ?? $config['width'])
            ->height($options['height'] ?? $config['height'])
            ->resizable($options['resizable'] ?? $config['resizable']);
    }
}

// Utilisation
WindowFactory::create('settings');
WindowFactory::create('editor', ['width' => 1400]);
```

### 9. Notification Service

Centraliser la gestion des notifications.

```php
// app/Services/NotificationService.php
namespace App\Services;

use Native\Laravel\Facades\Notifications;

class NotificationService
{
    public function success(string $title, string $message): void
    {
        Notifications::new()
            ->title($title)
            ->body($message)
            ->show();
    }

    public function error(string $title, string $message): void
    {
        Notifications::new()
            ->title($title)
            ->body($message)
            ->timeout(0)
            ->show();
    }

    public function info(string $title, string $message): void
    {
        Notifications::new()
            ->title($title)
            ->body($message)
            ->timeout(5000)
            ->show();
    }
}
```

### 10. Sync Service Pattern

Gérer la synchronisation offline/online.

```php
// app/Services/SyncService.php
namespace App\Services;

class SyncService
{
    public function __construct(
        private OfflineRepository $offline,
        private ApiClient $api
    ) {}

    public function sync(): void
    {
        if (!$this->isOnline()) {
            return;
        }

        // Sync offline data to server
        $this->syncUp();

        // Sync server data to local
        $this->syncDown();
    }

    private function isOnline(): bool
    {
        return checkdnsrr('example.com', 'A');
    }

    private function syncUp(): void
    {
        $data = $this->offline->getPendingSync();

        foreach ($data as $item) {
            $this->api->post('/sync', $item);
            $this->offline->markAsSynced($item['id']);
        }
    }

    private function syncDown(): void
    {
        $data = $this->api->get('/data');

        foreach ($data as $item) {
            $this->offline->save($item);
        }
    }
}
```

## Anti-Patterns à Éviter

### 1. Logique native dans les contrôleurs

```php
// ❌ Mauvais
class UserController extends Controller
{
    public function store(Request $request)
    {
        $user = User::create($request->validated());

        Notifications::new()->title('User created')->show();

        return response()->json($user);
    }
}

// ✅ Bon
class UserController extends Controller
{
    public function __construct(
        private NotificationService $notifications
    ) {}

    public function store(Request $request)
    {
        $user = User::create($request->validated());

        $this->notifications->success('Success', 'User created');

        return response()->json($user);
    }
}
```

### 2. Configuration hardcoded

```php
// ❌ Mauvais
Window::open('settings')
    ->width(800)  // Hardcoded
    ->height(600);

// ✅ Bon
Window::open('settings')
    ->width(config('nativephp.window.settings.width'))
    ->height(config('nativephp.window.settings.height'));
```

### 3. Oublier la gestion des erreurs

```php
// ❌ Mauvais
Dialog::new()->show();

// ✅ Bon
try {
    Dialog::new()->show();
} catch (\Exception $e) {
    Log::error('Dialog error: ' . $e->getMessage());
}
```

## Conventions de Nommage

| Type | Convention | Exemple |
|------|-----------|---------|
| Service | `*Service` | `WindowService`, `NotificationService` |
| Action | `*Action` | `OpenSettingsAction` |
| Factory | `*Factory` | `WindowFactory` |
| Repository | `*Repository` | `OfflineRepository` |
| Event | `*Event` | `NativeEvent` |
| Listener | `*Listener` | `NativeEventListener` |
