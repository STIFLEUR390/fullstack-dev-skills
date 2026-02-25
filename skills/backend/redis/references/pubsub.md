# Redis Pub/Sub

Messagerie temps réel avec Redis Pub/Sub.

## Concepts

Pub/Sub = Publish/Subscribe

- **Publisher** : Envoie des messages sur un canal
- **Subscriber** : Écoute un ou plusieurs canaux
- **Channel** : Canal de communication (chaîne)

**Caractéristiques**:
- Messages non persistants (perdus si aucun subscriber)
- Broadcasting (tous les subscribers reçoivent le message)
- Asynchrone
- Pattern matching avec wildcards

## Laravel Broadcasting

### Configuration

```php
// config/broadcasting.php
return [
    'default' => env('BROADCAST_CONNECTION', 'pusher'),

    'connections' => [
        'redis' => [
            'driver' => 'redis',
            'connection' => 'default',
        ],
    ],
];
```

### .env

```env
BROADCAST_CONNECTION=redis
```

### Broadcasting Routes

```php
// routes/channels.php
Broadcast::channel('user.{id}', function ($user, $id) {
    return (int) $user->id === (int) $id;
});

Broadcast::channel('orders', function ($user) {
    return $user->hasPermission('view-orders');
});
```

## Créer un Event Broadcast

### Event Class

```bash
php artisan make:event OrderCreated
```

```php
namespace App\Events;

use App\Models\Order;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithBroadcasting;
use Illuminate\Broadcasting\PresenceChannel;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;

class OrderCreated implements ShouldBroadcast
{
    use Dispatchable, InteractsWithBroadcasting;

    public function __construct(
        public Order $order
    ) {}

    /**
     * Canal sur lequel broadcaster
     */
    public function broadcastOn(): Channel
    {
        return new Channel('orders');
        // Ou canal privé
        // return new PrivateChannel('orders');
        // Ou canal de présence
        // return new PresenceChannel('orders');
    }

    /**
     * Données à broadcaster
     */
    public function broadcastWith(): array
    {
        return [
            'id' => $this->order->id,
            'user_id' => $this->order->user_id,
            'total' => $this->order->total,
            'created_at' => $this->order->created_at->toIso8601String(),
        ];
    }

    /**
     * Nom de l'évent côté client
     */
    public function broadcastAs(): string
    {
        return 'order.created';
    }

    /**
     * Ne broadcaster que si...
     */
    public function broadcastWhen(): bool
    {
        return $this->order->total > 0;
    }
}
```

### Dispatcher l'Event

```php
use App\Events\OrderCreated;

// Via event()
OrderCreated::dispatch($order);

// Via broadcast()
broadcast(new OrderCreated($order));

// Sans queue (synchrone)
broadcast(new OrderCreated($order))->toOthers();
```

## Frontend - Nuxt

### Installation

```bash
npm install socket.io-client
# ou
pnpm add socket.io-client
```

### Composable

```typescript
// composables/useEcho.ts
import io, { Socket } from 'socket.io-client'

let echo: Socket | null = null

export function useEcho() {
  if (!echo) {
    echo = io('http://localhost:6001', {
      transports: ['websocket'],
      auth: {
        token: useCookie('token').value
      }
    })

    echo.on('connect', () => {
      console.log('Connected to broadcasting server')
    })

    echo.on('disconnect', () => {
      console.log('Disconnected from broadcasting server')
    })
  }

  const listen = (channel: string, event: string, callback: (data: any) => void) => {
    echo?.on(`${channel}:${event}`, callback)
  }

  const leave = (channel: string) => {
    echo?.off(channel)
  }

  const private = (channel: string) => {
    return {
      listen: (event: string, callback: (data: any) => void) => {
        echo?.on(`private-${channel}:${event}`, callback)
      }
    }
  }

  const presence = (channel: string) => {
    return {
      listen: (event: string, callback: (data: any) => void) => {
        echo?.on(`presence-${channel}:${event}`, callback)
      },
      here: (callback: (users: any[]) => void) => {
        echo?.on(`presence-${channel}:here`, callback)
      },
      joining: (callback: (user: any) => void) => {
        echo?.on(`presence-${channel}:joining`, callback)
      },
      leaving: (callback: (user: any) => void) => {
        echo?.on(`presence-${channel}:leaving`, callback)
      }
    }
  }

  return { listen, private, presence }
}
```

