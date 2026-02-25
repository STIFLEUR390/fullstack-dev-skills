# PHP Design Patterns

Patterns de conception courants en PHP moderne.

## Design Principles

### SOLID

```php
// S - Single Responsibility
final readonly class UserRegistration
{
    public function __construct(
        private UserRepository $repository,
        private EmailValidator $emailValidator,
        private PasswordHasher $hasher,
    ) {}

    public function register(string $email, string $password): User
    {
        $this->emailValidator->validate($email);
        $hash = $this->hasher->hash($password);

        return $this->repository->create($email, $hash);
    }
}

// O - Open/Closed
interface PaymentProcessor
{
    public function process(float $amount): void;
}

final class StripeProcessor implements PaymentProcessor
{
    public function process(float $amount): void
    {
        // Stripe implementation
    }
}

// L - Liskov Substitution
interface Bird
{
    public function fly(): void;
}

final class Sparrow implements Bird
{
    public function fly(): void
    {
        // Vol normal
    }
}

// ❌ Mauvais: Penguin ne peut pas voler
// final class Penguin implements Bird
// {
//     public function fly(): void
//     {
//         throw new Exception('Cannot fly');
//     }
// }

// I - Interface Segregation
interface ReadableRepository
{
    public function find(int $id): ?Entity;
}

interface WritableRepository
{
    public function save(Entity $entity): void;
}

// D - Dependency Inversion
final class UserService
{
    public function __construct(
        private UserRepositoryInterface $repository, // Dépend de l'abstraction
    ) {}
}
```

## Creational Patterns

### Factory Method

```php
interface LoggerFactory
{
    public function createLogger(): Logger;
}

final class FileLoggerFactory implements LoggerFactory
{
    public function __construct(
        private readonly string $path,
    ) {}

    public function createLogger(): Logger
    {
        return new FileLogger($this->path);
    }
}

// Utilisation
$factory = new FileLoggerFactory('/var/log');
$logger = $factory->createLogger();
```

### Abstract Factory

```php
interface Button
{
    public function render(): string;
}

interface GUIFactory
{
    public function createButton(): Button;
}

final class WindowsButton implements Button
{
    public function render(): string
    {
        return '<button class="windows">Click</button>';
    }
}

final class WindowsFactory implements GUIFactory
{
    public function createButton(): Button
    {
        return new WindowsButton();
    }
}
```

### Singleton (Use with Caution)

```php
final class Database
{
    private static ?self $instance = null;

    private function __construct(
        private readonly string $dsn,
    ) {}

    public static function getInstance(string $dsn): self
    {
        if (self::$instance === null) {
            self::$instance = new self($dsn);
        }

        return self::$instance;
    }

    private function __clone() {}
    public function __wakeup(): void {
        throw new LogicException('Cannot unserialize singleton');
    }
}
```

### Builder

```php
final readonly class User
{
    public function __construct(
        public string $name,
        public string $email,
        public int $age,
        public ?string $phone = null,
    ) {}
}

final class UserBuilder
{
    private ?string $name = null;
    private ?string $email = null;
    private ?int $age = null;
    private ?string $phone = null;

    public function name(string $name): self
    {
        $this->name = $name;
        return $this;
    }

    public function email(string $email): self
    {
        $this->email = $email;
        return $this;
    }

    public function age(int $age): self
    {
        $this->age = $age;
        return $this;
    }

    public function phone(?string $phone): self
    {
        $this->phone = $phone;
        return $this;
    }

    public function build(): User
    {
        if ($this->name === null || $this->email === null || $this->age === null) {
            throw new LogicException('Missing required fields');
        }

        return new User(
            $this->name,
            $this->email,
            $this->age,
            $this->phone,
        );
    }
}

// Utilisation
$user = (new UserBuilder())
    ->name('John')
    ->email('john@example.com')
    ->age(30)
    ->phone('+1234567890')
    ->build();
```

## Structural Patterns

### Adapter

```php
interface PaymentGateway
{
    public function charge(float $amount): void;
}

// Legacy API avec une interface différente
final class StripeLegacyApi
{
    public function makePayment(int $cents, string $currency): void
    {
        // ...
    }
}

final class StripeAdapter implements PaymentGateway
{
    public function __construct(
        private readonly StripeLegacyApi $api,
    ) {}

    public function charge(float $amount): void
    {
        $this->api->makePayment(
            (int) ($amount * 100), // Convertit en cents
            'USD',
        );
    }
}
```

