# API Versioning

## Why Version Your API?

API versioning allows you to evolve your API without breaking existing clients. It's essential for:

1. **Backward compatibility** - Old clients continue working
2. **Smooth migrations** - Clients can upgrade on their schedule
3. **Innovation** - Add breaking changes without disrupting users
4. **Deprecation** - Phase out old features gracefully

## Versioning Strategies

### 1. URL Versioning

Include version in the URL path.

```php
// routes/api.php
Route::prefix('v1')->group(function () {
    Route::apiResource('products', ProductControllerV1::class);
});

Route::prefix('v2')->group(function () {
    Route::apiResource('products', ProductControllerV2::class);
});
```

**Pros:**
- Clear and explicit
- Easy to route
- Industry standard
- Easy to cache by URL

**Cons:**
- URLs can get long
- Version visible in all requests

### 2. Header Versioning

Include version in a custom header.

```php
// routes/api.php
Route::group(['middleware' => 'api.version'], function () {
    Route::apiResource('products', ProductController::class);
});

// app/Http/Middleware/ApiVersionMiddleware.php
public function handle($request, Closure $next)
{
    $version = $request->header('API-Version', 'v1');

    if (!in_array($version, ['v1', 'v2'])) {
        return response()->json(['error' => 'Invalid API version'], 400);
    }

    $request->attributes->set('api_version', $version);

    return $next($request);
}

// In controller
public function index(Request $request)
{
    $version = $request->attributes->get('api_version');

    return match($version) {
        'v1' => $this->indexV1(),
        'v2' => $this->indexV2(),
    };
}
```

**Pros:**
- URLs remain clean
- Version independent of endpoint
- More RESTful

**Cons:**
- Harder to cache
- Less discoverable
- Custom header needed

### 3. Query Parameter Versioning

Include version as query parameter.

```php
// routes/api.php
Route::apiResource('products', ProductController::class);

// app/Http/Controllers/ProductController.php
public function index(Request $request)
{
    $version = $request->query('version', 'v1');

    return match($version) {
        'v1' => $this->indexV1(),
        'v2' => $this->indexV2(),
        default => response()->json(['error' => 'Invalid version'], 400),
    };
}
```

**Pros:**
- Easy to implement
- No URL structure changes

**Cons:**
- Query string pollution
- Caching complications
- Not RESTful

### 4. Content Negotiation (Accept Header)

Use Accept header for versioning.

```php
// app/Http/Controllers/ProductController.php
public function index(Request $request)
{
    $accept = $request->header('Accept', 'application/vnd.api.v1+json');

    return match($accept) {
        'application/vnd.api.v1+json' => $this->indexV1(),
        'application/vnd.api.v2+json' => $this->indexV2(),
        default => response()->json(['error' => 'Unsupported media type'], 415),
    };
}

// Set response content type
return response()
    ->json($data)
    ->header('Content-Type', 'application/vnd.api.v2+json');
```

**Pros:**
- Most RESTful approach
- Standards-compliant

**Cons:**
- Complex implementation
- Poor discoverability
- Caching challenges

## Recommended Strategy: URL Versioning

URL versioning is the most practical approach for Laravel APIs.

### Directory Structure

```
app/
├── Http/
│   ├── Controllers/
│   │   ├── Api/
│   │   │   ├── V1/
│   │   │   │   ├── ProductController.php
│   │   │   │   └── UserController.php
│   │   │   └── V2/
│   │   │       ├── ProductController.php
│   │   │       └── UserController.php
│   │   └── Controllers/
│   ├── Resources/
│   │   ├── V1/
│   │   │   └── ProductResource.php
│   │   └── V2/
│   │       └── ProductResource.php
│   └── Requests/
│       ├── V1/
│       │   └── StoreProductRequest.php
│       └── V2/
│           └── StoreProductRequest.php
```

### Implementation

