# REST API Overview

## What is REST?

REST (Representational State Transfer) is an architectural style for distributed systems, particularly web APIs. It was defined by Roy Fielding in his 2000 doctoral dissertation and relies on a stateless, client-server protocol, almost always HTTP.

### Key Constraints

1. **Client-Server**: Separation of concerns between UI and data storage
2. **Stateless**: Each request contains all information needed to understand it
3. **Cacheable**: Responses must define themselves as cacheable or not
4. **Uniform Interface**: Simple, standardized interface (4 sub-constraints below)
5. **Layered System**: Client cannot tell if connected to end server or intermediary

### Uniform Interface Sub-Constraints

1. **Resource identification** (URIs)
2. **Resource manipulation through representations**
3. **Self-descriptive messages** (media types, HTTP verbs)
4. **Hypermedia as the engine of application state** (HATEOAS)

## HTTP Methods (Verbs)

| Method | Description | Idempotent | Safe | Response |
|--------|-------------|------------|------|----------|
| GET | Retrieve resource | Yes | Yes | 200 OK, 404 Not Found |
| POST | Create resource | No | No | 201 Created, 422 Validation Error |
| PUT | Replace entire resource | Yes | No | 200 OK, 204 No Content, 404 Not Found |
| PATCH | Partial update | No | No | 200 OK, 204 No Content, 404 Not Found |
| DELETE | Remove resource | Yes | No | 204 No Content, 404 Not Found |
| HEAD | Headers only | Yes | Yes | 200 OK, 404 Not Found |
| OPTIONS | Communication options | Yes | Yes | 200 OK (Allow header) |

### When to Use PUT vs PATCH

```php
// PUT - Complete replacement
PUT /api/users/123
{
    "name": "John",
    "email": "john@example.com",
    "bio": "Developer"
}
// Entire resource required, missing fields = null

// PATCH - Partial update
PATCH /api/users/123
{
    "bio": "Senior Developer"
}
// Only specified fields updated
```

## HTTP Status Codes

### Success Codes (2xx)

- **200 OK**: Request succeeded, data returned
- **201 Created**: Resource created successfully
- **202 Accepted**: Request accepted for async processing
- **204 No Content**: Success, no body (DELETE, PUT)

### Redirection Codes (3xx)

- **301 Moved Permanently**: Resource has new permanent URI
- **304 Not Modified**: Resource not modified (ETag/If-None-Match)

### Client Error Codes (4xx)

- **400 Bad Request**: Malformed request syntax
- **401 Unauthorized**: Authentication required
- **403 Forbidden**: Authenticated but not authorized
- **404 Not Found**: Resource doesn't exist
- **405 Method Not Allowed**: HTTP method not supported
- **409 Conflict**: Request conflicts with current state
- **415 Unsupported Media Type**: Content-Type not accepted
- **422 Unprocessable Entity**: Semantic errors (validation)
- **429 Too Many Requests**: Rate limit exceeded

### Server Error Codes (5xx)

- **500 Internal Server Error**: Unexpected server error
- **501 Not Implemented**: Feature not implemented
- **503 Service Unavailable**: Service temporarily down

## Resource URIs Design

### Best Practices

```php
// ✅ Good - Plural nouns, kebab-case
GET /api/users
GET /api/users/{id}
GET /api/users/{id}/posts
GET /api/users/{user}/posts/{post}/comments

// ❌ Bad - Verbs, inconsistent
GET /api/getUser
GET /api/user
GET /api/user_posts
```

### Query Parameters

```php
// Filtering
GET /api/products?category=electronics&price_min=100

// Pagination
GET /api/products?page=2&per_page=25

// Sorting
GET /api/products?sort=price&order=desc

// Search
GET /api/products?q=laptop

// Fields selection (partial response)
GET /api/products?fields=id,name,price
```

## HATEOAS (Hypermedia)

HATEOAS means each response contains links to related actions, allowing clients to discover the API dynamically.

```json
{
    "id": 1,
    "name": "Product A",
    "price": 99.99,
    "_links": {
        "self": {
            "href": "/api/products/1"
        },
        "update": {
            "href": "/api/products/1"
        },
        "delete": {
            "href": "/api/products/1"
        },
        "category": {
            "href": "/api/categories/5"
        },
        "reviews": {
            "href": "/api/products/1/reviews"
        }
    }
}
```

### Laravel Implementation

```php
// app/Http/Resources/ProductResource.php
public function toArray($request): array
{
    return [
        'id' => $this->id,
        'name' => $this->name,
        '_links' => [
            'self' => [
                'href' => route('api.products.show', $this->id),
                'method' => 'GET'
            ],
            'update' => [
                'href' => route('api.products.update', $this->id),
                'method' => 'PUT'
            ],
            'delete' => [
                'href' => route('api.products.destroy', $this->id),
                'method' => 'DELETE'
            ],
        ],
    ];
}
```

## Content Negotiation

### Media Types

- **application/json**: JSON (most common)
- **application/vnd.api+json**: JSON:API specification
- **application/xml**: XML
- **application/hal+json**: HAL (Hypertext Application Language)

### Laravel Header Handling

```php
// Check Accept header
if ($request->wantsJson()) {
    // Return JSON
}

if ($request->expectsJson()) {
    // Shorter alternative
}

// Force JSON response
Route::get('/api/products', function () {
    return Product::all();
})->middleware('json.response');
```

## Statelessness

Each request must contain all context. Never rely on server-side sessions.

```php
// ❌ Wrong - Relies on session
Route::get('/api/user', function () {
    return auth()->user(); // Uses session cookie
});

// ✅ Correct - Token in header
Route::get('/api/user', function (Request $request) {
    $token = $request->bearerToken();
    // Validate token and return user
});
```

## Laravel RESTful Routing

```php
// Automatic resource routes
Route::apiResource('products', ProductController::class);

// Generates:
// GET    /api/products         → index()
// POST   /api/products         → store()
// GET    /api/products/{id}    → show()
// PUT/PATCH /api/products/{id} → update()
// DELETE /api/products/{id}    → destroy()

// API resources skip create/edit forms (no web UI)
Route::resource('products', ProductController::class);
// Includes: GET /products/create, GET /products/{id}/edit
```