### Decorator

```php
interface TextFormatter
{
    public function format(string $text): string;
}

final class PlainTextFormatter implements TextFormatter
{
    public function format(string $text): string
    {
        return $text;
    }
}

final class BoldDecorator implements TextFormatter
{
    public function __construct(
        private readonly TextFormatter $formatter,
    ) {}

    public function format(string $text): string
    {
        return '<b>' . $this->formatter->format($text) . '</b>';
    }
}

final class ItalicDecorator implements TextFormatter
{
    public function __construct(
        private readonly TextFormatter $formatter,
    ) {}

    public function format(string $text): string
    {
        return '<i>' . $this->formatter->format($text) . '</i>';
    }
}

// Utilisation
$formatter = new ItalicDecorator(new BoldDecorator(new PlainTextFormatter()));
echo $formatter->format('Hello'); // <i><b>Hello</b></i>
```

### Facade

```php
final readonly class ApiClient
{
    public function __construct(
        private readonly HttpClient $http,
        private readonly Authenticator $auth,
        private readonly Cache $cache,
    ) {}

    public function getUser(int $id): ?array
    {
        $cacheKey = "user:{$id}";

        $cached = $this->cache->get($cacheKey);
        if ($cached !== null) {
            return $cached;
        }

        $this->auth->authenticate();

        $data = $this->http->get("/users/{$id}");

        $this->cache->set($cacheKey, $data, 3600);

        return $data;
    }
}
```

### Proxy

```php
interface Image
{
    public function display(): void;
}

final class RealImage implements Image
{
    public function __construct(
        private readonly string $filename,
    ) {
        $this->load();
    }

    private function load(): void
    {
        echo "Loading {$this->filename} from disk...\n";
    }

    public function display(): void
    {
        echo "Displaying {$this->filename}\n";
    }
}

final class ProxyImage implements Image
{
    private ?RealImage $image = null;

    public function __construct(
        private readonly string $filename,
    ) {}

    public function display(): void
    {
        if ($this->image === null) {
            $this->image = new RealImage($this->filename);
        }

        $this->image->display();
    }
}
```

## Behavioral Patterns

### Strategy

```php
interface PaymentStrategy
{
    public function pay(float $amount): void;
}

final class CreditCardPayment implements PaymentStrategy
{
    public function __construct(
        private readonly string $cardNumber,
    ) {}

    public function pay(float $amount): void
    {
        echo "Paid {$amount} with credit card {$this->cardNumber}\n";
    }
}

final class PayPalPayment implements PaymentStrategy
{
    public function __construct(
        private readonly string $email,
    ) {}

    public function pay(float $amount): void
    {
        echo "Paid {$amount} with PayPal {$this->email}\n";
    }
}

final readonly class ShoppingCart
{
    public function __construct(
        private PaymentStrategy $paymentStrategy,
    ) {}

    public function checkout(float $amount): void
    {
        $this->paymentStrategy->pay($amount);
    }
}

// Utilisation
$cart = new ShoppingCart(new CreditCardPayment('1234-5678-9012-3456'));
$cart->checkout(100.0);
```

### Observer

```php
interface Observer
{
    public function update(string $event, mixed $data): void;
}

interface Subject
{
    public function attach(Observer $observer): void;
    public function detach(Observer $observer): void;
    public function notify(string $event, mixed $data): void;
}

final class User implements Subject
{
    /** @var array<Observer> */
    private array $observers = [];

    public function attach(Observer $observer): void
    {
        $this->observers[] = $observer;
    }

    public function detach(Observer $observer): void
    {
        $this->observers = array_filter(
            $this->observers,
            fn($obs) => $obs !== $observer
        );
    }

    public function notify(string $event, mixed $data): void
    {
        foreach ($this->observers as $observer) {
            $observer->update($event, $data);
        }
    }

    public function updateName(string $name): void
    {
        $this->notify('name:updated', $name);
    }
}

final class AuditLogger implements Observer
{
    public function update(string $event, mixed $data): void
    {
        echo "Audit: {$event} - " . json_encode($data) . "\n";
    }
}

// Utilisation
$user = new User();
$user->attach(new AuditLogger());
$user->updateName('John');
```

