# PHPDoc - Documentation PHP

Guide pour documenter le code PHP avec PHPDoc.

## Format de Base

### Structure

```php
/**
 * Brève description en une phrase.
 *
 * Description plus détaillée qui peut s'étendre sur
 * plusieurs lignes et donner plus de contexte.
 *
 * @param Type $paramName Description du paramètre
 * @return ReturnType Description de la valeur de retour
 * @throws ExceptionType Description des conditions d'exception
 *
 * @example
 * $result = myFunction($arg);
 */
```

## Documentation de Classe

```php
/**
 * Service de gestion des utilisateurs.
 *
 * Ce service gère les opérations CRUD sur les utilisateurs
 * ainsi que les fonctionnalités spéciales comme la réinitialisation
 * du mot de passe et la vérification de l'email.
 *
 * @package App\Services
 * @author John Doe <john@example.com>
 * @since 1.0.0
 */
class UserService
{
    // ...
}
```

## Documentation de Méthodes

### Méthode Simple

```php
/**
 * Crée un nouvel utilisateur.
 *
 * @param array<string, mixed> $data Données de l'utilisateur
 * @return User L'utilisateur créé
 */
public function create(array $data): User
{
    return User::create($data);
}
```

### Méthode Complète

```php
/**
 * Crée un nouvel utilisateur avec validation.
 *
 * Cette méthode valide les données d'entrée, crée l'utilisateur,
 * envoie un email de vérification et déclenche un événement.
 *
 * @param array<string, mixed> $data Données de l'utilisateur:
 *   - name: string (requis) Nom complet
 *   - email: string (requis, unique) Adresse email
 *   - password: string (requis, min 8 car) Mot de passe
 *
 * @return User L'utilisateur créé
 *
 * @throws ValidationException Si les données ne sont pas valides
 * @throws \RuntimeException Si l'email ne peut pas être envoyé
 *
 * @example
 * ```php
 * $userService = new UserService();
 * $user = $userService->create([
 *     'name' => 'John Doe',
 *     'email' => 'john@example.com',
 *     'password' => 'secret123',
 * ]);
 * ```
 */
public function create(array $data): User
{
    // Validation
    $validator = Validator::make($data, [
        'name' => ['required', 'string', 'max:255'],
        'email' => ['required', 'email', 'unique:users'],
        'password' => ['required', 'min:8'],
    ]);

    if ($validator->fails()) {
        throw new ValidationException($validator);
    }

    // Création
    $user = User::create([
        'name' => $data['name'],
        'email' => $data['email'],
        'password' => Hash::make($data['password']),
    ]);

    // Email de vérification
    try {
        $user->sendEmailVerificationNotification();
    } catch (\Exception $e) {
        throw new \RuntimeException('Failed to send verification email', 0, $e);
    }

    // Événement
    event(new UserCreated($user));

    return $user;
}
```

## Tags PHPDoc

### Tags Courants

| Tag | Usage | Exemple |
|-----|-------|---------|
| `@param` | Paramètre de fonction | `@param string $name Le nom` |
| `@return` | Valeur de retour | `@return User L'utilisateur` |
| `@throws` | Exception lancée | `@throws Exception Si erreur` |
| `@var` | Type de variable | `@var string $name` |
| `@property` | Propriété de classe | `@property-read string $name` |
| `@method` | Méthode magique | `@method static User find($id)` |
| `@deprecated` | Obsolète | `@deprecated Utiliser newMethod()` |
| `@example` | Exemple d'utilisation | `@example $obj->method()` |
| `@see` | Référence | `@see UserService::create()` |
| `@link` | Lien URL | `@link https://example.com` |
| `@author` | Auteur | `@author John Doe` |
| `@since` | Version | `@since 1.0.0` |
| `@version` | Version | `@version 1.0.0` |
| `@license` | Licence | `@license MIT` |
| `@package` | Namespace | `@package App\Services` |

### @param

```php
/**
 * @param string $name Le nom de l'utilisateur
 * @param string $email L'adresse email (unique)
 * @param int|null $age L'âge (optionnel)
 */
public function create(string $name, string $email, ?int $age = null): User
{
    // ...
}
```

### @return

```php
/**
 * @return User|null L'utilisateur ou null si non trouvé
 */
public function findById(int $id): ?User
{
    return User::find($id);
}

/**
 * @return array<int, User> Tableau d'utilisateurs indexé par ID
 */
public function getAll(): array
{
    return User::all()->keyBy('id')->toArray();
}

/**
 * @return array{users: User[], total: int} Structure avec utilisateurs et total
 */
public function getWithTotal(): array
{
    return [
        'users' => User::all(),
        'total' => User::count(),
    ];
}
```

### @throws

