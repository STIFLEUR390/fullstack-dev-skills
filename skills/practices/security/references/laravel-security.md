# Laravel Security

Guide de sécurité spécifique pour Laravel.

## Configuration

### Environment

```bash
# .env - Toujours en production
APP_ENV=production
APP_DEBUG=false          # Jamais true en production!
APP_KEY=base64:...       # Générer avec php artisan key:generate

# Base de données
DB_PASSWORD=strong_password_here

# Session
SESSION_DRIVER=redis
SESSION_SECURE_COOKIE=true
SANCTUM_STATEFUL_DOMAINS=your-domain.com
```

### AppServiceProvider

```php
// app/Providers/AppServiceProvider.php
public function boot()
{
    // Forcer HTTPS en production
    if (app()->environment('production')) {
        URL::forceScheme('https');
    }

    // Masquer les erreurs en production
    if (!app()->environment('local', 'testing')) {
        $this->app['config']->set('app.debug', false);
    }
}
```

## Authentification

### Laravel Breeze

```bash
# Installer Breeze (auth de base)
composer require laravel/breeze --dev
php artisan breeze:install blade

# Avec 2FA
php artisan breeze:install dark --two-factor
```

### Guards et Providers

```php
// config/auth.php
'guards' => [
    'web' => [
        'driver' => 'session',
        'provider' => 'users',
    ],

    'api' => [
        'driver' => 'sanctum',
        'provider' => 'users',
        'hash' => false,
    ],
],

'providers' => [
    'users' => [
        'driver' => 'eloquent',
        'model' => App\Models\User::class,
    ],
],
```

### Password Hashing

```php
// User.php - Toujours hasher automatiquement
protected function setPasswordAttribute($value)
{
    $this->attributes['password'] = Hash::make($value);
}

// Vérification
if (Hash::check('plain-password', $hashedPassword)) {
    // Password correct
}

// Rehash si nécessaire
if (Hash::needsRehash($hashed)) {
    $newHash = Hash::make('plain-password');
}
```

## Authorization

### Policies

```bash
# Générer une policy
php artisan make:policy PostPolicy --model=Post
```

```php
// app/Policies/PostPolicy.php
class PostPolicy
{
    use HandlesAuthorization;

    public function view(User $user, Post $post)
    {
        // Tout le monde peut voir les posts publiques
        if ($post->is_public) {
            return true;
        }

        // Seul l'auteur peut voir les posts privés
        return $user->id === $post->user_id;
    }

    public function update(User $user, Post $post)
    {
        return $user->id === $post->user_id;
    }

    public function delete(User $user, Post $post)
    {
        return $user->id === $post->user_id
            && $post->created_at->diffInHours() < 24;
    }
}
```

### Utilisation dans les contrôleurs

```php
// Avec Policy
public function update(Request $request, Post $post)
{
    $this->authorize('update', $post);

    $post->update($request->validated());
    return new PostResource($post);
}

// Avec Gate
public function destroy(Post $post)
{
    Gate::authorize('delete', $post);

    $post->delete();
    return response()->noContent();
}
```

### Middleware Authorization

```php
// Dans les routes
Route::middleware(['auth'])->group(function () {
    Route::get('/profile', [ProfileController::class, 'show']);
});

// Avec vérification de rôle
Route::middleware(['auth', 'can:admin'])->group(function () {
    Route::get('/admin', [AdminController::class, 'index']);
});

// Middleware personnalisé
php artisan make:middleware IsAdmin
```

## Validation

### Form Requests

```bash
# Générer une Form Request
php artisan make:request StoreUserRequest
```

```php
// app/Http/Requests/StoreUserRequest.php
class StoreUserRequest extends FormRequest
{
    public function authorize()
    {
        // Vérifier les permissions ici
        return true;
    }

    public function rules()
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email'],
            'password' => ['required', 'min:8', 'confirmed'],
            'avatar' => ['nullable', 'image', 'max:2048'], // Max 2MB
        ];
    }

    public function messages()
    {
        return [
            'email.required' => 'L\'email est requis',
            'email.unique' => 'Cet email est déjà utilisé',
        ];
    }
}
```

### Validation dans le contrôleur