### Utilisation

```vue
<script setup lang="ts">
import { useEcho } from '@/composables/useEcho'

const { listen, private, presence } = useEcho()

onMounted(() => {
  // Channel public
  listen('orders', 'order.created', (order) => {
    console.log('New order:', order)
  })

  // Channel privé
  private('user.1').listen('notification', (notification) => {
    console.log('Notification:', notification)
  })

  // Channel de présence
  presence('chat').here((users) => {
    console.log('Online users:', users)
  })
})

onUnmounted(() => {
  // Cleanup
  echo?.disconnect()
})
</script>
```

## Soketi (Auto-hosted Pusher alternative)

### Docker Compose

```yaml
services:
  soketi:
    image: quay.io/soketi/soketi:latest
    ports:
      - "6001:6001"
      - "9601:9601"
    environment:
      SOKETI_DEBUG: "1"
      SOKETI_METRICS_ENABLED: "1"
      SOKETI_DEFAULT_APP_ID: "laravel"
      SOKETI_DEFAULT_APP_KEY: "laravel-key"
      SOKETI_DEFAULT_APP_SECRET: "laravel-secret"
```

### Laravel Broadcasting Config

```php
// .env
BROADCAST_CONNECTION=soketi

VITE_SOKETI_APP_KEY=laravel-key
VITE_SOKETI_APP_HOST=localhost
VITE_SOKETI_APP_PORT=6001
```

## Direct Redis Pub/Sub

### Publisher

```php
use Illuminate\Support\Facades\Redis;

class NotificationService
{
    public function notifyUser(User $user, string $message): void
    {
        Redis::publish("user:{$user->id}", json_encode([
            'type' => 'notification',
            'message' => $message,
            'timestamp' => now()->toIso8601String(),
        ]));
    }

    public function broadcastEvent(string $event, array $data): void
    {
        Redis::publish('events', json_encode([
            'event' => $event,
            'data' => $data,
        ]));
    }
}
```

### Subscriber (Artisan Command)

```bash
php artisan make:command RedisSubscribeCommand
```

```php
class RedisSubscribeCommand extends Command
{
    protected $signature = 'redis:subscribe';

    public function handle()
    {
        Redis::subscribe(['user:*', 'events'], function ($message, $channel) {
            $data = json_decode($message, true);

            $this->info("Received on {$channel}: " . $message);

            switch ($data['type'] ?? null) {
                case 'notification':
                    $this->handleNotification($data);
                    break;
                default:
                    $this->handleEvent($channel, $data);
            }
        });
    }

    protected function handleNotification(array $data): void
    {
        // Gérer notification
    }

    protected function handleEvent(string $channel, array $data): void
    {
        // Gérer event
    }
}
```

```bash
php artisan redis:subscribe
```

### Pattern Subscribe

```php
// S'abonner à tous les canaux user:*
Redis::psubscribe(['user:*'], function ($message, $channel) {
    $this->info("Received on {$channel}: {$message}");
});
```

## Real-time Features

### Notifications

```php
// Event
class UserNotification implements ShouldBroadcast
{
    public function __construct(
        public User $user,
        public string $message
    ) {}

    public function broadcastOn(): PrivateChannel
    {
        return new PrivateChannel("user.{$this->user->id}");
    }

    public function broadcastWith(): array
    {
        return [
            'message' => $this->message,
            'type' => 'info',
        ];
    }
}

// Dispatch
UserNotification::dispatch($user, 'Your order has been shipped!');
```

