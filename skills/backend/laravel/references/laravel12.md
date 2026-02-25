# Laravel 12 - Nouveautés et Changements

Guide des nouveautés et changements structurels de Laravel 12.

## Changements Majeurs

### 1. Configuration Centralisée (bootstrap/app.php)

Laravel 12 centralise toute la configuration dans `bootstrap/app.php`, remplaçant :

- ~~`app/Http/Kernel.php`~~ → Utiliser `withMiddleware()`
- ~~`app/Exceptions/Handler.php`~~ → Utiliser `withExceptions()`

```php
<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware) {
        // Configuration des middleware
    })
    ->withExceptions(function (Exceptions $exceptions) {
        // Configuration des exceptions
    })
    ->create();
```

### 2. Configuration des Middleware

**Ancienne approche (Laravel 10 et avant) :**

```php
// app/Http/Kernel.php
protected $middleware = [
    // \App\Http\Middleware\TrustProxies::class,
];

protected $middlewareGroups = [
    'web' => [
        \App\Http\Middleware\EncryptCookies::class,
        \Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse::class,
        \Illuminate\Session\Middleware\StartSession::class,
        \Illuminate\View\Middleware\ShareErrorsFromSession::class,
        \App\Http\Middleware\VerifyCsrfToken::class,
        \Illuminate\Routing\Middleware\SubstituteBindings::class,
    ],
    'api' => [
        // \Laravel\Sanctum\Http\Middleware\EnsureFrontendRequestsAreStateful::class,
        'throttle:api',
        \Illuminate\Routing\Middleware\SubstituteBindings::class,
    ],
];
```

**Nouvelle approche (Laravel 12) :**

```php
// bootstrap/app.php
->withMiddleware(function (Middleware $middleware) {
    // Middleware globaux
    $middleware->statefulApi();

    // Alias de middleware
    $middleware->alias([
        'verified' => \App\Http\Middleware\EnsureEmailIsVerified::class,
    ]);

    // Groupes de middleware
    $middleware->group('web', [
        \App\Http\Middleware\EncryptCookies::class,
        \Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse::class,
        \Illuminate\Session\Middleware\StartSession::class,
        \Illuminate\View\Middleware\ShareErrorsFromSession::class,
        \App\Http\Middleware\VerifyCsrfToken::class,
        \Illuminate\Routing\Middleware\SubstituteBindings::class,
    ]);

    $middleware->group('api', [
        'throttle:api',
        \Illuminate\Routing\Middleware\SubstituteBindings::class,
    ]);

    // Middleware pour certaines routes
    $middleware->redirectGuestsTo('/login');

    // Désactiver CSRF pour certaines routes
    $middleware->validateCsrfTokens(except: [
        'stripe/*',
        'http://example.com/foo/bar',
        'http://example.com/foo/*',
    ]);
})
```

### 3. Gestion des Exceptions

**Ancienne approche (Laravel 10 et avant) :**

```php
// app/Exceptions/Handler.php
namespace App\Exceptions;

use Illuminate\Foundation\Exceptions\Handler as ExceptionHandler;
use Throwable;

class Handler extends ExceptionHandler
{
    public function register()
    {
        $this->reportable(function (Throwable $e) {
            if ($this->shouldReport($e)) {
                Log::error($e->getMessage());
            }
        });

        $this->renderable(function (Throwable $e, $request) {
            if ($e instanceof ModelNotFoundException) {
                return response()->json([
                    'error' => 'Resource not found'
                ], 404);
            }
        });
    }
}
```

**Nouvelle approche (Laravel 12) :**

```php
// bootstrap/app.php
->withExceptions(function (Exceptions $exceptions) {
    // Reporting des exceptions
    $exceptions->report(function (Throwable $e) {
        if (app()->bound('sentry')) {
            app('sentry')->captureException($e);
        }
    });

    // Rendering des exceptions
    $exceptions->render(function (Throwable $e, Request $request) {
        if ($e instanceof ModelNotFoundException) {
            return response()->json([
                'error' => 'Resource not found'
            ], 404);
        }
    });

    // Validation exceptions
    $exceptions->render(function (ValidationException $e, Request $request) {
        if ($request->expectsJson()) {
            return response()->json([
                'message' => 'Validation failed',
                'errors' => $e->errors(),
            ], 422);
        }
    });

    // Stop l'evaluation si l'exception est gérée
    $exceptions->stop(function (Throwable $e) {
        return $e instanceof ValidationException;
    });

    // Response HTTP par status
    $exceptions->respond(function (Response $response) {
        if ($response->status() === 404) {
            return response()->json([
                'error' => 'Not found'
            ], 404);
        }
    });
})
```

### 4. Répertoires Supprimés

Les répertoires et fichiers suivants **n'existent plus** dans Laravel 12 :

```
❌ app/Exceptions/          → Utiliser bootstrap/app.php
❌ app/Exceptions/Handler.php
❌ app/Http/Kernel.php       → Utiliser bootstrap/app.php
```

### 5. Nouveaux Starter Kits

Laravel 12 introduit des starter kits modernisés :

#### React Starter Kit

```bash
composer require laravel/breeze --dev
php artisan breeze:install react

# Inclut :
# - React 18 avec Vite
# - Inertia 2
# - TypeScript
# - shadcn/ui
# - Tailwind CSS
```

#### Vue Starter Kit

```bash
composer require laravel/breeze --dev
php artisan breeze:install vue

# Inclut :
# - Vue 3 avec Vite
# - Inertia 2
# - TypeScript
# - shadcn/ui
# - Tailwind CSS
```

#### Livewire + Flux UI Starter Kit

```bash
composer require laravel/breeze --dev
php artisan breeze:install livewire

# Inclut :
# - Livewire 3
# - Flux UI (composants Tailwind)
# - Alpine.js
# - Laravel Volt
```

