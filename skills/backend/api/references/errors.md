# API Error Handling

## Error Response Standards

Consistent error responses are crucial for API usability. They help developers debug issues and provide meaningful feedback to end users.

### Standard Error Response Structure

```json
{
    "success": false,
    "message": "Validation failed",
    "errors": {
        "email": [
            "The email field is required.",
            "The email must be a valid email address."
        ]
    },
    "meta": {
        "timestamp": "2024-01-15T10:30:00Z",
        "request_id": "req_a1b2c3d4"
    }
}
```

## HTTP Status Codes for Errors

### 4xx Client Errors

| Status | Use Case | Example |
|--------|----------|---------|
| 400 Bad Request | Malformed syntax | Invalid JSON |
| 401 Unauthorized | Missing/invalid auth | No token provided |
| 403 Forbidden | Valid auth, no permission | Regular user accessing admin |
| 404 Not Found | Resource doesn't exist | GET /api/products/999 |
| 405 Method Not Allowed | Wrong HTTP method | POST on read-only endpoint |
| 409 Conflict | State conflict | Duplicate resource |
| 415 Unsupported Media Type | Wrong Content-Type | XML sent to JSON API |
| 422 Unprocessable Entity | Validation errors | Required field missing |
| 429 Too Many Requests | Rate limit exceeded | 100 req/min exceeded |

### 5xx Server Errors

| Status | Use Case | Example |
|--------|----------|---------|
| 500 Internal Server Error | Unexpected error | Uncaught exception |
| 501 Not Implemented | Feature not implemented | Endpoint exists but not coded |
| 503 Service Unavailable | Service down | Maintenance mode |

## Laravel Exception Handling

### Global Handler Configuration

```php
// app/Exceptions/Handler.php
namespace App\Exceptions;

use Illuminate\Foundation\Exceptions\Handler as ExceptionHandler;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Throwable;

class Handler extends ExceptionHandler
{
    /**
     * A list of exception types with their corresponding custom log levels.
     */
    protected $levels = [
        //
    ];

    /**
     * A list of the exception types that are not reported.
     */
    protected $dontReport = [
        //
    ];

    /**
     * A list of the inputs that are never flashed to the session on validation exceptions.
     */
    protected $dontFlash = [
        'current_password',
        'password',
        'password_confirmation',
    ];

    /**
     * Register the exception handling callbacks for the application.
     */
    public function register(): void
    {
        $this->renderable(function (ValidationException $e, Request $request) {
            if ($request->expectsJson()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation failed',
                    'errors' => $e->errors(),
                ], 422);
            }
        });

        $this->renderable(function (HttpException $e, Request $request) {
            if ($request->expectsJson()) {
                return response()->json([
                    'success' => false,
                    'message' => $e->getMessage() ?: 'An error occurred',
                ], $e->getStatusCode());
            }
        });

        $this->renderable(function (NotFoundHttpException $e, Request $request) {
            if ($request->expectsJson()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Resource not found',
                ], 404);
            }
        });

        $this->renderable(function (AuthenticationException $e, Request $request) {
            if ($request->expectsJson()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthenticated',
                ], 401);
            }
        });

        $this->renderable(function (AuthorizationException $e, Request $request) {
            if ($request->expectsJson()) {
                return response()->json([
                    'success' => false,
                    'message' => 'This action is unauthorized',
                ], 403);
            }
        });
    }
}
```

### Custom Exception Class

```php
// app/Exceptions/ApiException.php
namespace App\Exceptions;

use Exception;

class ApiException extends Exception
{
    protected array $errors = [];
    protected int $statusCode;

    public function __construct(
        string $message,
        int $statusCode = 500,
        array $errors = []
    ) {
        parent::__construct($message);
        $this->statusCode = $statusCode;
        $this->errors = $errors;
    }

    public function getStatusCode(): int
    {
        return $this->statusCode;
    }

    public function getErrors(): array
    {
        return $this->errors;
    }

    public function render(): \Illuminate\Http\JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $this->message,
            'errors' => $this->errors,
        ], $this->statusCode);
    }
}
```

### Using Custom Exception

```php
// In controller or service
throw new ApiException('Product out of stock', 400);

// With additional error details
throw new ApiException(
    'Cannot process order',
    422,
    [
        'items' => ['Product 123 is out of stock'],
        'shipping' => ['Invalid shipping address'],
    ]
);
```

## Validation Error Responses

### Standard Format

```php
// ValidationException automatically provides this structure
{
    "message": "The given data was invalid.",
    "errors": {
        "name": ["The name field is required."],
        "email": ["The email must be a valid email address."],
        "password": ["The password must be at least 8 characters."]
    }
}
```

### Custom Validation Response

```php
// app/Exceptions/Handler.php
$this->renderable(function (ValidationException $e, Request $request) {
    return response()->json([
        'success' => false,
        'message' => 'The given data was invalid.',
        'errors' => $e->errors(),
        'meta' => [
            'timestamp' => now()->toIso8601String(),
            'request_id' => $request->header('X-Request-ID'),
        ],
    ], 422);
});
```

## Not Found Errors

### Model Not Found Exception

```php
// routes/api.php
Route::apiResource('products', ProductController::class);

// ProductController.php
public function show(Product $product)
{
    // Laravel automatically throws ModelNotFoundException
    // if product doesn't exist (route model binding)
    return new ProductResource($product);
}

// Global handler for ModelNotFoundException
$this->renderable(function (ModelNotFoundException $e, Request $request) {
    if ($request->expectsJson()) {
        $model = class_basename($e->getModel());

        return response()->json([
            'success' => false,
            'message' => "{$model} not found",
        ], 404);
    }
});
```

### Manual 404

