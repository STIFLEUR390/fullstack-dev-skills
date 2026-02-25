# OWASP Top 10 (2021)

Les 10 risques de sécurité les plus critiques pour les applications web.

## A01:2021 - Broken Access Control

**Accès non autorisé aux ressources ou fonctionnalités.**

### Exemples de Vulnérabilités

```php
// ❌ Vulnérable - Pas de vérification d'autorisation
public function update(Request $request, User $user)
{
    // N'importe qui peut modifier n'importe quel utilisateur
    $user->update($request->all());
    return $user;
}

// ✅ Sécurisé - Vérification avec Policy
public function update(Request $request, User $user)
{
    $this->authorize('update', $user);
    $user->update($request->validated());
    return new UserResource($user);
}
```

```typescript
// ❌ Vulnérable - ID manipulable
const user = await fetchUser(params.id)  // params.id peut être changé

// ✅ Sécurisé - Vérifier la propriété
const user = await fetchUser(params.id)
if (user.userId !== currentUser.id) {
  throw new Error('Unauthorized')
}
```

### Prévention

- **Vérifier l'autorisation** pour chaque action
- **Utiliser des IDs aléatoires** (UUID) au lieu d'entiers séquentiels
- **Pas de confiance dans les IDs** provenant du client
- **Logs des accès** pour audit

## A02:2021 - Cryptographic Failures

**Mauvaise gestion des données sensibles.**

### Exemples de Vulnérabilités

```php
// ❌ Vulnérable - Mot de passe en clair
DB::table('users')->insert([
    'email' => 'user@example.com',
    'password' => 'secret123',  // Stocké en clair!
]);

// ✅ Sécurisé - Hash avec bcrypt
DB::table('users')->insert([
    'email' => 'user@example.com',
    'password' => Hash::make('secret123'),  // Hashé
]);

// ✅ Sécurisé - Utiliser Eloquent qui hash automatiquement
$user = new User();
$user->password = 'secret123';  // Hashé par le mutator
$user->save();
```

### Prévention

- **Hasher les mots de passe** avec bcrypt/argon2
- **Ne jamais stocker** de données sensibles en clair
- **Chiffrer les données** sensibles au repos
- **HTTPS obligatoire** en production
- **Pas de logs** de données sensibles

## A03:2021 - Injection

**Données non fiables interprétées par le système.**

### SQL Injection

```php
// ❌ Vulnérable - Concaténation directe
$email = $_POST['email'];
$user = DB::select("SELECT * FROM users WHERE email = '$email'");
// ' OR '1'='1

// ✅ Sécurisé - Parameter binding (Eloquent)
$user = User::where('email', $email)->first();

// ✅ Sécurisé - Parameter binding (Query Builder)
$user = DB::table('users')->where('email', $email)->first();

// ✅ Sécurisé - Parameter binding (Raw)
$user = DB::select('SELECT * FROM users WHERE email = ?', [$email]);
```

### XSS (Cross-Site Scripting)

```vue
<!-- ❌ Vulnérable - v-html sans sanitization -->
<div v-html="userInput"></div>

<!-- ✅ Sécurisé - Interpolation automatiquement échappée -->
<div>{{ userInput }}</div>

<!-- ✅ Sécurisé - Sanitization si nécessaire -->
<div v-html="DOMPurify.sanitize(userInput)"></div>
```

### Prévention

- **Toujours utiliser** des requêtes paramétrées
- **Jamais concaténer** des données utilisateur dans du SQL
- **Échapper toujours** la sortie (Blade le fait par défaut)
- **Valider et sanitize** les entrées utilisateur

## A04:2021 - Insecure Design

**Défauts de conception dès le départ.**

### Exemples

```php
// ❌ Mauvaise conception - Reset password avec seulement l'email
public function resetPassword(Request $request)
{
    $user = User::where('email', $request->email)->first();
    $user->password = 'newPassword';  // Pas de vérification!
    $user->save();
}

// ✅ Bonne conception - Token de reset
public function resetPassword(Request $request)
{
    $token = $request->token;
    $reset = PasswordReset::where('token', $token)
        ->where('expires_at', '>', now())
        ->first();

    if (!$reset) {
        throw new InvalidTokenException();
    }

    $user = User::where('email', $reset->email)->first();
    $user->password = Hash::make($request->password);
    $user->save();
}
```

### Prévention