### 6. WorkOS AuthKit

Nouvelle option d'authentification avec WorkOS :

```bash
composer require laravel/breeze --dev
php artisan breeze:install workos
```

Fonctionnalités incluses :
- Authentification sociale (Google, Microsoft, etc.)
- Authentification passwordless (magic links)
- SSO (Single Sign-On) pour entreprise
- Gestion des utilisateurs avec WorkOS

### 7. Améliorations du Query Builder

Nouvelles méthodes conditionnelles :

```php
// Exécuter une logique si la table a un index
User::whenTableHasIndex('email', function ($query) {
    $query->where('email', 'user@example.com');
});

// Exécuter une logique si la table n'a pas d'index
User::whenTableDoesntHaveIndex('email', function ($query) {
    $query->where('name', 'John Doe');
});
```

### 8. Améliorations des Types

```php
// Context::scope() avec types améliorés
use Illuminate\Support\Facades\Context;

Context::scope('tenant', $tenantId, function () {
    // Code exécuté dans le scope du tenant
});

// CarbonInterval avec float values
use Carbon\CarbonInterval;

$interval = CarbonInterval::seconds(90.5)->cascade();
echo $interval->forHumans(); // "1 minute 30 seconds"
```

### 9. PHPUnit 12.5 Support

Laravel 12 supporte PHPUnit 12.5 :

```json
// composer.json
{
    "require-dev": {
        "phpunit/phpunit": "^12.5"
    }
}
```

## Migration depuis Laravel 11 vers Laravel 12

### Étapes de mise à jour

```bash
# 1. Mettre à jour Laravel
composer update laravel/framework

# 2. Mettre à jour les dépendances
composer update

# 3. Publier la configuration
php artisan config:publish

# 4. Mettre à jour bootstrap/app.php
# Copier le nouveau format depuis l'installation fraîche

# 5. Supprimer les anciens fichiers
rm -f app/Http/Kernel.php
rm -rf app/Exceptions/

# 6. Clear cache
php artisan optimize:clear

# 7. Tester les tests
php artisan test
```

### Checklist de migration

- [ ] Mettre à jour `bootstrap/app.php` avec `withMiddleware()`
- [ ] Migrer la configuration middleware depuis `app/Http/Kernel.php`
- [ ] Migrer la gestion des exceptions depuis `app/Exceptions/Handler.php`
- [ ] Mettre à jour les imports de middleware si nécessaire
- [ ] Supprimer `app/Http/Kernel.php`
- [ ] Supprimer `app/Exceptions/Handler.php`
- [ ] Supprimer `app/Exceptions/` (sauf custom exceptions)
- [ ] Tester les routes avec middleware
- [ ] Tester les exceptions custom
- [ ] Vérifier les tests

## Custom Exceptions

Les custom exceptions existent toujours dans `app/Exceptions/` :

```php
// app/Exceptions/OrderException.php
namespace App\Exceptions;

use Exception;

class OrderException extends Exception
{
    public static function cannotBeCancelled(): self
    {
        return new self('This order cannot be cancelled.');
    }

    public static function itemsOutOfStock(array $items): self
    {
        return new self('Items out of stock: ' . implode(', ', $items));
    }
}

// Utilisation
throw OrderException::cannotBeCancelled();
```

## Patterns Recommandés pour Laravel 12

### 1. Centraliser la configuration

```php
// bootstrap/app.php
return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(...)
    ->withMiddleware(function (Middleware $middleware) {
        $middleware->group('web', [
            // Middleware web
        ]);

        $middleware->group('api', [
            // Middleware API
        ]);

        $middleware->redirectGuestsTo('/login');
        $middleware->redirectUsersTo('/dashboard');
    })
    ->withExceptions(function (Exceptions $exceptions) {
        $exceptions->report(function (Throwable $e) {
            // Reporting
        });

        $exceptions->render(function (Throwable $e, Request $request) {
            // Rendering
        });
    })
    ->create();
```

### 2. Custom Exceptions pour le domaine

```php
// app/Exceptions/
├── AuthException.php
├── OrderException.php
├── PaymentException.php
└── ValidationException.php
```

### 3. Middleware Classes pour la logique réutilisable

```php
// app/Http/Middleware/EnsureUserHasRole.php
namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserHasRole
{
    public function handle(Request $request, Closure $next, string $role): Response
    {
        if (!$request->user()?->hasRole($role)) {
            abort(403);
        }

        return $next($request);
    }
}

// Utilisation dans bootstrap/app.php
$middleware->alias([
    'role' => \App\Http\Middleware\EnsureUserHasRole::class,
]);

// Dans les routes
Route::get('/admin', [AdminDashboardController::class, 'index'])
    ->middleware('role:admin');
```

## Ressources

- [Documentation Laravel 12](https://laravel.com/docs/12.x)
- [Laravel 12 Release Notes](https://laravel.com/docs/12.x/releases)
- [Upgrade Guide Laravel 12](https://laravel.com/docs/12.x/upgrade)
- [Laravel Breeze](https://laravel.com/docs/12.x/starter-kits)

## Résumé des Changements Structurels

| Avant Laravel 12 | Laravel 12 |
|------------------|------------|
| `app/Http/Kernel.php` | `bootstrap/app.php` → `withMiddleware()` |
| `app/Exceptions/Handler.php` | `bootstrap/app.php` → `withExceptions()` |
| `app/Exceptions/` | Custom exceptions uniquement |
| Middleware via propriétés de classe | Middleware via fonctions fluides |
| Exceptions via méthodes de classe | Exceptions via closures |

**Note** : Laravel 12 est une release de maintenance. La plupart des applications Laravel 11 peuvent être mises à jour sans modifier le code de l'application.