```php
// In controller
public function show($id)
{
    $product = Product::find($id);

    if (!$product) {
        return response()->json([
            'success' => false,
            'message' => 'Product not found',
        ], 404);
    }

    return new ProductResource($product);
}

// Or use abort helper
abort(404, 'Product not found');

// With JSON response
abort(response()->json([
    'success' => false,
    'message' => 'Product not found',
], 404));
```

## Authentication Errors

### Unauthenticated Response

```php
// app/Exceptions/Handler.php
use Illuminate\Auth\AuthenticationException;

protected function unauthenticated($request, AuthenticationException $exception)
{
    if ($request->expectsJson()) {
        return response()->json([
            'success' => false,
            'message' => 'Unauthenticated',
            'errors' => [
                'token' => ['Invalid or missing authentication token'],
            ],
        ], 401);
    }

    return redirect()->guest(route('login'));
}
```

### Token Invalid

```php
// In auth middleware or controller
if (!$this->auth->validateToken($request->bearerToken())) {
    return response()->json([
        'success' => false,
        'message' => 'Invalid authentication token',
    ], 401);
}
```

## Authorization Errors

### Forbidden Response

```php
// app/Exceptions/Handler.php
use Illuminate\Auth\Access\AuthorizationException;

$this->renderable(function (AuthorizationException $e, Request $request) {
    if ($request->expectsJson()) {
        return response()->json([
            'success' => false,
            'message' => 'This action is unauthorized',
            'errors' => [
                'permission' => ['You do not have permission to perform this action'],
            ],
        ], 403);
    }
});
```

### In Controller with Gates

```php
public function update(Request $request, Product $product)
{
    if (Gate::denies('update-product', $product)) {
        return response()->json([
            'success' => false,
            'message' => 'You do not own this product',
        ], 403);
    }

    $product->update($request->validated());

    return new ProductResource($product);
}
```

## Server Errors

### Logging Errors

```php
// app/Exceptions/Handler.php
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Throwable;

public function report(Throwable $e)
{
    // Log all exceptions
    if ($this->shouldReport($e)) {
        logger()->error($e->getMessage(), [
            'exception' => get_class($e),
            'trace' => $e->getTraceAsString(),
            'request' => request()->all(),
        ]);
    }

    parent::report($e);
}
```

### Generic Error Response

```php
// app/Exceptions/Handler.php
public function render($request, Throwable $e)
{
    if ($request->expectsJson()) {
        // For production, don't expose internal errors
        if (app()->environment('production')) {
            return response()->json([
                'success' => false,
                'message' => 'An unexpected error occurred',
                'errors' => [
                    'server' => ['Please try again later'],
                ],
            ], 500);
        }

        // In development, show full error details
        return response()->json([
            'success' => false,
            'message' => $e->getMessage(),
            'exception' => get_class($e),
            'trace' => $e->getTrace(),
        ], 500);
    }

    return parent::render($request, $e);
}
```

## Rate Limiting Errors

### Rate Limiter

```php
// routes/api.php
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Support\Facades\RateLimiter;

RateLimiter::for('api', function (Request $request) {
    return Limit::perMinute(60)->by($request->user()?->id ?: $request->ip());
});

// Apply to routes
Route::middleware(['throttle:api'])->group(function () {
    Route::apiResource('products', ProductController::class);
});
```

### Custom Rate Limit Response

```php
// app/Exceptions/Handler.php
use Illuminate\Http\Exceptions\ThrottleRequestsException;

$this->renderable(function (ThrottleRequestsException $e, Request $request) {
    if ($request->expectsJson()) {
        return response()->json([
            'success' => false,
            'message' => 'Too many requests',
            'errors' => [
                'rate_limit' => [
                    'Rate limit exceeded. Please try again later.',
                ],
            ],
            'retry_after' => $e->getHeaders()['Retry-After'] ?? null,
        ], 429);
    }
});
```

## Business Logic Errors

### Domain-Specific Exceptions

```php
// app/Exceptions/InsufficientStockException.php
namespace App\Exceptions;

use Exception;

class InsufficientStockException extends Exception
{
    protected int $available;
    protected int $requested;

    public function __construct(int $available, int $requested)
    {
        $this->available = $available;
        $this->requested = $requested;

        parent::__construct(
            "Only {$available} items available, {$requested} requested"
        );
    }

    public function render(): \Illuminate\Http\JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $this->getMessage(),
            'errors' => [
                'quantity' => [
                    'available' => $this->available,
                    'requested' => $this->requested,
                ],
            ],
        ], 422);
    }
}
```

### Using in Service/Controller

```php
// In service class
if ($product->stock < $quantity) {
    throw new InsufficientStockException($product->stock, $quantity);
}
```

## Error Response Examples

### Complete Error Response

```json
{
    "success": false,
    "message": "Order processing failed",
    "errors": {
        "items": [
            "Product 123 is out of stock (requested: 2, available: 0)",
            "Product 456 is not available in your region"
        ],
        "shipping": [
            "Shipping address is required for physical products"
        ],
        "payment": [
            "Payment method is invalid"
        ]
    },
    "meta": {
        "code": "ORDER_PROCESSING_FAILED",
        "timestamp": "2024-01-15T10:30:00Z",
        "request_id": "req_a1b2c3d4",
        "documentation_url": "https://api.example.com/docs/errors/order-processing"
    }
}
```

## Best Practices

1. **Always return consistent structure** - success, message, errors
2. **Use appropriate status codes** - Don't return 200 for errors
3. **Include helpful messages** - Guide users to fix the issue
3. **Log errors server-side** - Include context and traces
4. **Hide internals in production** - Never expose stack traces
5. **Add request IDs** - Help debugging and support
6. **Provide documentation links** - For complex errors
7. **Localize messages** - Support multiple languages
8. **Version error responses** - Like any other API change
