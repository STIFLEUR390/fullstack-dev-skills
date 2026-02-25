# Laravel Debug

Techniques de débogage pour Laravel 12.

## Outils Natifs

### dd() et dump()

```php
// dd() - Dump and Die (arrête l'exécution)
dd($variable);
dd($user, $request->all());
dd(User::all());

// dump() - Dump sans arrêter
dump($variable);
dump($request);
```

### Logging

```php
// Channels disponibles
Log::debug($message);
Log::info($message);
Log::warning($message);
Log::error($message);
Log::critical($message);

// Avec contexte
Log::info('User logged in', ['user_id' => $user->id, 'ip' => $request->ip()]);

// Vers un fichier spécifique
Log::channel('payment')->info('Payment processed', ['order_id' => $order->id]);
```

### Telescope

```bash
# Installation
composer require laravel/telescope --dev
php artisan telescope:install
php artisan migrate
```

### Tinker (REPL)

```bash
php artisan tinker

# Dans Tinker
>>> $user = User::find(1);
>>> $user->email;
>>> $user->update(['name' => 'Updated']);
```

## Debug des Routes

```bash
# Lister toutes les routes
php artisan route:list

# Filtrer
php artisan route:list --path=users
php artisan route:list --method=GET

# Voir les middleware
php artisan route:list -v
```

## Debug des Requêtes

### Dans un contrôleur

```php
public function store(Request $request)
{
    // Voir toutes les données
    dd($request->all());

    // Voir les fichiers uploadés
    dd($request->allFiles());

    // Voir les headers
    dd($request->headers->all());
}
```

### HTTP Client Debug

```php
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

$response = Http::withOptions([
    'debug' => true,  // Affiche les infos de requête
])->get('https://api.example.com/users');

// Voir la réponse
dd($response->json(), $response->status(), $response->headers());
```

## Debug des Queries

### Voir les queries exécutées

```php
// Dans un contrôleur
DB::enableQueryLog();

$user = User::with('posts')->find(1);

dd(DB::getQueryLog());
```

### N+1 Query Detection

```bash
# Installer le package
composer require beyondcode/laravel-query-detector

# Les requêtes N+1 seront affichées dans le browser
```

## Debug des Jobs

```php
// Dans la méthode handle du Job
public function handle()
{
    dump('Job started processing');

    // Log la progression
    Log::info('Processing item', ['item' => $this->item->id]);

    $result = $this->process();

    dump('Job finished', ['result' => $result]);
}
```

### Queue Worker

```bash
# Mode verbose
php artisan queue:work --verbose

# Voir les jobs échoués
php artisan queue:failed
php artisan queue:retry all
```

## Debug des Exceptions

### Exception Handler

```php
// app/Exceptions/Handler.php
public function report(Throwable $e)
{
    // Toujours logger les exceptions
    Log::error($e->getMessage(), [
        'exception' => get_class($e),
        'file' => $e->getFile(),
        'line' => $e->getLine(),
        'trace' => $e->getTraceAsString(),
    ]);

    parent::report($e);
}

public function render($request, Throwable $e)
{
    // En dev, voir l'exception complète
    if (app()->debug()) {
        return response()->json([
            'error' => get_class($e),
            'message' => $e->getMessage(),
            'file' => $e->getFile(),
            'line' => $e->getLine(),
            'trace' => $e->getTrace(),
        ], 500);
    }

    return parent::render($request, $e);
}
```

## Debug des Migrations

```bash
# Voir le SQL qui sera exécuté
php artisan migrate --pretend

# Rollback et re-migrate
php artisan migrate:refresh

# Avec seed
php artisan migrate:fresh --seed
```

## Debug de la Configuration

```bash
# Voir toutes les valeurs de config
php artisan config:cache

# Voir une config spécifique
php artisan tinker
>>> config('app.timezone');
>>> config('database.connections.pgsql');

# Vider le cache
php artisan config:clear
```

## Debug du Cache

```bash
# Vider tous les caches
php artisan optimize:clear

# Cache spécifique
php artisan cache:clear
php artisan route:clear
php artisan view:clear
php artisan config:clear
php artisan event:clear
```

## Outils Supplémentaires

### Laravel Debugbar

```bash
composer require barryvdh/laravel-debugbar --dev
php artisan vendor:publish --provider="Barryvdh\Debugbar\ServiceProvider"
```

### Clockwork

```bash
composer require itsgoingd/clockwork
php artisan clockwork:install
```

### Dump Server

```bash
# En local
php artisan dump-server

# Depuis l'app
dump($variable);  // S'affiche dans le terminal
```

## Debug en Production

```php
// Activation conditionnelle
if (app()->debug() && app()->environment('local')) {
    dd($variable);
}

// Toujours logger (jamais dd() en prod!)
Log::debug('Variable value', ['var' => $variable]);
```
