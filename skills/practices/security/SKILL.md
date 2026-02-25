---
name: security
description: This skill should be used when the user asks to "implement authentication", "secure API", "OWASP", "input validation", "SQL injection prevention", "XSS prevention", "CSRF protection", "password hashing", "data encryption", or works on security features. Covers OWASP Top 10, Laravel auth/security, validation, and secure coding practices.
version: 1.0.0
user-invocable: true
category: practices
tags: [security, owasp, authentication, validation, encryption, laravel-security]
related-skills: laravel, php, api, mysql
references: references/overview.md, references/owasp.md, references/laravel-security.md
license: MIT
---

# Security Skill

Guidance for web application security, OWASP Top 10, and Laravel security best practices.

## Quick Start

```php
// Input validation with Form Requests
public function rules(): array
{
    return [
        'email' => ['required', 'email', 'max:255'],
        'password' => ['required', 'min:8', 'confirmed'],
    ];
}

// Mass assignment protection
protected $fillable = ['name', 'email']; // NOT: password, role_id

// Authentication middleware
Route::middleware(['auth'])->group(function () {
    Route::get('/profile', [ProfileController::class, 'show']);
});
```

## When to Use

Activate this skill when:
- Implementing authentication or authorization
- Validating user input
- Preventing common vulnerabilities (XSS, SQLi, CSRF)
- Hashing passwords or encrypting data
- User mentions "security", "auth", "OWASP", "vulnerability"

## Critical Rules

1. **Never trust user input** - Always validate and sanitize
2. **Use parameterized queries** - Never concatenate user input into SQL
3. **Hash passwords** - Never store plain text passwords (use bcrypt/argon2)
4. **HTTPS everywhere** - Always use HTTPS in production
5. **Principle of least privilege** - Users should have minimum required permissions

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Security fundamentals |
| **OWASP Top 10** | [owasp.md](references/owasp.md) | Common vulnerabilities |
| **Laravel Security** | [laravel-security.md](references/laravel-security.md) | Laravel-specific security |

## Quick Reference

### OWASP Top 10 (2021)

```php
// A01:2021 - Broken Access Control
// ✅ Proper authorization
public function update(Request $request, Post $post)
{
    $this->authorize('update', $post); // Policy check
    $post->update($request->validated());
}

// A02:2021 - Cryptographic Failures
// ✅ Hash passwords
Hash::make($password);
// ✅ Encrypt sensitive data
Crypt::encryptString($sensitiveData);

// A03:2021 - Injection
// ✅ Use Eloquent/Query Builder (parameterized)
User::where('email', $email)->first();
// ❌ Never raw queries with user input
DB::select("SELECT * FROM users WHERE email = '$email'");

// A04:2021 - Insecure Design
// ✅ Implement proper auth flows
Auth::routes(['verify' => true, 'reset' => true]);

// A05:2021 - Security Misconfiguration
// ✅ Disable debug in production
APP_DEBUG=false
// ✅ Set secure cookie flags
SESSION_SECURE_COOKIE=true

// A07:2021 - Identification and Authentication Failures
// ✅ Laravel authentication
use Illuminate\Support\Facades\Auth;
Auth::attempt(['email' => $email, 'password' => $password]);

// A08:2021 - Software and Data Integrity Failures
// ✅ Verify package integrity
composer require --no-interaction vendor/package
// ✅ Use signed URLs
URL::signedRoute('verify', ['id' => $userId]);

// A09:2021 - Security Logging and Monitoring Failures
// ✅ Log security events
Log::warning('Failed login attempt', ['email' => $email]);
```

### Laravel Authentication