```php
// routes/api.php

// API v1 routes
Route::prefix('v1')
    ->namespace('App\Http\Controllers\Api\V1')
    ->group(function () {
        Route::apiResource('products', ProductController::class);
        Route::apiResource('users', UserController::class);
    });

// API v2 routes
Route::prefix('v2')
    ->namespace('App\Http\Controllers\Api\V2')
    ->group(function () {
        Route::apiResource('products', ProductController::class);
        Route::apiResource('users', UserController::class);
        // New endpoints
        Route::get('products/{product}/reviews', [ProductController::class, 'reviews']);
    });
```

### Version-Specific Controllers

```php
// app/Http/Controllers/Api/V1/ProductController.php
namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\ProductResource;
use App\Models\Product;

class ProductController extends Controller
{
    public function index()
    {
        return ProductResource::collection(Product::paginate(25));
    }

    public function show(Product $product)
    {
        return new ProductResource($product);
    }
}

// app/Http/Controllers/Api/V2/ProductController.php
namespace App\Http\Controllers\Api\V2;

use App\Http\Controllers\Controller;
use App\Http\Resources\V2\ProductResource;
use App\Models\Product;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    public function index(Request $request)
    {
        // V2 supports filtering
        $query = Product::query();

        if ($request->has('category')) {
            $query->where('category_id', $request->category);
        }

        if ($request->has('search')) {
            $query->search($request->search);
        }

        return ProductResource::collection($query->paginate(25));
    }

    public function show(Product $product)
    {
        // V2 includes relationships
        $product->load(['category', 'reviews']);
        return new ProductResource($product);
    }

    public function reviews(Product $product)
    {
        // New V2 endpoint
        return ReviewResource::collection($product->reviews);
    }
}
```

### Version-Specific Resources

```php
// app/Http/Resources/V1/ProductResource.php
namespace App\Http\Resources\V1;

use Illuminate\Http\Resources\Json\JsonResource;

class ProductResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'price' => $this->price,
            'description' => $this->description,
        ];
    }
}

// app/Http/Resources/V2/ProductResource.php
namespace App\Http\Resources\V2;

use Illuminate\Http\Resources\Json\JsonResource;

class ProductResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'id' => $this->id,
            'type' => 'product',
            'attributes' => [
                'name' => $this->name,
                'price' => [
                    'amount' => $this->price,
                    'currency' => 'USD',
                ],
                'description' => $this->description,
                'sku' => $this->sku,
            ],
            'relationships' => [
                'category' => [
                    'data' => [
                        'id' => $this->category_id,
                        'type' => 'category',
                    ],
                ],
            ],
            'links' => [
                'self' => route('v1.products.show', $this->id),
            ],
        ];
    }
}
```

### Version-Specific Requests

```php
// app/Http/Requests/V1/StoreProductRequest.php
namespace App\Http\Requests\V1;

use Illuminate\Foundation\Http\FormRequest;

class StoreProductRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'price' => ['required', 'numeric'],
            'description' => ['nullable', 'string'],
        ];
    }
}

// app/Http/Requests/V2/StoreProductRequest.php
namespace App\Http\Requests\V2;

use App\Http\Requests\V1\StoreProductRequest as V1StoreProductRequest;

class StoreProductRequest extends V1StoreProductRequest
{
    public function rules(): array
    {
        $rules = parent::rules();

        // V2 requires additional fields
        $rules['sku'] = ['required', 'string', 'unique:products,sku'];
        $rules['category_id'] = ['required', 'exists:categories,id'];

        return $rules;
    }
}
```

## Version Routing Helper

### Centralized Version Router

