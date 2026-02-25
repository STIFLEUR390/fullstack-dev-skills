# Action Class Template

Action class Laravel pour encapsuler la logique métier.

```php
<?php

namespace App\Actions;

use App\Models\User;
use App\Events\UserCreated;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;

final class CreateUserAction
{
    /**
     * Crée un nouvel utilisateur.
     *
     * @param array<string, mixed> $data
     * @return User
     */
    public function execute(array $data): User
    {
        return DB::transaction(function () use ($data) {
            // Hash le mot de passe
            $data['password'] = Hash::make($data['password']);

            // Crée l'utilisateur
            $user = User::query()->create($data);

            // Crée le profil par défaut
            $user->profile()->create([
                'bio' => $data['bio'] ?? null,
                'avatar' => $data['avatar'] ?? null,
            ]);

            // Dispatch l'événement
            event(new UserCreated($user));

            return $user;
        });
    }
}
```

## Action with Return Value

```php
<?php

namespace App\Actions;

use App\Models\Order;
use App\ValueObjects\Money;
use App\Enums\OrderStatus;

final class CalculateOrderTotalAction
{
    public function execute(Order $order): Money
    {
        $total = $order->items->sum(function ($item) {
            return $item->price * $item->quantity;
        });

        return new Money($total, 'EUR');
    }
}
```

## Action with Validation

```php
<?php

namespace App\Actions;

use App\Exceptions\InvalidPaymentException;
use App\Models\Order;
use App\Services\PaymentGateway;

final class ProcessPaymentAction
{
    public function __construct(
        private readonly PaymentGateway $payment
    ) {}

    public function execute(Order $order, array $paymentDetails): array
    {
        // Validation
        if (!$order->canBePaid()) {
            throw new InvalidPaymentException('Order cannot be paid');
        }

        if ($order->total !== $paymentDetails['amount']) {
            throw new InvalidPaymentException('Amount mismatch');
        }

        // Traitement du paiement
        $result = $this->payment->charge($order, $paymentDetails);

        // Mise à jour du statut
        $order->update(['status' => OrderStatus::PAID]);

        return $result;
    }
}
```

## Points Clés

1. **`final` class** : Les Actions ne sont pas faites pour être héritées
2. **Type hints** : Retour et paramètres typés
3. **DB::transaction** : Pour les opérations multi-tables
4. **Single purpose** : Une action = une responsabilité
5. **Testable** : Facile à tester unitairement