```php
// Via Form Request
public function store(StoreUserRequest $request, CreateUserAction $action)
{
    $user = $action->execute($request->validated());
    return new UserResource($user);
}

// Via Validator facade
public function store(Request $request)
{
    $validated = Validator::make($request->all(), [
        'email' => ['required', 'email'],
    ])->validate();

    // ...
}
```

### Sanitization

```php
// Dans Form Request
protected function prepareForValidation()
{
    $this->merge([
        'email' => strtolower(trim($this->email)),
        'slug' => Str::slug($this->title),
    ]);
}
```

## Mass Assignment

### Fillable

```php
// User.php
protected $fillable = [
    'name',
    'email',
    'password',
];

// OU guarded (tout sauf password)
protected $guarded = [
    'password',
    'is_admin',
];
```

### Pourcentage

Toujours utiliser les Form Requests ou le `only()` :

```php
// ❌ Dangereux - Mass assignment complet
$user->create($request->all());

// ✅ Sécurisé - Uniquement les champs validés
$user->create($request->validated());

// ✅ Sécurisé - Uniquement les champs nécessaires
$user->create($request->only(['name', 'email']));
```

## CSRF Protection

### Formulaires Blade

```blade
<!-- Toujours inclure @csrf -->
<form method="POST">
    @csrf
    <!-- ... -->
</form>
```

### AJAX

```javascript
// Headers CSRF
fetch('/api/users', {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]').content
    },
    body: JSON.stringify(data)
})
```

### Exclure des routes

```php
// app/Http/Middleware/VerifyCsrfToken.php
protected $except = [
    'webhook/*',
    'stripe/*',
];
```

## XSS Protection

### Blade (Auto-escaped)

```blade
{{ $userInput }}     <!-- Escapé automatiquement -->
{!! $userInput !!}    <!-- Non échapé - DANGER! -->

{{ $userInput ?? 'Default' }}  <!-- Avec null coalescing -->
```

### Purifier HTML

```php
use Illuminate\Support\Facades\Purifier;

// Pour user-generated HTML
$cleanHtml = Purifier::clean($userHtml);
```

## SQL Injection

### Eloquent (Sécurisé)

```php
// ✅ Sécurisé - Parameter binding
User::where('email', $email)->first();
User::where('status', $status)->get();

// ✅ Sécurisé - Avec relations
$user->posts()->where('published', true)->get();
```

### Query Builder (Sécurisé)

```php
// ✅ Sécurisé - Parameter binding
DB::table('users')->where('email', $email)->first();

// ❌ Dangereux - Concaténation directe
DB::select("SELECT * FROM users WHERE email = '$email'");
```

### Raw Queries

```php
// ✅ Sécurisé - Avec bindings
DB::select('SELECT * FROM users WHERE email = ?', [$email]);
DB::select('SELECT * FROM users WHERE email = :email', ['email' => $email]);
```

## File Uploads

### Validation

```php
// Form Request
public function rules()
{
    return [
        'avatar' => [
            'nullable',
            'image',
            'mimes:jpeg,png,jpg,gif',
            'max:2048', // 2KB en kilobytes
        ],
        'document' => [
            'nullable',
            'file',
            'mimes:pdf,doc,docx',
            'max:10240', // 10MB
        ],
    ];
}
```

### Stockage Sécurisé

```php
// Dans le contrôleur
if ($request->hasFile('avatar')) {
    // Valider que c'est une vraie image
    if ($request->file('avatar')->isValid()) {
        // Stocker avec nouveau nom (évite les conflits)
        $path = $request->file('avatar')
            ->storeAs(
                'avatars',
                Str::random(40) . '.' . $request->file('avatar')->extension(),
                'public'
            );

        $user->update(['avatar' => $path]);
    }
}
```

### Filesystem Configuration

```php
// config/filesystems.php
'disks' => [
    'public' => [
        'driver' => 'local',
        'root' => storage_path('app/public'),
        'url' => env('APP_URL').'/storage',
        'visibility' => 'public',
    ],

    'private' => [
        'driver' => 'local',
        'root' => storage_path('app/private'),
        'visibility' => 'private',
    ],
],
```

## API Security

### Laravel Sanctum

```bash
# Installer Sanctum
composer require laravel/sanctum
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
php artisan migrate
```

```php
// User.php
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens;
}
```

### Tokens

