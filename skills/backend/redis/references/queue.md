# Redis Queues

Gestion des queues Laravel avec Redis.

## Configuration

### config/queue.php

```php
return [
    'default' => env('QUEUE_CONNECTION', 'redis'),

    'connections' => [
        'redis' => [
            'driver' => 'redis',
            'connection' => 'default',
            'queue' => env('REDIS_QUEUE', 'default'),
            'retry_after' => 90,
            'block_for' => null,
            'after_commit' => false,
        ],
    ],

    'failed' => [
        'driver' => env('QUEUE_FAILED_DRIVER', 'database-uuids'),
        'database' => env('DB_CONNECTION', 'mysql'),
        'table' => 'failed_jobs',
    ],
];
```

### .env

```env
QUEUE_CONNECTION=redis
REDIS_QUEUE=default
```

## Créer un Job

```bash
php artisan make:job SendEmailJob
```

### Job Class

```php
namespace App\Jobs;

use App\Models\User;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Mail;
use App\Mail\WelcomeEmail;
use Throwable;

class SendEmailJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    /**
     * Nombre de tentatives
     */
    public $tries = 3;

    /**
     * Timeout en secondes
     */
    public $timeout = 120;

    /**
     * Essayer à nouveau après X secondes
     */
    public $backoff = [10, 30, 60];  // exponentiel

    /**
     * Queue spécifique
     */
    public $queue = 'emails';

    /**
     * Supprimer après succès
     */
    public $deleteWhenMissingModels = true;

    public function __construct(
        public User $user
    ) {}

    public function handle(): void
    {
        Mail::to($this->user)->send(new WelcomeEmail($this->user));
    }

    public function failed(Throwable $exception): void
    {
        \Log::error('Failed to send email', [
            'user_id' => $this->user->id,
            'error' => $exception->getMessage(),
        ]);
    }
}
```

## Dispatcher un Job

```php
use App\Jobs\SendEmailJob;

// Simple
SendEmailJob::dispatch($user);

// Avec delay
SendEmailJob::dispatch($user)->delay(now()->addMinutes(5));

// Queue spécifique
SendEmailJob::dispatch($user)->onQueue('high-priority');

// Connection spécifique
SendEmailJob::dispatch($user)->onConnection('redis');

// Chain
SendEmailJob::dispatch($user)
    ->chain([
        new ProcessUserJob($user),
        new NotifyAdminJob($user),
    ]);

// Batch (Laravel 8+)
use Illuminate\Bus\Batch;
use Illuminate\Support\Facades\Bus;

Bus::batch([
    new ProcessImportJob($data1),
    new ProcessImportJob($data2),
    new ProcessImportJob($data3),
])->then(function (Batch $batch) {
    // Tous complétés
})->catch(function (Batch $batch, Throwable $e) {
    // Erreur
})->finally(function (Batch $batch) {
    // Toujours exécuté
})->dispatch();
```

## Queue Workers

### Commande de base

```bash
# Worker par défaut
php artisan queue:work

# Queue spécifique
php artisan queue:work --queue=emails

# Multi queues avec priorité
php artisan queue:work --queue=high,default,low

# Tentatives
php artisan queue:work --tries=3

# Délai entre tâches
php artisan queue:work --sleep=3

# Timeout
php artisan queue:work --timeout=90

# Mémoire max (restart si dépassé)
php artisan queue:work --memory=128

# Force daemon
php artisan queue:work --daemon
```

### Workers en production

```bash
# Avec supervisors
php artisan queue:work redis --queue=default --tries=3 --timeout=90 --sleep=3 --max-jobs=1000 --max-time=3600
```

## Supervisord

### Installation

```bash
sudo apt-get install supervisor
```

### Configuration

```ini
# /etc/supervisor/conf.d/laravel-worker.conf

[program:laravel-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /var/www/app/artisan queue:work redis --sleep=3 --tries=3 --max-time=3600
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=www-data
numprocs=4
redirect_stderr=true
stdout_logfile=/var/www/app/storage/logs/worker.log
stopwaitsecs=3600
```

### Commandes

```bash
# Lire la config
sudo supervisorctl reread

# Mettre à jour
sudo supervisorctl update

# Démarrer
sudo supervisorctl start laravel-worker:*

# Arrêter
sudo supervisorctl stop laravel-worker:*

# Redémarrer
sudo supervisorctl restart laravel-worker:*

# Status
sudo supervisorctl status
```

## Priorités

### Définir des queues

```php
// High priority
ImportUsersJob::dispatch($data)->onQueue('high');

// Normal
ProcessOrderJob::dispatch($order)->onQueue('default');

// Low priority
SendNewsletterJob::dispatch()->onQueue('low');
```

### Worker avec priorité

```bash
php artisan queue:work --queue=high,default,low
```

## Delayed Jobs

