# Queue Job Template

Job Laravel pour les tâches asynchrones.

```php
<?php

namespace App\Jobs;

use App\Models\Order;
use App\Services\PdfGenerator;
use App\Services\EmailService;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Exception;

final class GenerateInvoiceJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    /**
     * Nombre de tentatives.
     */
    public int $tries = 3;

    /**
     * Timeout en secondes.
     */
    public int $timeout = 120;

    /**
     * Délai max avant retry (en secondes).
     */
    public int $backoff = [30, 60, 120]; // Croissant

    /**
     * Supprime le job après échec.
     */
    public bool $deleteWhenMissingModels = true;

    /**
     * Crée une nouvelle instance de job.
     */
    public function __construct(
        private readonly Order $order,
        private readonly string $locale = 'fr'
    ) {
        // Place le job sur une connexion spécifique
        $this->onQueue('invoices');

        // Retarde l'exécution
        $this->delay(now()->addSeconds(5));
    }

    /**
     * Exécute le job.
     */
    public function handle(
        PdfGenerator $pdf,
        EmailService $email
    ): void {
        try {
            // Génère le PDF
            $pdfContent = $pdf->generateInvoice($this->order);

            // Stocke le fichier
            $path = "invoices/{$this->order->id}/invoice.pdf";
            Storage::disk('s3')->put($path, $pdfContent);

            // Met à jour la commande
            $this->order->update([
                'invoice_path' => $path,
                'invoiced_at' => now(),
            ]);

            // Envoie l'email
            $email->sendInvoice($this->order, $path);

            Log::info('Invoice generated', [
                'order_id' => $this->order->id,
                'path' => $path,
            ]);

        } catch (Exception $e) {
            Log::error('Failed to generate invoice', [
                'order_id' => $this->order->id,
                'error' => $e->getMessage(),
            ]);

            // Relance avec backoff
            $this->release(30);
        }
    }

    /**
     * Gère l'échec du job.
     */
    public function failed(Exception $exception): void
    {
        // Notifie l'admin
        notify(new InvoiceGenerationFailed($this->order, $exception));

        // Marque la commande comme échouée
        $this->order->update([
            'invoice_status' => 'failed',
        ]);

        Log::error('Invoice job failed permanently', [
            'order_id' => $this->order->id,
            'error' => $exception->getMessage(),
            'attempts' => $this->attempts(),
        ]);
    }

    /**
     * ID unique du job pour la déduplication.
     */
    public function uniqueId(): string
    {
        return "invoice:{$this->order->id}";
    }
}
```

## Batch Job

```php
<?php

namespace App\Jobs;

use Illuminate\Bus\Batch;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Throwable;

final class ImportProductsJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $timeout = 300; // 5 minutes

    public function __construct(
        private readonly array $productsData
    ) {
        $this->onQueue('imports');
    }

    public function handle(): void
    {
        foreach ($this->productsData as $productData) {
            // Traitement de chaque produit
            ProcessProductJob::dispatch($productData);
        }
    }
}

// Utilisation avec batch
use Illuminate\Bus\Batch;
use Illuminate\Support\Facades\Bus;
use Throwable;

$batch = Bus::batch([
    new ImportProductsJob($productsChunk1),
    new ImportProductsJob($productsChunk2),
    new ImportProductsJob($productsChunk3),
])->then(function (Batch $batch) {
    // Tous les jobs réussis
    Log::info('Import completed', ['batch_id' => $batch->id]);
})->catch(function (Batch $batch, Throwable $e) {
    // Un job a échoué
    Log::error('Import failed', ['batch_id' => $batch->id, 'error' => $e->getMessage()]);
})->finally(function (Batch $batch) {
    // Toujours exécuté
    Notification::route('mail', 'admin@example.com')
        ->notify(new ImportCompletedNotification($batch));
})->dispatch();
```

## Chained Job

```php
<?php

use Illuminate\Support\Facades\Bus;

Bus::chain([
    // Étape 1: Importe les produits
    new ImportProductsJob($data),

    // Étape 2: Génère les catégories
    new GenerateCategoriesJob(),

    // Étape 3: Nettoie le cache
    new ClearCacheJob(),

    // Étape 4: Envoie la notification
    function () {
        Notification::route('mail', 'admin@example.com')
            ->notify(new ImportCompletedNotification());
    },
])->dispatch();
```

## Dispatch Conditional

```php
<?php

// Dispatch si condition remplie
if ($order->total > 1000) {
    GenerateInvoiceJob::dispatch($order);
}

// Dispatch avec retard
ProcessPaymentJob::dispatch($order)
    ->delay(now()->addMinutes(5));

// Dispatch sur une queue spécifique
SendEmailJob::dispatch($user)
    ->onQueue('emails');

// Dispatch à un moment précis
CleanupJob::dispatch()->delay(now()->addDays(7));
```

## Points Clés

1. **ShouldQueue** : Interface pour les jobs
2. **$tries** : Nombre de tentatives
3. **$timeout** : Temps max d'exécution
4. **$backoff** : Délai entre tentatives
5. **handle()** : Logique principale
6. **failed()** : Gestion des échecs définitifs
7. **Batch** : Groupes de jobs
8. **Chain** : Jobs séquentiels
