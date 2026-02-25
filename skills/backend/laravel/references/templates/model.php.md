# Model Template

Modèle Eloquent avec relationships, casts, et scopes.

```php
<?php

namespace App\Models;

use App\Enums\OrderStatus;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Order extends Model
{
    use HasFactory;

    /**
     * Les attributs qui sont mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'user_id',
        'total',
        'status',
        'notes',
    ];

    /**
     * Les attributs qui doivent être castés.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'total' => 'decimal:2',
        'status' => OrderStatus::class,
        'created_at' => 'datetime:Y-m-d H:i:s',
        'updated_at' => 'datetime:Y-m-d H:i:s',
    ];

    /**
     * Relation avec l'utilisateur.
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Les items de la commande.
     */
    public function items(): HasMany
    {
        return $this->hasMany(OrderItem::class);
    }

    /**
     * Les produits de la commande.
     */
    public function products(): BelongsToMany
    {
        return $this->belongsToMany(Product::class)
            ->withPivot('quantity', 'price')
            ->withTimestamps();
    }

    /**
     * Scope: Commandes payées.
     */
    public function scopePaid(Builder $query): Builder
    {
        return $query->where('status', OrderStatus::PAID);
    }

    /**
     * Scope: Commandes d'un utilisateur.
     */
    public function scopeForUser(Builder $query, User $user): Builder
    {
        return $query->where('user_id', $user->id);
    }

    /**
     * Scope: Recherche par référence.
     */
    public function scopeSearch(Builder $query, string $term): Builder
    {
        return $query->where('id', 'like', "%{$term}%")
            ->orWhere('notes', 'like', "%{$term}%");
    }

    /**
     * Vérifie si la commande peut être payée.
     */
    public function canBePaid(): bool
    {
        return $this->status === OrderStatus::PENDING;
    }

    /**
     * Vérifie si la commande peut être annulée.
     */
    public function canBeCancelled(): bool
    {
        return $this->status !== OrderStatus::DELIVERED
            && $this->status !== OrderStatus::CANCELLED;
    }

    /**
     * Mutator: Formate le total en euros.
     */
    public function getFormattedTotalAttribute(): string
    {
        return number_format($this->total, 2, ',', ' ') . ' €';
    }

    /**
     * Accessor: Calcule le total des items.
     */
    public function getItemsTotalAttribute(): float
    {
        return $this->items->sum(function ($item) {
            return $item->price * $item->quantity;
        });
    }

    /**
     * Query: Statistiques des commandes.
     */
    public function scopeStatistics(Builder $query): array
    {
        return [
            'total' => $query->count(),
            'total_amount' => $query->sum('total'),
            'pending' => $query->where('status', OrderStatus::PENDING)->count(),
            'paid' => $query->where('status', OrderStatus::PAID)->count(),
        ];
    }
}
```

## Points Clés

1. **$fillable** : Mass assignment protection
2. **$casts** : Auto-casting des types
3. **Relations** : Type hints sur les méthodes de relation
4. **Scopes** : Réutilisation des requêtes
5. **Accessors/Mutators** : `get*Attribute` / `set*Attribute`
6. **Helper methods** : Métier (canBePaid, etc.)