```bash
# Dans 5 minutes
SendEmailJob::dispatch($user)->delay(now()->addMinutes(5));

# À une date précise
SendReminderJob::dispatch($user)->delay(now()->addDay());

# Expression cron
ScheduleJob::dispatch()->delay(Carbon::parse('next monday 9am'));
```

## Recurring Jobs

### Scheduled Tasks

```php
// app/Console/Kernel.php
protected function schedule(Schedule $schedule)
{
    $schedule->job(new CleanupJob())->daily();
    $schedule->job(new SyncJob())->hourly();
    $schedule->job(new ReportJob())->mondays()->at('9am');
}
```

## Jobs en chaîne

```php
use Illuminate\Bus\PendingChain;

Job1::withChain([
    new Job2(),
    new Job3(),
])->dispatch();

// Ou avec dispatch()
Job1::dispatch()
    ->chain([
        new Job2(),
        new Job3(),
    ]);

// Catch failures
Job1::dispatch()
    ->chain([
        new Job2(),
        new Job3(),
    ])
    ->catch(function (Throwable $e) {
        // Handle failure
    });
```

## Batches (Laravel 8+)

```php
use Illuminate\Bus\Batch;
use Illuminate\Support\Facades\Bus;

$batch = Bus::batch([
    new ProcessUserJob($user1),
    new ProcessUserJob($user2),
    new ProcessUserJob($user3),
])->then(function (Batch $batch) {
    // Tous les jobs réussis
    Log::info('Batch completed: ' . $batch->id);
})->catch(function (Batch $batch, Throwable $e) {
    // Erreur dans un job
    Log::error('Batch failed: ' . $e->getMessage());
})->finally(function (Batch $batch) {
    // Toujours exécuté
})->onQueue('imports')->dispatch();

// Ajouter des jobs
$batch->add([
    new ProcessUserJob($user4),
    new ProcessUserJob($user5),
]);

// Check depuis un job
class ProcessUserJob implements ShouldQueue
{
    public function handle()
    {
        if ($this->batch()->cancelled()) {
            return;
        }

        // Process...
    }
}
```

## Failed Jobs

### Configurer la table

```bash
php artisan queue:failed-table
php artisan migrate
```

### Lister les failed jobs

```bash
php artisan queue:failed
```

### Réessayer un failed job

```bash
# Tous
php artisan queue:retry all

# Par ID
php artisan queue:retry 9b84c0d7-xxxx-xxxx-xxxx-xxxxxxxxxxxx

# Dernier
php artisan queue:retry --queue=emails
```

### Supprimer les failed jobs

```bash
# Tous
php artisan queue:flush

# Par ID
php artisan queue:forget 9b84c0d7-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

## Monitoring

### Artisan

```bash
# Liste des jobs en cours
redis-cli
> Lrange queues:default:reserved 0 -1

# Jobs en attente
redis-cli
> Lrange queues:default:delayed 0 -1

# Jobs failed
redis-cli
> Zrange queues:default:failed 0 -1 WITHSCORES
```

### Horizon (Laravel)

```bash
composer require laravel/horizon

php artisan horizon:install
php artisan migrate
```

```php
// config/horizon.php
'environments' => [
    'production' => [
        'supervisor-1' => [
            'connection' => 'redis',
            'queue' => ['default'],
            'balance' => 'simple',
            'processes' => 3,
            'tries' => 3,
        ],
    ],
],
```

### Redis Insight

GUI pour visualiser les queues : http://localhost:8001

## Patterns

### Rate Limited Jobs

```php
use Illuminate\Bus\Batch;
use Illuminate\Support\Facades\RateLimiter;

class ApiCallJob implements ShouldQueue
{
    public $tries = 3;
    public $backoff = [5, 10, 30];

    public function handle()
    {
        // Attendre si rate limit
        RateLimiter::attempt('api-calls', 10, function () {
            // API call...
        }, 60);
    }
}
```

### Unique Jobs

```php
use Illuminate\Contracts\Queue\ShouldBeUnique;

class ProcessUserJob implements ShouldQueue, ShouldBeUnique
{
    public $uniqueId = 'user-123';

    public function handle()
    {
        // Ne s'exécutera pas si déjà en queue pour user-123
    }
}
```

### Middleware

```php
// App\Jobs\Middleware\RateLimited
class RateLimited
{
    public function handle($job, callable $next)
    {
        RateLimiter::attempt('api-calls', 10, function () use ($job, $next) {
            $next($job);
        }, 60);
    }
}

// Dans le job
public function middleware(): array
{
    return [new RateLimited];
}
```

## Testing

```php
use Illuminate\Support\Facades\Queue;
use App\Jobs\SendEmailJob;

test('job is dispatched', function () {
    Queue::fake();

    SendEmailJob::dispatch($user);

    Queue::assertPushed(SendEmailJob::class);
});

test('job processes correctly', function () {
    Queue::fake();

    SendEmailJob::dispatch($user);

    Queue::assertPushed(SendEmailJob::class, function ($job) use ($user) {
        return $job->user->id === $user->id;
    });
});
```
