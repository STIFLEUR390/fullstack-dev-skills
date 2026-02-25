# REST API Design

## Resource Design Principles

### Nouns over Verbs

Resources should be nouns (entities), not verbs (actions).

```php
// ✅ Good - Noun-based resources
GET    /api/users
POST   /api/users
GET    /api/users/{id}
PUT    /api/users/{id}
DELETE /api/users/{id}

// ❌ Bad - Verb-based endpoints
GET    /api/getUsers
POST   /api/createUser
GET    /api/getUserById
POST   /api/updateUser
```

### Plural vs Singular

Use plural nouns for consistency.

```php
// ✅ Good - Plural
GET /api/users
GET /api/users/{id}
GET /api/products
GET /api/orders

// ❌ Bad - Singular
GET /api/user
GET /api/product
GET /api/user/{id}/order
```

### Nesting and Relationships

Express relationships through URI nesting, but keep depth shallow (max 2-3 levels).

```php
// One level
GET /api/users/{id}/posts
GET /api/users/{id}/orders

// Two levels (use sparingly)
GET /api/users/{user}/posts/{post}/comments

// Three levels (avoid, consider alternative)
// Too deep: /api/users/{user}/posts/{post}/comments/{comment}/likes
// Alternative: GET /api/comments/{comment}/likes
```

### When to Nest vs Flat

```php
// ✅ Nest when child belongs exclusively to parent
GET /api/users/{user}/profile
GET /api/authors/{author}/books
GET /api/categories/{category}/products

// ✅ Flat when relationship is many-to-many or optional
GET /api/products?category_id=5
GET /api/users?role=admin
GET /api/comments?post_id=123
```

## Naming Conventions

### URI Format

```php
// ✅ Kebab-case for multi-word resources
GET /api/blog-posts
GET /api/user-roles
GET /api/shopping-carts

// ❌ Avoid camelCase or snake_case
GET /api/blogPosts
GET /api/user_roles
```

### Query Parameters

```php
// Filtering
GET /api/products?category=electronics&status=active

// Ranges
GET /api/products?price_min=100&price_max=500
GET /api/products?created_after=2024-01-01&created_before=2024-12-31

// Search
GET /api/products?q=laptop
GET /api/users?search=john

// Pagination
GET /api/products?page=2&per_page=25
GET /api/products?offset=50&limit=25

// Sorting
GET /api/products?sort=price&order=desc
GET /api/products?sort=-price,name  // Descending price, ascending name
```

### Field Selection

```php
// Request specific fields only
GET /api/products?fields=id,name,price

// Nested fields
GET /api/users?fields=id,name,email,profile.avatar

// Excluding fields
GET /api/products?exclude=description,metadata
```

## Laravel Route Design

### Basic Resource Routes

```php
// routes/api.php

// Complete CRUD
Route::apiResource('products', ProductController::class);

// Partial routes
Route::apiResource('categories', CategoryController::class)
    ->only(['index', 'show']);

Route::apiResource('products', ProductController::class)
    ->except(['destroy']);

// Renamed resource
Route::apiResource('users', AdminUserController::class)
    ->parameters(['users' => 'admin_user'])
    ->names([
        'index' => 'admin.users.index',
        'show' => 'admin.users.show',
    ]);
```

### Nested Resources

```php
// Nested resource routes
Route::apiResource('users.posts', PostController::class);

// Generates:
// GET    /api/users/{user}/posts
// POST   /api/users/{user}/posts
// GET    /api/users/{user}/posts/{post}
// PUT/PATCH /api/users/{user}/posts/{post}
// DELETE /api/users/{user}/posts/{post}

// Shallow nesting (only parent required for index/store)
Route::apiResource('users.posts', PostController::class)
    ->shallow();

// Generates:
// GET    /api/users/{user}/posts
// POST   /api/users/{user}/posts
// GET    /api/posts/{post}        // No parent required
// PUT/PATCH /api/posts/{post}
// DELETE /api/posts/{post}
```

### API Resource Collections

```php
// app/Http/Resources/ProductResource.php
class ProductResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'slug' => $this->slug,
            'price' => $this->price,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'created_at' => $this->created_at->toAtomString(),
            'updated_at' => $this->updated_at->toAtomString(),
        ];
    }
}

// app/Http/Resources/ProductCollection.php
class ProductCollection extends ResourceCollection
{
    public function toArray($request): array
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

// Usage
public function index(): ProductCollection
{
    return new ProductCollection(Product::paginate(25));
}
```

