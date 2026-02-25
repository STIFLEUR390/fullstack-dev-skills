# API Resource Template

API Resource Laravel pour transformer les modèles en réponses JSON.

```php
<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

final class ProductResource extends JsonResource
{
    /**
     * Transforme la ressource en tableau.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'description' => $this->description,
            'price' => $this->price,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'tags' => $this->when($this->tags, $this->tags),
            'is_active' => $this->is_active,
            'created_at' => $this->created_at->toIso8601String(),
            'updated_at' => $this->updated_at->toIso8601String(),

            // Liens (HATEOAS)
            'links' => [
                'self' => route('api.products.show', $this->id),
                'update' => route('api.products.update', $this->id),
                'delete' => route('api.products.destroy', $this->id),
            ],
        ];
    }

    /**
     * Métadonnées supplémentaires.
     */
    public function with(Request $request): array
    {
        return [
            'success' => true,
        ];
    }

    /**
     * Condition: inclut uniquement si admin.
     */
    public function whenAdmin(): array
    {
        return $this->when($this->user?->isAdmin(), [
            'internal_notes' => $this->notes,
            'cost_price' => $this->cost_price,
        ]);
    }
}
```

## Collection Resource

```php
<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\ResourceCollection;

final class ProductCollection extends ResourceCollection
{
    /**
     * Transforme la collection en tableau.
     *
     * @return array<int|string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'data' => $this->collection,
            'meta' => [
                'total' => $this->total(),
                'per_page' => $this->perPage(),
                'current_page' => $this->currentPage(),
                'last_page' => $this->lastPage(),
            ],
            'links' => [
                'first' => $this->url(1),
                'last' => $this->url($this->lastPage()),
                'prev' => $this->previousPageUrl(),
                'next' => $this->nextPageUrl(),
            ],
        ];
    }
}
```

## Nested Resource

```php
<?php

final class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'total' => $this->total,
            'status' => $this->status->value,
            'user' => new UserResource($this->whenLoaded('user')),

            // Items avec resource imbriquée
            'items' => OrderItemResource::collection(
                $this->whenLoaded('items')
            ),

            // Conditionnel: inclut seulement si chargé
            'payments' => PaymentResource::collection(
                $this->whenLoaded('payments')
            ),

            // Condition: seulement si demandé
            'audit_log' => $this->when(
                $request->includeAudit,
                AuditLogResource::collection($this->auditLogs)
            ),
        ];
    }
}
```

## Resource avec Relations Conditionnelles

```php
<?php

final class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,

            // Inclut seulement si la relation est chargée
            'orders' => OrderResource::collection(
                $this->whenLoaded('orders')
            ),

            // Inclut seulement si demandé via ?include=profile
            'profile' => $this->when(
                $this->relationLoaded('profile') || $request->includes('profile'),
                new ProfileResource($this->profile)
            ),

            // Fusion conditionnelle
            $this->merge($this->whenAdmin()),

            // Fusion avec condition
            $this->mergeWhen($this->isPremium(), [
                'premium_until' => $this->premium_until,
                'features' => $this->premium_features,
            ]),
        ];
    }

    protected function whenAdmin(): array
    {
        return $this->when($this->user?->isAdmin(), [
            'role' => $this->role,
            'permissions' => $this->permissions,
        ]);
    }
}
```

## Wrapping Response

```php
<?php

// Dans app/Providers/AppServiceProvider

public function boot(): void
{
    JsonResource::withoutWrapping(); // Enlève le 'data' wrapper
}

// Ou par resource
final class CustomResource extends JsonResource
{
    public static $wrap = 'product'; // Personnalisé
}
```

## Points Clés

1. **whenLoaded()** : Inclut uniquement si la relation est chargée (évite N+1)
2. **when()** : Inclut conditionnellement
3. **when($condition)** : Booléen simple
4. **whenLoaded($relation)** : Vérifie si eager loaded
5. **with()** : Métadonnées globales (success, version, etc.)
6. **HATEOAS** : Inclure les liens vers les actions