```php
/**
 * Supprime un utilisateur.
 *
 * @param int $id ID de l'utilisateur
 * @return bool True si supprimé
 * @throws ModelNotFoundException Si l'utilisateur n'existe pas
 * @throws \RuntimeException Si l'utilisateur est administrateur
 */
public function delete(int $id): bool
{
    $user = User::findOrFail($id);

    if ($user->isAdmin()) {
        throw new \RuntimeException('Cannot delete admin user');
    }

    return $user->delete();
}
```

### @var

```php
class UserRepository
{
    /**
     * @var array<string, mixed> Configuration du repository
     */
    private array $config;

    /**
     * @var User|null Le cache de l'utilisateur courant
     */
    private ?User $cachedUser = null;

    /**
     * @param array<string, mixed> $config
     */
    public function __construct(array $config)
    {
        $this->config = $config;
    }
}
```

### @property

```php
/**
 * Modèle User avec propriétés dynamiques.
 *
 * @property int $id ID de l'utilisateur
 * @property string $name Nom complet
 * @property string $email Adresse email
 * @property-read Carbon $created_at Date de création
 * @property-read Carbon $updated_at Date de mise à jour
 * @property-write string $password Mot de passe (hashé automatiquement)
 */
class User extends Model
{
    // ...
}
```

### @method

```php
/**
 * Scope de requête User.
 *
 * @method static Builder|User whereActive(mixed $value) Filtrer les utilisateurs actifs
 * @method static Builder|User whereVerified(mixed $value) Filtrer les utilisateurs vérifiés
 * @method static User|null find(mixed $id, array $columns = ['*']) Trouver par ID
 *
 * @mixin Builder
 */
class User extends Model
{
    // ...
}
```

## Documentation de Code Générique

### Interfaces

```php
/**
 * Interface pour les services de notification.
 *
 * @package App\Contracts
 */
interface NotificationServiceInterface
{
    /**
     * Envoie une notification.
     *
     * @param string $message Le message à envoyer
     * @param array<string, mixed> $options Options supplémentaires
     * @return bool True si envoyé avec succès
     */
    public function send(string $message, array $options = []): bool;
}
```

### Traits

```php
/**
 * Trait ajoutant des fonctionnalités de recherche.
 *
 * @package App\Traits
 * @mixin Model
 */
trait Searchable
{
    /**
     * Scope de recherche basique.
     *
     * @param Builder $query La requête
     * @param string $search Terme de recherche
     * @return Builder
     */
    public function scopeSearch(Builder $query, string $search): Builder
    {
        return $query->where('name', 'like', "%$search%");
    }
}
```

### Closures

```php
/**
 * Applique une transformation à chaque utilisateur.
 *
 * @param callable(User): void $callback Fonction de rappel
 * @return void
 */
public function applyToAll(callable $callback): void
{
    User::chunk(100, function ($users) use ($callback) {
        foreach ($users as $user) {
            $callback($user);
        }
    });
}
```

## Generics

```php
/**
 * Collection d'utilisateurs avec méthodes helper.
 *
 * @template T of User
 */
class UserCollection
{
    /**
     * @var array<int, T>
     */
    private array $users;

    /**
     * Ajoute un utilisateur à la collection.
     *
     * @param T $user L'utilisateur à ajouter
     * @return void
     */
    public function add(User $user): void
    {
        $this->users[] = $user;
    }

    /**
     * Retourne tous les utilisateurs.
     *
     * @return array<int, T>
     */
    public function all(): array
    {
        return $this->users;
    }
}
```

## Annotations

### Meta

```php
/**
 * Crée un utilisateur.
 *
 * @param array<string, mixed> $data Données utilisateur
 * @return User
 *
 * @deprecated Utiliser UserService::create() à la place
 * @see UserService::create()
 * @link https://laravel.com/docs/users Documentation complète
 * @author John Doe <john@example.com>
 * @since 1.0.0
 * @version 1.1.0 Ajout de la validation
 */
public function create(array $data): User
{
    // ...
}
```

### Utiliser dans les Tests

```php
/**
 * Teste la création d'utilisateur.
 *
 * @test
 * @group user
 * @group creation
 *
 * @return void
 * @throws Exception Si le test échoue
 */
public function test_user_can_be_created(): void
{
    // ...
}
```

## IDE Support

### PhpStorm

1. **Alt+Enter** sur un élément → Generate PHPDoc
2. **/** + Enter** pour générer automatiquement
3. **Configuration** → Settings → PHP → PHPDoc

### VS Code

Extension recommandée :
- **PHPDoc Blocks** - Génération de PHPDoc
- **PHP Intelephense** - Support avancé PHP

## Checklists

### Méthodes Publiques
- [ ] Description claire
- [ ] Tous les @param documentés
- [ ] @return documenté
- [ ] @throws pour les exceptions possibles
- [ ] @example si complexe

### Classes
- [ ] Description de la classe
- [ ] @package si nécessaire
- [ ] @author pour les bibliothèques
- [ ] @since si versionné

### Propriétés
- [ ] @var pour les propriétés typées
- [ ] @property-read pour les accesseurs
- [ ] @property-write pour les mutateurs