### Chain of Responsibility

```php
interface Handler
{
    public function setNext(Handler $handler): Handler;
    public function handle(Request $request): ?string;
}

abstract class AbstractHandler implements Handler
{
    private ?Handler $next = null;

    public function setNext(Handler $handler): Handler
    {
        $this->next = $handler;
        return $handler;
    }

    public function handle(Request $request): ?string
    {
        if ($this->next !== null) {
            return $this->next->handle($request);
        }

        return null;
    }
}

final readonly class Request
{
    public function __construct(
        public string $type,
    ) {}
}

final class AuthHandler extends AbstractHandler
{
    public function handle(Request $request): ?string
    {
        if ($request->type === 'auth') {
            return 'Handling authentication';
        }

        return parent::handle($request);
    }
}

final class LoggingHandler extends AbstractHandler
{
    public function handle(Request $request): ?string
    {
        echo "Logging request: {$request->type}\n";

        return parent::handle($request);
    }
}
```

### Command

```php
interface Command
{
    public function execute(): void;
    public function undo(): void;
}

final readonly class Light
{
    public bool $isOn = false;
}

final class LightOnCommand implements Command
{
    public function __construct(
        private Light $light,
    ) {}

    public function execute(): void
    {
        $this->light->isOn = true;
    }

    public function undo(): void
    {
        $this->light->isOn = false;
    }
}

final class RemoteControl
{
    /** @var array<Command> */
    private array $history = [];

    public function executeCommand(Command $command): void
    {
        $command->execute();
        $this->history[] = $command;
    }

    public function undoLast(): void
    {
        $command = array_pop($this->history);
        if ($command !== null) {
            $command->undo();
        }
    }
}
```

### Template Method

```php
abstract class DataProcessor
{
    final public function process(string $data): string
    {
        $validated = $this->validate($data);
        $transformed = $this->transform($validated);
        return $this->format($transformed);
    }

    abstract protected function validate(string $data): string;
    abstract protected function transform(string $data): string;

    protected function format(string $data): string
    {
        return "Processed: {$data}";
    }
}

final class UserProcessor extends DataProcessor
{
    protected function validate(string $data): string
    {
        // Validation logique
        return trim($data);
    }

    protected function transform(string $data): string
    {
        return strtoupper($data);
    }
}
```

## Laravel-Specific Patterns

### Action Class

```php
<?php

declare(strict_types=1);

namespace App\Actions;

final readonly class CreateUser
{
    public function __construct(
        private UserRepository $users,
        private EventDispatcher $events,
    ) {}

    public function execute(CreateUserRequest $request): User
    {
        $user = $this->users->create([
            'name' => $request->name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
        ]);

        $this->events->dispatch(new UserCreated($user));

        return $user;
    }
}
```

### Form Request

```php
<?php

declare(strict_types=1);

namespace App\Http\Requests;

final readonly class StoreUserRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('create', User::class);
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email'],
            'password' => ['required', 'string', 'min:8'],
        ];
    }

    public function validated(): array
    {
        $data = parent::validated();

        $data['password'] = Hash::make($data['password']);

        return $data;
    }
}
```

### Repository Pattern

```php
<?php

declare(strict_types=1);

namespace App\Repositories;

interface UserRepositoryInterface
{
    public function find(int $id): ?User;
    public function findByEmail(string $email): ?User;
    public function save(User $user): void;
}

final readonly class EloquentUserRepository implements UserRepositoryInterface
{
    public function __construct(
        private User $model,
    ) {}

    public function find(int $id): ?User
    {
        return $this->model->find($id);
    }

    public function findByEmail(string $email): ?User
    {
        return $this->model->where('email', $email)->first();
    }

    public function save(User $user): void
    {
        $user->save();
    }
}

// Service Provider
public function register(): void
{
    $this->app->bind(UserRepositoryInterface::class, EloquentUserRepository::class);
}
```

## Best Practices

1. **Utiliser `final`** pour les classes qui ne doivent pas être héritées
2. **Utiliser `readonly`** pour les DTOs et objets de valeur
3. **Préférer la composition** à l'héritage
4. **Typer tout** avec les types PHP 8.3+
5. **Utiliser les interfaces** pour l'injection de dépendances
6. **Un fichier = une classe** (PSR-4)
7. **Namespace** organisé par domaine