```php
// app/Http/Controllers/Api/V1/ApiController.php
namespace App\Http\Controllers\Api\V1;

use Illuminate\Http\Request;

abstract class ApiController extends Controller
{
    protected function getVersion(): string
    {
        return 'v1';
    }

    protected function response($data, int $status = 200)
    {
        return response()->json([
            'data' => $data,
            'meta' => [
                'version' => $this->getVersion(),
                'timestamp' => now()->toIso8601String(),
            ],
        ], $status);
    }
}

// app/Http/Controllers/Api/V2/ApiController.php
namespace App\Http\Controllers\Api\V2;

use App\Http\Controllers\Api\V1\ApiController as V1ApiController;

abstract class ApiController extends V1ApiController
{
    protected function getVersion(): string
    {
        return 'v2';
    }
}
```

## Default Version

### Setting Default Version

```php
// routes/api.php

// Redirect root to latest version
Route::redirect('/', '/api/v2');

// Or use route for latest
Route::prefix('latest')
    ->namespace('App\Http\Controllers\Api\V2')
    ->group(function () {
        Route::apiResource('products', ProductController::class);
    });
```

### Version Discovery

```php
// GET /api
Route::get('/', function () {
    return response()->json([
        'current_version' => 'v2',
        'supported_versions' => ['v1', 'v2'],
        'deprecated_versions' => [],
        'documentation' => [
            'v1' => 'https://api.example.com/docs/v1',
            'v2' => 'https://api.example.com/docs/v2',
        ],
    ]);
});
```

## Deprecation Strategy

### Sunset Headers

```php
// app/Http/Middleware/ApiDeprecationMiddleware.php
namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class ApiDeprecationMiddleware
{
    public function handle(Request $request, Closure $next)
    {
        $response = $next($request);

        // Check if this is v1 (deprecated)
        if (str_starts_with($request->path(), 'api/v1')) {
            $response->headers->set('X-API-Deprecated', 'true');
            $response->headers->set('Sunset', now()->addMonths(6)->toRfc7231String());
            $response->headers->set(
                'Link',
                '<https://api.example.com/docs/v2-migration>; rel="deprecation"; type="text/html"'
            );
        }

        return $response;
    }
}
```

### Deprecation Warning in Response

```php
// app/Http/Resources/V1/ProductResource.php
public function with($request)
{
    return [
        'meta' => [
            'version' => 'v1',
            'deprecated' => true,
            'sunset_date' => '2025-06-01',
            'migration_guide' => 'https://api.example.com/docs/migration-v1-to-v2',
        ],
    ];
}
```

## Version Best Practices

1. **Start with v1** - Even if first release, version from day one
2. **Document breaking changes** - Clear migration guides
3. **Give ample notice** - 6-12 months deprecation period
4. **Maintain old versions** - Don't break during deprecation period
5. **Use semantic versioning** - Major.Minor.Patch for internal versioning
6. **Share code across versions** - Use inheritance or services
7. **Version at major boundaries** - Don't version for every change
8. **Provide upgrade tools** - Scripts or guides for migration
9. **Monitor usage** - Track which versions are in use
10. **Communicate changes** - Email, blog posts, in-API notices

## Version Comparison

| Strategy | Discoverability | Caching | Complexity | Recommendation |
|----------|----------------|---------|------------|----------------|
| URL | High | Easy | Low | **Best** |
| Header | Medium | Hard | Medium | Good for internal |
| Query | Medium | Medium | Low | Simple apps |
| Accept | Low | Hard | High | Pure REST |

## Example Complete Setup

```php
// routes/api.php
Route::namespace('App\Http\Controllers\Api')->group(function () {
    // v1 - Deprecated, sunset 2025-06-01
    Route::prefix('v1')
        ->middleware(['api.deprecation'])
        ->group(function () {
            Route::apiResource('products', V1\ProductController::class);
        });

    // v2 - Current stable
    Route::prefix('v2')->group(function () {
        Route::apiResource('products', V2\ProductController::class);
    });

    // Latest alias (points to v2)
    Route::prefix('latest')
        ->redirect('/', '/api/v2');

    // Version info
    Route::get('/', [VersionController::class, 'index']);
});
```
