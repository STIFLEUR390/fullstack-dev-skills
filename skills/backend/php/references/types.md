# PHP 8.3+ Types

Guide complet du système de types PHP moderne.

## Strict Types

Toujours activer strict_types pour éviter les conversions implicites.

```php
<?php

declare(strict_types=1);

// Toutes les conversions implicites sont maintenant des erreurs
function add(int $a, int $b): int
{
    return $a + $b;
}

add(1, 2);      // ✅ OK
add(1.5, 2);    // ❌ TypeError
```

## Scalar Types

### int

```php
function count(): int
{
    return 42;
}

// Minimum/Maximum
echo PHP_INT_MIN;  // -9223372036854775808 sur 64-bit
echo PHP_INT_MAX;  // 9223372036854775807 sur 64-bit
echo PHP_INT_SIZE; // 8 (bytes)
```

### float

```php
function price(): float
{
    return 19.99;
}
```

### string

```php
function greet(string $name): string
{
    return "Hello, {$name}";
}

// Interpolation
$name = 'World';
echo "Hello, {$name}";      // Hello, World
echo "Hello, ${name}";      // Hello, World
echo 'Hello, ' . $name;     // Hello, World
```

### bool

```php
function isActive(): bool
{
    return true;
}
```

## Compound Types

### array

```php
function processItems(array $items): array
{
    return array_map(fn($item) => $item * 2, $items);
}
```

### callable

```php
function execute(callable $callback): void
{
    $callback();
}

// Utilisation
execute(fn() => echo 'Hello');
execute([new MyClass(), 'method']);
execute('function_name');
```

### object

```php
function process(object $obj): object
{
    return $obj;
}
```

### null

```php
function maybeReturn(): ?string
{
    return null; // ou une string
}
```

## PHP 8.0+ Features

### Union Types

```php
function process(int|float $number): int|float
{
    return $number * 2;
}

function handle(User|string $input): void
{
    // Soit un objet User, soit une string
}
```

### Mixed Type

```php
function process(mixed $value): mixed
{
    // N'importe quel type
    return $value;
}
```

### Never Return Type

```php
function redirect(string $url): never
{
    header('Location: ' . $url);
    exit;
}

function throwError(): never
{
    throw new RuntimeException('Error');
}
```

## PHP 8.1+ Features

### Readonly Properties

```php
final readonly class User
{
    public function __construct(
        public string $name,
        public string $email,
    ) {}

    // ❌ Erreur: les propriétés readonly ne peuvent pas être modifiées
    // $this->name = 'New Name';
}

// Readonly sur des propriétés individuelles
class User
{
    public function __construct(
        public readonly int $id,
        public string $name,
    ) {}
}
```

### Readonly Classes (PHP 8.2+)

```php
readonly class UserData
{
    public function __construct(
        public string $name,
        public string $email,
        public int $age,
    ) {}
}
```

### Disjunctive Normal Form Types

```php
function process((A&B)|C $type): void
{
    // Soit un objet qui implémente à la fois A et B, soit C
}
```

### Enums

```php
// Pure Enum
enum Status
{
    case PENDING;
    case PAID;
    case CANCELLED;
}

// Backed Enum (avec valeurs)
enum Status: string
{
    case PENDING = 'pending';
    case PAID = 'paid';
    case CANCELLED = 'cancelled';
}

enum Role: int
{
    case ADMIN = 1;
    case USER = 2;
    case GUEST = 3;
}

// Utilisation
$status = Status::PAID;
echo $status->value; // 'paid'

// Méthodes
enum Status: string
{
    case PENDING = 'pending';
    case PAID = 'paid';

    public function label(): string
    {
        return ucfirst($this->value);
    }

    public function canBeCancelled(): bool
    {
        return $this === self::PENDING;
    }
}
```

## PHP 8.2+ Features

### true Type

```php
function alwaysTrue(): true
{
    return true;
}

// Uniquement true est accepté, pas false ni 1 ni "1"
```

### false Type

```php
function alwaysFalse(): false
{
    return false;
}
```

### null Type

```php
function returnsNull(): null
{
    return null;
}
```

### Deprecated Dynamic Properties