```php
// Créer un token
$token = $user->createToken('app-name')->plainTextToken;

// Token avec abilities
$token = $user->createToken('app-name', ['posts:create'])->plainTextToken;

// Vérifier abilities
if ($user->tokenCan('posts:create')) {
    // Peut créer des posts
}

// Révoquer un token
$user->tokens()->where('id', $tokenId)->delete();
```

### Authentication API

```php
// routes/api.php
Route::middleware('auth:sanctum')->group(function () {
    Route::apiResource('posts', PostController::class);
});
```

### Rate Limiting

```php
// routes/api.php
Route::middleware('throttle:60,1')->group(function () {
    Route::post('/email', function () {
        // Max 60 requêtes par minute
    });
});

// Rate limiting personnalisé
// app/Providers/RouteServiceProvider.php
RateLimiter::for('api', function (Request $request) {
    return Limit::perMinute(60)->by($request->user()?->id ?: $request->ip());
});
```

## Encryption

### Crypt Facade

```php
use Illuminate\Support\Facades\Crypt;

// Chiffrer
$encrypted = Crypt::encryptString('sensitive data');

// Déchiffrer
$decrypted = Crypt::decryptString($encrypted);

// Chiffrer des tableaux/objets
$encrypted = Crypt::encrypt(['key' => 'value']);
$decrypted = Crypt::decrypt($encrypted);
```

### Chiffrement de Base de Données

```php
// Dans le modèle
protected $casts = [
    'ssn' => 'encrypted:json',
    'secret_data' => 'encrypted',
];

// Utilisation
$user->ssn = ['number' => '123-45-6789'];
$user->save();
// Stocké chiffré en base
```

## Security Headers

### Middleware

```bash
php artisan make:middleware SecurityHeaders
```

```php
// app/Http/Middleware/SecurityHeaders.php
public function handle($request, Closure $next)
{
    $response = $next($request);

    // HTTPS
    $response->headers->set('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');

    // Prévenir le clickjacking
    $response->headers->set('X-Frame-Options', 'SAMEORIGIN');

    // Prévenir le MIME sniffing
    $response->headers->set('X-Content-Type-Options', 'nosniff');

    // XSS Protection
    $response->headers->set('X-XSS-Protection', '1; mode=block');

    // Content Security Policy
    $response->headers->set('Content-Security-Policy', "default-src 'self'");

    return $response;
}
```

### Appliquer le middleware

```php
// app/Http/Kernel.php
protected $middlewareGroups = [
    'web' => [
        // ...
        \App\Http\Middleware\SecurityHeaders::class,
    ],
];
```

## Logging de Sécurité

### Auth Logs

```php
// Dans le contrôleur de login
use Illuminate\Support\Facades\Log;

public function login(LoginRequest $request)
{
    // Tentative de login
    Log::info('Login attempt', [
        'email' => $request->email,
        'ip' => $request->ip(),
        'user_agent' => $request->userAgent(),
    ]);

    // Si échec
    Log::warning('Failed login attempt', [
        'email' => $request->email,
        'ip' => $request->ip(),
    ]);
}
```

### Activity Log

```php
// Pour les actions sensibles
Log::info('User role changed', [
    'user_id' => $user->id,
    'old_role' => $oldRole,
    'new_role' => $newRole,
    'changed_by' => auth()->id(),
]);
```

## Checklist de Sécurité Laravel

### Configuration
- [ ] APP_DEBUG=false en production
- [ ] APP_KEY unique et secrète
- [ ] HTTPS forcé
- [ ] Sessions sécurisées (SESSION_SECURE_COOKIE=true)

### Authentification
- [ ] Mots de passe hashés (bcrypt/argon2)
- [ ] Validation des entrées
- [ ] CSRF activé
- [ ] Rate limiting sur login

### Authorization
- [ ] Policies pour les actions
- [ ] Gates pour les permissions
- [ ] Vérification des rôles

### Données
- [ ] Validation des Form Requests
- [ ] Pas de mass assignment non contrôlé
- [ ] Données sensibles chiffrées
- [ ] File uploads validés

### API
- [ ] Auth: Sanctum avec tokens
- [ ] Rate limiting activé
- [ ] CORS configuré correctement

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de sécurité
- Voir [owasp.md](owasp.md) pour l'OWASP Top 10