### Conditional Attributes

```php
// Show field only when loaded
return [
    'id' => $this->id,
    'name' => $this->name,
    'details' => ProductDetailResource::collection(
        $this->whenLoaded('details')
    ),
];

// Show field only based on condition
return [
    'id' => $this->id,
    'name' => $this->name,
    'secret' => $this->when(
        $request->user()->isAdmin(),
        $this->secret
    ),
];

// Merge when condition met
return [
    'id' => $this->id,
    'name' => $this->name,
]->mergeWhen($request->user()->can('edit'), [
    'internal_notes' => $this->internal_notes,
]);
```

## Response Structure Standards

### Single Resource Response

```json
{
    "data": {
        "id": 1,
        "type": "product",
        "attributes": {
            "name": "Product A",
            "price": 99.99
        },
        "relationships": {
            "category": {
                "data": {
                    "id": 5,
                    "type": "category"
                }
            }
        },
        "links": {
            "self": "https://api.example.com/products/1"
        }
    }
}
```

### Collection Response

```json
{
    "data": [
        {
            "id": 1,
            "type": "product",
            "attributes": {"name": "Product A", "price": 99.99}
        },
        {
            "id": 2,
            "type": "product",
            "attributes": {"name": "Product B", "price": 149.99}
        }
    ],
    "meta": {
        "total": 100,
        "page": 1,
        "per_page": 25
    },
    "links": {
        "first": "https://api.example.com/products?page=1",
        "last": "https://api.example.com/products?page=4",
        "prev": null,
        "next": "https://api.example.com/products?page=2"
    }
}
```

### Laravel Implementation

```php
// Simple data wrapper
class ProductResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'price' => $this->price,
        ];
    }
}

// JSON:API style wrapper
class ProductResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'type' => 'product',
            'id' => (string) $this->id,
            'attributes' => [
                'name' => $this->name,
                'price' => $this->price,
            ],
            'relationships' => [
                'category' => [
                    'links' => [
                        'self' => route('products.relationships.category', $this->id),
                        'related' => route('products.category', $this->id),
                    ],
                ],
            ],
            'links' => [
                'self' => route('products.show', $this->id),
            ],
        ];
    }
}
```

## Actions (Non-CRUD Operations)

### Using POST for Actions

```php
// When an operation doesn't fit CRUD
POST /api/products/{id}/publish
POST /api/products/{id}/archive
POST /api/users/{id}/verify-email
POST /api/orders/{id}/cancel
POST /api/payments/{id}/refund

// Laravel routes
Route::post('products/{product}/publish', [ProductController::class, 'publish']);
Route::post('products/{product}/archive', [ProductController::class, 'archive']);
Route::post('orders/{order}/cancel', [OrderController::class, 'cancel']);
```

### Query Actions

```php
// Actions that filter/search without side effects
GET /api/products/search?q=laptop
GET /api/users/verify-email?token=abc123
GET /api/posts/slug/my-post-slug

// Laravel routes
Route::get('products/search', [ProductController::class, 'search']);
Route::get('users/verify-email', [UserController::class, 'verifyEmail']);
```

## Bulk Operations

```php
// Bulk delete
DELETE /api/products
Body: {"ids": [1, 2, 3, 4, 5]}

// Bulk update
PATCH /api/products
Body: {
    "ids": [1, 2, 3],
    "updates": {"status": "archived"}
}

// Laravel implementation
public function bulkDestroy(Request $request)
{
    $validated = $request->validate([
        'ids' => ['required', 'array'],
        'ids.*' => ['integer', 'exists:products,id'],
    ]);

    Product::destroy($validated['ids']);

    return response()->json([
        'message' => 'Products deleted successfully',
        'deleted_count' => count($validated['ids']),
    ]);
}
```

## Best Practices Summary

1. **Use nouns, not verbs** in URIs
2. **Keep nesting shallow** (2-3 levels max)
3. **Use kebab-case** for multi-word resources
4. **Provide pagination** for large collections
5. **Enable filtering** through query parameters
6. **Use API Resources** for consistent responses
7. **Include HATEOAS links** for discoverability
8. **Version your API** from day one
9. **Document all endpoints** (OpenAPI/Swagger)
10. **Use status codes** semantically