- **Menace modeling** avant de coder
- **Principe du moindre privilège**
- **Defense in depth** - Plusieurs couches de sécurité
- **Validation des entrées** et sanitisation des sorties

## A05:2021 - Security Misconfiguration

**Configuration par défaut ou mal configurée.**

### Exemples

```bash
# ❌ Vulnérable - Debug mode activé
APP_DEBUG=true

# ❌ Vulnérable - Clés par défaut
APP_KEY=base64:default_key_here

# ❌ Vulnérable - Permissions trop larges
chmod 777 storage

# ✅ Sécurisé
APP_DEBUG=false
APP_KEY=base64:generated_random_key
chmod -R 755 storage
```

### Prévention

- **Désactiver le debug** en production
- **Générer des clés** uniques pour chaque installation
- **Permissions minimales** sur les fichiers
- **Mettre à jour** régulièrement les dépendances
- **Supprimer** les endpoints de debug

## A07:2021 - Identification and Authentication Failures

**Problèmes d'authentification et de session.**

### Exemples

```php
// ❌ Vulnérable - Sessions prévisibles
$sessionId = time();  // Prévisible!

// ❌ Vulnérable - Mots de passe faibles
'password' => 'required|min:6'  // Trop faible!

// ❌ Vulnérable - Pas de rate limiting
// Attaque par force brute possible

// ✅ Sécurisé - Sessions Laravel (sécurisées par défaut)
session()->regenerate();  // Régénérer après login

// ✅ Sécurisé - Validation forte
'password' => 'required|min:8|confirmed|regex:/[A-Z]/|regex:/[0-9]/'

// ✅ Sécurisé - Rate limiting
Route::middleware('throttle:5,1')->group(function () {
    Route::post('/login', [LoginController::class, 'login']);
});
```

### Prévention

- **Exiger des mots de passe forts**
- **Mise à jour** régulière des sessions
- **Rate limiting** sur les endpoints sensibles
- **2FA** pour les comptes sensibles
- **Logs** des tentatives de connexion

## A08:2021 - Software and Data Integrity Failures

**Code ou données non vérifiés ou non signés.**

### Exemples

```bash
# ❌ Vulnérable - Installer des packages sans vérification
composer install --no-interaction

# ✅ Sécurisé - Vérifier les signatures
composer install --no-interaction --verify

# ❌ Vulnérable - Charger du code non signé
eval($_POST['code']);

# ✅ Sécurisé - Signed URLs
URL::signedRoute('verify', ['id' => $userId]);
```

### Prévention

- **Vérifier les signatures** des packages
- **Utiliser des URLs signées** pour les actions sensibles
- **HTTPS obligatoire** pour toutes les communications
- **Subresource Integrity (SRI)** pour les CDN

## Checklist OWASP

### Pour chaque nouvelle fonctionnalité :

- [ ] **Access Control** - Qui peut accéder à quoi ?
- [ ] **Cryptographie** - Les données sensibles sont-elles protégées ?
- [ ] **Injection** - Toutes les entrées sont-elles validées ?
- [ ] **Configuration** - La config est-elle sécurisée ?
- [ ] **Authentication** - L'auth est-elle robuste ?
- [ ] **Intégrité** - Les données sont-elles vérifiées ?
- [ ] **Logging** - Les événements sont-ils loggés ?

### Tests de Sécurité

```php
// Tests de sécurité
test('user cannot access other users resources', function () {
    $user1 = User::factory()->create();
    $user2 = User::factory()->create();

    $response = $this->actingAs($user1)
        ->getJson("/api/users/{$user2->id}");

    $response->assertForbidden();
});

test('sql injection is prevented', function () {
    $maliciousEmail = "' OR '1'='1";

    $this->postJson('/api/login', [
        'email' => $maliciousEmail,
        'password' => 'password',
    ])->assertUnprocessable();  // Validation échoue
});

test('xss is prevented', function () {
    $xss = '<script>alert("XSS")</script>';

    $response = $this->postJson('/api/comments', [
        'content' => $xss,
    ]);

    $response->assertJson([
        'content' => strip_tags($xss),  // Nettoyé
    ]);
});
```

## Ressources

- OWASP Top 10 : https://owasp.org/Top10/
- OWASP Cheat Sheets : https://cheatsheetseries.owasp.org/
- CWE Top 25 : https://cwe.mitre.org/top25/

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de base
- Voir [laravel-security.md](laravel-security.md) pour Laravel spécifique
