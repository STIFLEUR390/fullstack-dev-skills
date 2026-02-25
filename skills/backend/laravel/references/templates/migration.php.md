# Migration Template

Migration Laravel pour créer une table avec index, foreign keys, et types.

```php
<?php

use App\Enums\OrderStatus;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Crée la table orders.
     */
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')
                ->constrained()
                ->onDelete('cascade');
            $table->decimal('total', 10, 2);
            $table->enum('status', array_column(OrderStatus::cases(), 'value'))
                ->default(OrderStatus::PENDING->value);
            $table->text('notes')->nullable();
            $table->timestamps();

            // Index
            $table->index('user_id');
            $table->index('status');
            $table->index('created_at');
        });
    }

    /**
     * Supprime la table orders.
     */
    public function down(): void
    {
        Schema::disableForeignKeyConstraints();
        Schema::dropIfExists('orders');
        Schema::enableForeignKeyConstraints();
    }
};
```

## Migration avec Table Pivot

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('order_product', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')
                ->constrained()
                ->onDelete('cascade');
            $table->foreignId('product_id')
                ->constrained()
                ->onDelete('cascade');
            $table->integer('quantity')->default(1);
            $table->decimal('price', 10, 2);
            $table->timestamps();

            // Unique constraint pour éviter les doublons
            $table->unique(['order_id', 'product_id']);

            // Index
            $table->index('order_id');
            $table->index('product_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('order_product');
    }
};
```

## Modifier une Table

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // Ajouter une colonne
            $table->string('avatar')->nullable()->after('email');
            $table->timestamp('email_verified_at')->nullable();

            // Modifier une colonne (nécessite doctrine/dbal)
            $table->string('name', 100)->change();

            // Renommer une colonne
            $table->renameColumn('old_name', 'new_name');

            // Supprimer une colonne
            // $table->dropColumn(['column1', 'column2']);
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['avatar', 'email_verified_at']);
            $table->string('name', 255)->change();
            $table->renameColumn('new_name', 'old_name');
        });
    }
};
```

## Points Clés

1. **Foreign keys** : `constrained()` automatise la référence
2. **onDelete** : Gère la suppression en cascade
3. **Index** : Ajoute des index sur les colonnes frequently queried
4. **Enum** : Utilise les enums PHP 8.1+
5. **Decimal** : Pour les montants (précision importante)
6. **Nullable** : Pour les champs optionnels
7. **dropIfExists** : Utilise disableForeignKeyConstraints pour éviter les erreurs
