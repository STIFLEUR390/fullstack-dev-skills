# Sécurité - Vue d'Ensemble

Principes fondamentaux de sécurité pour les applications web modernes.

## OWASP Top 10 (2021)

### 1. Broken Access Control

```php
// ❌ Mauvais : Pas de vérification d'autorisation
public function delete($id)
{
    return User::destroy($id);
}

// ✅ Bon : Vérification avec Policy
public function delete(User $user)
{
    $this->authorize('delete', $user);

    return User::destroy($user->id);
}

// Dans la Policy
public function delete(User $user)
{
    return $user->id === auth()->id();
}
```

### 2. Cryptographic Failures

```php
// ❌ Mauvais : MD5 pour les mots de passe
$hash = md5($password);

// ✅ Bon : Bcrypt/Argon2
$hash = Hash::make($password);
$hash = Hash::make($password, ['rounds' => 12]);

// Vérification
if (Hash::check($password, $hash)) {
    // Mot de passe correct
}

// Laravel 8+ utilise Argon2 par défaut
```

### 3. Injection

```php
// ❌ Mauvais : Injection SQL possible
$user = DB::select("SELECT * FROM users WHERE id = $id");

// ✅ Bon : Parameter binding
$user = DB::select("SELECT * FROM users WHERE id = ?", [$id]);
// Ou avec Eloquent
$user = User::find($id);

// Input validation
$id = $request->validate(['id' => 'required|integer']);
```

### 4. Insecure Design

```php
// ❌ Mauvais : Logique d'authentification faible
if ($input['password'] === $user->password) {
    // Login
}

// ✅ Bon : Hash + rate limiting
if (Hash::check($input['password'], $user->password) && !$this->hasTooManyLoginAttempts($request)) {
    // Login
}

// Rate limiting
RateLimiter::hit('login:'.$request->ip(), 5, 1);
```

### 5. Security Misconfiguration

```php
// .env NE JAMAIS commité
.env
.env.local
.env.production

// Dans .gitignore
/.env
/.env.*
!.env.example

// Configuration sécurisée
APP_DEBUG=false en production
APP_KEY=changeme
```

### 6. XSS (Cross-Site Scripting)

```php
// ❌ Mauvais : Non échappé
{{ $userInput }}

// ✅ Bon : Échappement automatique dans Blade
{{ $userInput }}  // Blade échappe par défaut

// Pour JavaScript (non échappé)
<script>
    const data = {{ js($userInput) }};
</script>

// Purification si nécessaire
$clean = Purifier::clean($dirty);
```

### 7. SSRF (Cross-Site Request Forgery)

```php
// Formulaire avec @csrf
<form method="POST">
    @csrf
    <!-- champs -->
</form>

// Vérification automatique avec Laravel
// Dans les routes
Route::post('/form', function (Request $request) {
    // @csrf validé automatiquement
});

// Pour les API : tokens
```

### 8. Insecure Deserialization

```php
// ❌ Mauvais : unserialize() non contrôlé
$data = unserialize($serializedData);

// ✅ Bon : Éviter unserialize ou valider
// Utiliser JSON à la place
$data = json_decode($jsonData, true);

// Si vraiment nécessaire :
$data = unserialize($serializedData, ['allowed_classes' => false]);
```

### 9. Security Logging & Monitoring

```php
// Logging des événements de sécurité
Log::info('User login', ['user_id' => $user->id, 'ip' => $request->ip()]);

// Monitoring
use Illuminate\Support\Facades\Log;

try {
    // Opération sensible
} catch (Exception $e) {
    Log::error('Security incident', [
        'error' => $e->getMessage(),
        'user' => auth()->id(),
        'ip' => $request->ip(),
    ]);
}
```

### 10. Server-Side Request Forgery (SSRF)

```php
// ❌ Mauvais : URL utilisateur non validée
$response = file_get_contents($userUrl);

// ✅ Bon : Valider l'URL et utiliser un client HTTP configuré
use Illuminate\Support\Facades\Http;

// Valider que l'URL autorisée
if (!$this->isUrlAllowed($userUrl)) {
    abort(403, 'URL non autorisée');
}

// Utiliser le client HTTP Laravel
$response = Http::get($userUrl);
```

## Laravel Security

### Authentication

```php
// Controllers
use Illuminate\Support\Facades\Auth;

public function login(Request $request)
{
    $credentials = $request->validate([
        'email' => ['required', 'email'],
        'password' => ['required', 'string'],
    ]);

    if (Auth::attempt($credentials, $request->filled('remember'))) {
        $request->session()->regenerate();
        return redirect()->intended();
    }

    return back()->withErrors([
        'email' => 'The provided credentials are incorrect.',
    ]);
}
```

### Authorization

```php
// Gates
Gate::define('update-post', function (User $user, Post $post) {
    return $user->id === $post->user_id;
});

// Utilisation
if (Gate::allows('update-post', $post)) {
    // ...
}

// Policies
class PostPolicy
{
    public function update(User $user, Post $post)
    {
        return $user->id === $post->user_id;
    }
}

// Dans le contrôleur
$this->authorize('update', $post);
```

### Validation

```php
// Form Request
class StoreUserRequest extends FormRequest
{
    public function authorize()
    {
        return true; // ou logique d'autorisation
    }

    public function rules()
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ];
    }
}
```

### Mass Assignment

```php
// ✅ Bon : $fillable dans le Model
class User extends Model
{
    protected $fillable = ['name', 'email', 'password'];

    // Ou $guarded
    protected $guarded = ['id', 'is_admin'];
}
```

### Password Hashing

```php
// Hash par défaut (Argon2)
$hashed = Hash::make('password');

// Vérification
if (Hash::check('plain', 'hashed)) {
    // OK
}

// Bcrypt avec options
$hashed = Hash::make('password', [
    'rounds' => 12,
    'memory' => 256, // Argon2
]);
```

## Encryption

```php
// Cryptage
use Illuminate\Support\Facades\Crypt;

$encrypted = Crypt::encryptString('sensitive data');

// Décryptage
$decrypted = Crypt::decryptString($encrypted);

// Pour les bases de données
use Illuminate\Support\Facades\Crypt;

// Cryptage en base64 pour stockage DB
$encrypted = Crypt::encrypt($data);
```

## Best Practices

1. **Toujours valider** les entrées utilisateur
2. **Préférer les Policy** aux Gates pour la logique complexe
3. **Hasher les mots de passe** avec Argon2/Bcrypt
4. **Utiliser HTTPS** en production
5. **Jamais exposer** de données sensibles dans les logs
6. **Limiter les tentatives** de login
7. **Échapper** les sorties utilisateur
8. **Valider** les URLs externes
9. **Générer des clés API** sécurisées
10. **Surveiller** les activités suspectes