```php
// Install Laravel Breeze (basic auth)
composer require laravel/breeze --dev
php artisan breeze:install blade

// Authentication
Auth::check();           // Is user logged in?
Auth::id();              // Get user ID
Auth::user();            // Get user instance
Auth::logout();          // Logout user

// Manual authentication
if (Auth::attempt(['email' => $email, 'password' => $password])) {
    $request->session()->regenerate();
    return redirect()->intended();
}

// Remember me
Auth::login($user, true); // true = remember

// Password hashing
$hashed = Hash::make($password);
Hash::check($password, $hashed); // Verify
Hash::needsRehash($hashed); // Check if needs rehash
```

### Authorization with Policies

```php
// Generate policy
php artisan make:policy PostPolicy --model=Post

// app/Policies/PostPolicy.php
public function view(User $user, Post $post): bool
{
    return $post->user_id === $user->id || $post->is_public;
}

public function update(User $user, Post $post): bool
{
    return $post->user_id === $user->id;
}

public function delete(User $user, Post $post): bool
{
    return $post->user_id === $user->id && $post->created_at->diffInHours() < 24;
}

// Register policy in AuthServiceProvider
protected $policies = [
    Post::class => PostPolicy::class,
];

// Use in controller
$this->authorize('update', $post);
// Or with user gate
Gate::authorize('update', $post);
```

### Input Validation

```php
// Form Request validation
public function rules(): array
{
    return [
        'email' => ['required', 'email', 'max:255', 'unique:users,email'],
        'password' => ['required', 'min:8', 'confirmed'],
        'age' => ['required', 'integer', 'min:18', 'max:120'],
        'url' => ['nullable', 'url'],
        'phone' => ['nullable', 'regex:/^[0-9]{10,15}$/'],
    ];
}

// Custom validation
public function withValidator($validator)
{
    $validator->after(function ($validator) {
        if ($this->get('password') === 'password123') {
            $validator->errors()->add('password', 'Too common password');
        }
    });
}

// Sanitize input
public function prepareForValidation()
{
    $this->merge([
        'email' => strtolower(trim($this->email)),
    ]);
}
```

### XSS Prevention

```php
// Blade auto-escapes output by default ✅
{{ $userInput }}   <!-- Escaped -->
{!! $userInput !!}  <!-- NOT escaped, be careful! -->

// Use e() helper to escape manually
e($userInput);

// Allow only safe HTML
{!! Purifier::clean($userInput) !!}
```

### CSRF Protection

```php
// Blade form includes CSRF token ✅
<form method="POST">
    @csrf
    <!-- form fields -->
</form>

// AJAX requests with CSRF
<meta name="csrf-token" content="{{ csrf_token() }}">
fetch('/url', {
    headers: {
        'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]').content
    }
});

// Exclude routes from CSRF
protected $except = [
    'webhook/*',
    'stripe/*',
];
```

### SQL Injection Prevention

```php
// ✅ Eloquent (parameterized)
User::where('email', $email)->first();

// ✅ Query Builder (parameterized)
DB::table('users')->where('email', $email)->first();

// ❌ NEVER concatenate
DB::select("SELECT * FROM users WHERE email = '$email'");

// ✅ Raw with bindings
DB::select('SELECT * FROM users WHERE email = :email', ['email' => $email]);
```

### API Security

```php
// API authentication with Sanctum
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens;
}

// Create token
$token = $user->createToken('app-name')->plainTextToken;

// Route protection
Route::middleware('auth:sanctum')->group(function () {
    Route::apiResource('posts', PostController::class);
});

// Token abilities
$token = $user->createToken('app-name', ['posts:create'])->plainTextToken;

// Rate limiting
Route::middleware('throttle:60,1')->group(function () {
    Route::post('/email', function () {});
});
```

### Environment Security

```bash
# .env.example (template)
APP_NAME=MyApp
APP_ENV=production
APP_DEBUG=false          # Always false in production
APP_KEY=                 # php artisan key:generate

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=laravel
DB_PASSWORD=

# NEVER commit .env with real values
# Add .env to .gitignore
```

## Related Skills

- **laravel**: Laravel framework
- **php**: PHP language features
- **api**: API design patterns
- **mysql**: Database security