### Chat (Presence Channel)

```php
// Event
class MessageSent implements ShouldBroadcast
{
    public function __construct(
        public Message $message
    ) {}

    public function broadcastOn(): PresenceChannel
    {
        return new PresenceChannel("chat.{$this->message->chat_id}");
    }

    public function broadcastWith(): array
    {
        return [
            'id' => $this->message->id,
            'user' => $this->message->user->only('id', 'name'),
            'content' => $this->message->content,
        ];
    }

    public function broadcastAs(): string
    {
        return 'message.sent';
    }
}
```

```typescript
// Frontend
const channel = presence(`chat.${chatId}`)

channel.here((users) => {
  onlineUsers.value = users
})

channel.joining((user) => {
  onlineUsers.value.push(user)
})

channel.leaving((user) => {
  onlineUsers.value = onlineUsers.value.filter(u => u.id !== user.id)
})

channel.listen('message.sent', (message) => {
  messages.value.push(message)
})
```

### Live Updates

```php
// Dashboard stats en temps réel
class StatsUpdated implements ShouldBroadcast
{
    public function __construct(
        public array $stats
    ) {}

    public function broadcastOn(): Channel
    {
        return new Channel('stats');
    }

    public function broadcastWith(): array
    {
        return $this->stats;
    }
}

// Backend: mettre à jour
StatsUpdated::dispatch([
    'users' => User::count(),
    'orders' => Order::where('status', 'pending')->count(),
    'revenue' => Order::sum('total'),
]);
```

## Patterns

### Fanout

Un message vers plusieurs subscribers.

```php
// Publisher
Redis::publish('notifications', json_encode([
    'type' => 'maintenance',
    'message' => 'System maintenance in 10 minutes',
]));

// Plusieurs subscribers écoutent 'notifications'
```

### Request-Response Pattern

```php
// Client
$correlationId = Str::uuid();
$responseKey = "response:{$correlationId}";

// Écouter la réponse
Redis::subscribe([$responseKey], function ($response) use ($responseKey) {
    echo "Response: $response\n";
    Redis::unsubscribe([$responseKey]);
});

// Envoyer la requête
Redis::publish('requests', json_encode([
    'correlation_id' => $correlationId,
    'action' => 'get_user',
    'user_id' => 1,
]));
```

### Dead Letter Queue

```php
// Messages qui échouent
Redis::rpush('dlq', json_encode([
    'error' => $exception->getMessage(),
    'payload' => $payload,
]));

// Worker pour traiter les DLQ
while ($message = Redis::lpop('dlq')) {
    // Retenter ou log
}
```

## Testing

```php
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Redis;

test('event is broadcasted', function () {
    Event::fake([OrderCreated::class]);

    $order = Order::factory()->create();

    OrderCreated::dispatch($order);

    Event::assertDispatched(OrderCreated::class);
});

test('redis pub/sub works', function () {
    $channel = 'test-channel';
    $message = json_encode(['test' => 'data']);

    // Subscribe
    Redis::subscribe([$channel], function ($msg) use ($channel) {
        expect($msg)->toBe('{"test":"data"}');
        Redis::unsubscribe([$channel]);
    });

    // Publish
    Redis::publish($channel, $message);
});
```

## Production Tips

1. **Utiliser Soketi** au lieu de Pusher (économies)
2. **Channels privés** pour les données sensibles
3. **Authentication** sur les channels privés
4. **Rate limiting** sur les connexions
5. **Monitoring** des connexions actives
6. **Reconnection** automatique côté client
7. **Queue** les broadcasts en production

## Références

| Concept | Référence |
|---------|-----------|
| Laravel Broadcasting | https://laravel.com/docs/broadcasting |
| Soketi | https://docs.soketi.app/ |
| Socket.IO | https://socket.io/docs/ |
| Laravel Echo | https://github.com/laravel/echo |