```php
class User
{
    public string $name;
    // ⚠️ Avertissement si on définit une propriété dynamique
}

// $user = new User();
// $user->age = 30; // ⚠️ Deprecated: Creation of dynamic property
```

## PHP 8.3+ Features

### Typed Class Constants

```php
class User
{
    public const string ROLE_ADMIN = 'admin';
    public const string ROLE_USER = 'user';
    public const int MAX_LOGIN_ATTEMPTS = 3;
}
```

### readonly Properties on Clone

```php
readonly class Data
{
    public function __construct(
        public int $value,
    ) {}

    public function withValue(int $value): self
    {
        $cloned = clone $this;
        $cloned->value = $value; // ✅ Permis sur les cloned readonly
        return $cloned;
    }
}
```

## Type Casting

### Implicite (sans strict_types)

```php
// Sans declare(strict_types=1)
function add(int $a, int $b): int
{
    return $a + $b;
}

add(1.5, 2); // Convertit 1.5 en 1, pas d'erreur
```

### Explicite

```php
$value = (int) '123';      // 123
$value = (float) '123.45'; // 123.45
$value = (string) 123;     // '123'
$value = (bool) 1;        // true
$value = (array) 'abc';   // ['abc']
$value = (object) ['a' => 1]; // stdClass Object
```

## Type Juggling

### Comparaisons

```php
// == (loose) - conversion de type
1 == '1';      // true
1 == '1abc';   // true
0 == 'abc';    // true (convertit 'abc' en 0)

// === (strict) - pas de conversion
1 === '1';     // false
1 === 1;       // true
```

### Fonctions de Type

```php
// Vérification de type
is_int($value);       // true si int
is_float($value);     // true si float
is_string($value);    // true si string
is_bool($value);      // true si bool
is_array($value);     // true si array
is_object($value);    // true si object
is_null($value);      // true si null
is_callable($value);  // true si callable

// Type multiple
is_numeric($value);   // true si int ou float

// Type exact (sans juggling)
gettype($value); // 'integer', 'double', 'string', 'boolean', 'array', 'object', 'NULL'
```

## Type Coercion

### Arguments

```php
function process(int $number): void
{
    var_dump($number);
}

process('123'); // int(123) - convertit string en int
```

### Return Values

```php
function getValue(): int
{
    return '123'; // Convertit string en int
}
```

## Best Practices

1. **Toujours utiliser `declare(strict_types=1)`** - Évite les bugs de conversion
2. **Typer tout** - Propriétés, paramètres, return values
3. **Préférer `readonly`** pour les DTOs et objets immuables
4. **Utiliser les enums** pour les ensembles de valeurs fixes
5. **Éviter `mixed`** sauf si vraiment nécessaire
6. **Préférer `?type`** au lieu de `type|null` pour plus de clarté
7. **Utiliser `never`** pour les méthodes qui terminent l'exécution
8. **Utiliser `true`/`false`** quand le retour est booléen connu

## Anti-Patterns

```php
// ❌ Mauvais: pas de types
function process($a, $b)
{
    return $a + $b;
}

// ❌ Mauvais: types trop larges
function doSomething(mixed $data): mixed
{
    // ...
}

// ❌ Mauvais: pas de strict_types
function add(int $a, int $b): int
{
    return $a + $b;
}
add('1', '2'); // Fonctionne mais erreur de logique potentielle

// ✅ Bon
declare(strict_types=1);

function add(int $a, int $b): int
{
    return $a + $b;
}
```

## Type Validation

### Classes

```php
interface Repository
{
    public function find(int $id): ?Entity;
}

interface Entity
{
    public function getId(): int;
}

// Utilisation
function process(Repository $repository): void
{
    $entity = $repository->find(1);

    if ($entity === null) {
        return;
    }

    // $entity est maintenant non-null
    echo $entity->getId();
}
```

### Assertions

```php
assert($value instanceof MyClass);
// PhpStorm/Static analysis sait maintenant que $value est MyClass
```

## Type Aliases (PHPStan/Psalm)

```php
<?php

/** @typedef array{name:string, age:int} UserData */
class UserProcessor
{
    /**
     * @param UserData $data
     */
    public function process(array $data): void
    {
        echo $data['name'];
        echo $data['age'];
    }
}
```
