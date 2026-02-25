---
name: rest-api
description: This skill should be used when the user asks to "create a REST API", "design API endpoints", "implement RESTful routes", "create API resources", "add validation to API", "handle API errors", "version an API", or mentions REST concepts (GET, POST, PUT, DELETE, status codes, HATEOAS, resource naming). Covers REST API design principles, Laravel API resources, validation, error handling, and API versioning.
version: 1.0.0
user-invocable: true
category: backend
tags: [rest, api, laravel, http, json, validation, versioning, error-handling]
related-skills: laravel, php, database
references: references/overview.md, references/design.md, references/validation.md, references/errors.md, references/versioning.md
versions:
  laravel: 11.x
  php: 8.3
license: MIT
---

# REST API

## Quick Start

Create a RESTful API endpoint in Laravel using controllers and API resources:

```php
// routes/api.php
Route::apiResource('products', ProductController::class);

// app/Http/Controllers/ProductController.php
public function index()
{
    return ProductResource::collection(Product::paginate(25));
}

public function store(StoreProductRequest $request)
{
    $product = Product::create($request->validated());
    return new ProductResource($product)->additional(['message' => 'Product created']);
}

// app/Http/Resources/ProductResource.php
public function toArray($request): array
{
    return [
        'id' => $this->id,
        'name' => $this->name,
        'price' => $this->price,
        'links' => [
            'self' => route('products.show', $this->id),
        ],
    ];
}
```

## When to Use

Activate this skill when:
- Creating or editing API routes files (`routes/api.php`)
- Building API Controllers with Laravel
- Designing API responses and resources
- Implementing request validation for APIs
- Working with API versioning strategies
- Handling API errors and status codes
- Creating Form Request classes
- Implementing HATEOAS patterns
- User mentions "REST", "API", "endpoints", "resources", "status codes"

## Critical Rules

1. **Resource Naming** - Use plural nouns for resources (`/users`, `/products`) and kebab-case for nested routes (`/users/{user}/active-orders`)
2. **HTTP Verbs** - Use proper HTTP methods: GET (read), POST (create), PUT/PATCH (update), DELETE (remove) with appropriate status codes
3. **Status Codes** - Return semantically correct codes: 200/201 for success, 204 for no content, 400 for client errors, 422 for validation failures, 500 for server errors
4. **API Resources** - Always use Laravel API Resources to transform and format responses, never return models directly
5. **Validation** - Use Form Request classes for validation, keeping controllers clean and validation logic reusable

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **REST Principles** | [overview.md](references/overview.md) | When starting API development |
| **Resource Design** | [design.md](references/design.md) | When designing endpoints and data structures |
| **Validation** | [validation.md](references/validation.md) | When implementing input validation |
| **Error Handling** | [errors.md](references/errors.md) | When structuring error responses |
| **Versioning** | [versioning.md](references/versioning.md) | When planning API evolution |

## Quick Reference

### Standard API Routes

```php
// routes/api.php - Automatic resource routing
Route::apiResource('products', ProductController::class);
// Generates: GET, POST, PUT/PATCH, DELETE endpoints

// Nested resources
Route::apiResource('users.posts', PostController::class);
// /users/{user}/posts

// Partial resource routes
Route::apiResource('products', ProductController::class)
    ->only(['index', 'show']);
Route::apiResource('orders', OrderController::class)
    ->except(['destroy']);
```

### API Resource Example

```php
// app/Http/Resources/ProductResource.php
class ProductResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'type' => 'product',
            'id' => $this->id,
            'attributes' => [
                'name' => $this->name,
                'price' => $this->price,
                'stock' => $this->stock,
            ],
            'relationships' => [
                'category' => new CategoryResource($this->whenLoaded('category')),
            ],
            'links' => [
                'self' => route('products.show', $this->id),
                'update' => route('products.update', $this->id),
            ],
        ];
    }
}
```

### Form Request Validation

```php
// app/Http/Requests/StoreProductRequest.php
class StoreProductRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'price' => ['required', 'numeric', 'min:0'],
            'stock' => ['integer', 'min:0'],
        ];
    }

    public function messages(): array
    {
        return [
            'price.min' => 'The price must be positive.',
        ];
    }
}
```

### Common Status Codes

```php
// Success
return response()->json($data, 200);           // OK
return response()->json($data, 201);           // Created
return response()->json(null, 204);            // No Content

// Client Errors
return response()->json(['error' => '...'], 400);  // Bad Request
return response()->json(['error' => '...'], 401);  // Unauthorized
return response()->json(['error' => '...'], 403);  // Forbidden
return response()->json(['error' => '...'], 404);  // Not Found
return response()->json(['error' => '...'], 422);  // Validation Error
return response()->json(['error' => '...'], 429);  // Too Many Requests

// Server Errors
return response()->json(['error' => '...'], 500);  // Internal Server Error
return response()->json(['error' => '...'], 503);  // Service Unavailable
```

### Error Response Format

```php
// Consistent error structure
return response()->json([
    'success' => false,
    'message' => 'Validation failed',
    'errors' => [
        'email' => ['The email field is required.'],
        'password' => ['The password must be at least 8 characters.'],
    ],
], 422);
```

### API Versioning (URL-based)

```php
// routes/api.php
Route::prefix('v1')->group(function () {
    Route::apiResource('products', ProductControllerV1::class);
});

Route::prefix('v2')->group(function () {
    Route::apiResource('products', ProductControllerV2::class);
});
```

## Context7 Integration

Before implementing, verify documentation via Context7:

1. **Resolve library ID**: Use `mcp__context7__resolve-library-id` with query `/laravel/framework`
2. **Query documentation**:
   - "Laravel API Resources documentation"
   - "Form Request validation in Laravel"
   - "API route definition in Laravel"

## Related Skills

- **laravel**: Core Laravel framework features (Eloquent, migrations, etc.)
- **php**: PHP language features and best practices
- **database**: Database design, queries, and relationships
