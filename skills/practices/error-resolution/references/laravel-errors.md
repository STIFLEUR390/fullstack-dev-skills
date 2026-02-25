# Laravel Errors

Erreurs Laravel courantes et solutions.

## Erreurs les Plus Fréquentes

### 1. MassAssignmentException

```
Illuminate\Database\Eloquent\MassAssignmentException
```

**Cause**: `$fillable` ou `$guarded` non défini

```php
// ✅ Solution
class User extends Model {
    protected $fillable = ['name', 'email', 'password'];
}
```

### 2. QueryException - SQL Error

```
SQLSTATE[HY000]: General error
```

**Causes**: Table n'existe pas, colonne manquante, mauvaise syntaxe SQL

```bash
# ✅ Solution
php artisan migrate
php artisan migrate:refresh
```

### 3. NotFoundHttpException (404)

```
Symfony\Component\HttpKernel\Exception\NotFoundHttpException
```

**Cause**: Route non définie ou mauvaise URL

```bash
# ✅ Solution
php artisan route:list | grep users
# Vérifier la méthode (GET/POST/etc)
```

### 4. MethodNotAllowedHttpException (405)

```
Symfony\Component\HttpKernel\Exception\MethodNotAllowedHttpException
```

**Cause**: Mauvaise méthode HTTP (GET au lieu de POST, etc)

```php
// ✅ Vérifier la route
Route::post('/users', [UserController::class, 'store']);
//     ^^^^ ← Doit matcher la requête

// Dans le form HTML
<form method="POST">  <!-- Pas method="GET" -->
```

### 5. AuthenticationException

```
Illuminate\Auth\AuthenticationException
```

**Cause**: Utilisateur non authentifié pour une route protégée

```php
// ✅ Solution: retirer le middleware OU s'authentifier
Route::get('/profile', [ProfileController::class, 'show'])
    ->withoutMiddleware([\App\Http\Middleware\Authenticate::class]);
```

### 6. TokenMismatchException

```
Illuminate\Session\TokenMismatchException
```

**Cause**: Token CSRF expiré ou manquant

```bash
# ✅ Solution
php artisan config:clear
php artisan cache:clear

# Dans le form: ajouter @csrf
<form method="POST">
    @csrf
    <!-- autres champs -->
</form>
```

### 7. Connection Refused

```
SQLSTATE[HY000] [2002] Connection refused
```

**Cause**: Base de données non démarrée ou mauvais host

```bash
# ✅ Vérifier .env
DB_HOST=127.0.0.1  # ou 'db' dans Docker

# Démarrer PostgreSQL/MySQL
brew services start postgresql
# OU
docker-compose up -d db
```

### 8. Class Not Found

```
Error: Class 'App\Models\User' not found
```

**Cause**: Autoloader pas à jour

```bash
# ✅ Solution
composer dump-autoload
php artisan optimize:clear
```

### 9. 419 Page Expired

```
Symfony\Component\HttpKernel\Exception\HttpException
```

**Cause**: Session expirée

```bash
# ✅ Solution
php artisan cache:clear
php artisan config:clear
# Rafraîchir la page
```

### 10. Environnement Variables

```
Error: Undefined environment variable
```

**Cause**: Variable manquante dans `.env`

```bash
# ✅ Solution
# Vérifier .env
cat .env

# Ou set une valeur par défaut
$var = env('KEY', 'default_value');
```

## Debug d'Exceptions

### Voir l'exception complète

```php
// Dans app/Exceptions/Handler.php
public function render($request, Throwable $e)
{
    // En dev, voir toute l'exception
    if (app()->debug()) {
        return response()->json([
            'error' => get_class($e),
            'message' => $e->getMessage(),
            'file' => $e->getFile(),
            'line' => $e->getLine(),
            'trace' => collect($e->getTrace())->map(fn ($trace) => [
                'file' => $trace['file'],
                'line' => $trace['line'],
                'function' => $trace['function'],
            ]),
        ], 500);
    }

    return parent::render($request, $e);
}
```

## Erreurs d'Auth

### Sanctum - Not Authenticated

```
401 Unauthorized
```

**Cause**: Token manquant ou invalide

```bash
# ✅ Solution: vérifier le token
const response = await $fetch('/api/user', {
  headers: {
    'Authorization': 'Bearer ' + token,
    'Accept': 'application/json'
  }
})
```

### Fortify - Invalid Credentials

```
422 Unprocessable Entity
```

**Cause**: Email/password incorrects

```php
// ✅ Debug
use Illuminate\Support\Facades\Log;

public function login(Request $request)
{
    Log::info('Login attempt', [
        'email' => $request->email,
        'ip' => $request->ip(),
    ]);

    // ...
}
```

## Erreurs de File Upload

### No File Uploaded

```
Symfony\Component\HttpFoundation\File\Exception\FileNotFoundException
```

**Cause**: Formulaire sans `enctype="multipart/form-data"`

```html
<!-- ✅ Solution -->
<form method="POST" enctype="multipart/form-data">
    <input type="file" name="file">
</form>
```

## Quick Fixes

```bash
# Pour la plupart des problèmes
php artisan optimize:clear

# Pour les problèmes de routes
php artisan route:clear

# Pour les problèmes de cache
php artisan cache:clear

# Pour les problèmes de configuration
php artisan config:clear

# Pour les problèmes de vue
php artisan view:clear

# Redémarrer le serveur
php artisan serve
```
