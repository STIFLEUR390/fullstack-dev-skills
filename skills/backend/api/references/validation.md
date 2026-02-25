# API Validation

## Validation Best Practices

Validation ensures data integrity and security. In Laravel, use Form Request classes for reusable validation logic.

### Why Form Requests?

1. **Separation of concerns**: Validation logic separated from controller
2. **Reusability**: Use same validation in multiple places
3. **Testing**: Easier to test validation independently
4. **Authorization**: Built-in authorization hook
5. **Clean controllers**: Controllers focus on business logic

## Form Request Structure

### Creating a Form Request

```bash
php artisan make:request StoreProductRequest
php artisan make:request UpdateProductRequest
```

### Basic Form Request

```php
// app/Http/Requests/StoreProductRequest.php
namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreProductRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        // Simple authorization
        return auth()->check();

        // Role-based authorization
        return $this->user()->isAdmin();

        // Resource-based authorization
        return $this->user()->can('create', Product::class);
    }

    /**
     * Get the validation rules that apply to the request.
     */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'slug' => ['required', 'string', 'unique:products,slug'],
            'description' => ['nullable', 'string'],
            'price' => ['required', 'numeric', 'min:0', 'max:999999.99'],
            'category_id' => ['required', 'exists:categories,id'],
            'is_active' => ['boolean'],
            'tags' => ['array'],
            'tags.*' => ['string', 'max:50'],
            'metadata' => ['array'],
        ];
    }

    /**
     * Get custom messages for validator errors.
     */
    public function messages(): array
    {
        return [
            'name.required' => 'The product name is required.',
            'price.min' => 'The price cannot be negative.',
            'category_id.exists' => 'The selected category does not exist.',
        ];
    }

    /**
     * Get custom attributes for validator errors.
     */
    public function attributes(): array
    {
        return [
            'category_id' => 'category',
            'is_active' => 'active status',
        ];
    }
}
```

## Common Validation Rules

### String Validation

```php
return [
    'name' => ['required', 'string', 'min:3', 'max:255'],
    'email' => ['required', 'email', 'max:255'],
    'phone' => ['required', 'string', 'regex:/^[0-9]{10,15}$/'],
    'website' => ['nullable', 'url', 'max:255'],
    'password' => ['required', 'string', 'min:8', 'confirmed'],
    'slug' => ['required', 'alpha_dash', 'unique:products,slug'],
];
```

### Numeric Validation

```php
return [
    'price' => ['required', 'numeric', 'min:0', 'max:999999.99'],
    'quantity' => ['required', 'integer', 'min:1', 'max:10000'],
    'discount' => ['nullable', 'numeric', 'min:0', 'max:100'],
    'rating' => ['nullable', 'integer', 'between:1,5'],
];
```

### Date Validation

```php
return [
    'published_at' => ['nullable', 'date', 'after:now'],
    'birth_date' => ['nullable', 'date', 'before:today', 'after:1900-01-01'],
    'start_date' => ['required', 'date', 'before:end_date'],
    'end_date' => ['required', 'date', 'after:start_date'],
];
```

### File Validation

```php
return [
    'avatar' => ['nullable', 'image', 'max:2048', 'mimes:jpg,png,webp'],
    'document' => ['nullable', 'file', 'mimes:pdf,doc,docx', 'max:10240'],
    'images' => ['array', 'max:5'],
    'images.*' => ['required', 'image', 'max:2048'],
];
```

### Array Validation

```php
return [
    'tags' => ['required', 'array', 'min:1', 'max:10'],
    'tags.*' => ['required', 'string', 'max:50'],
    'items' => ['required', 'array'],
    'items.*.id' => ['required', 'integer'],
    'items.*.quantity' => ['required', 'integer', 'min:1'],
    'items.*.price' => ['required', 'numeric', 'min:0'],
];
```

### Database Validation

```php
return [
    'email' => ['required', 'email', 'unique:users,email'],
    'category_id' => ['required', 'exists:categories,id'],
    'user_id' => ['required', 'exists:users,id,active,1'],
    'slug' => ['required', 'unique:products,slug,' . $this->product],
];
```

## Update vs Create Validation

### Ignoring ID on Update

```php
// app/Http/Requests/UpdateProductRequest.php
public function rules(): array
{
    return [
        'name' => ['required', 'string', 'max:255'],
        'slug' => ['required', 'string', 'unique:products,slug,' . $this->product],
        'email' => ['required', 'email', 'unique:users,email,' . $this->user()->id],
    ];
}
```

### Conditional Rules

```php
public function rules(): array
{
    return [
        'password' => [
            'required_if:is_new,true',
            'nullable',
            'string',
            'min:8',
            'confirmed'
        ],
        'company_name' => [
            'required_if:user_type,company',
            'nullable',
            'string',
            'max:255'
        ],
        'delivery_address' => [
            'required_with:phone',
            'nullable',
            'string'
        ],
    ];
}
```

### Sometimes Rule (Optional Fields)

```php
public function rules(): array
{
    return [
        'name' => ['sometimes', 'required', 'string', 'max:255'],
        'description' => ['nullable', 'string'],
        'tags' => ['sometimes', 'array', 'min:1'],
    ];
}
```

## Dynamic Validation

### Based on User Role

```php
public function rules(): array
{
    $rules = [
        'name' => ['required', 'string', 'max:255'],
        'price' => ['required', 'numeric', 'min:0'],
    ];

    // Admins can set discount
    if ($this->user()->isAdmin()) {
        $rules['discount'] = ['nullable', 'numeric', 'min:0', 'max:100'];
        $rules['internal_notes'] = ['nullable', 'string'];
    }

    return $rules;
}
```

### Based on Other Fields

```php
public function rules(): array
{
    $type = $this->input('type');

    return [
        'type' => ['required', 'in:digital,physical'],
        'download_url' => ['required_if:type,digital', 'url'],
        'shipping_weight' => ['required_if:type,physical', 'numeric', 'min:0'],
        'dimensions' => ['required_if:type,physical', 'array'],
    ];
}
```

## Custom Validation Rules

### Creating Custom Rule

```bash
php artisan make:rule StrongPassword
```

```php
// app/Rules/StrongPassword.php
namespace App\Rules;

use Illuminate\Contracts\Validation\ValidationRule;

class StrongPassword implements ValidationRule
{
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (!preg_match('/[A-Z]/', $value)) {
            $fail('The :attribute must contain at least one uppercase letter.');
        }

        if (!preg_match('/[a-z]/', $value)) {
            $fail('The :attribute must contain at least one lowercase letter.');
        }

        if (!preg_match('/[0-9]/', $value)) {
            $fail('The :attribute must contain at least one number.');
        }

        if (!preg_match('/[!@#$%^&*]/', $value)) {
            $fail('The :attribute must contain at least one special character.');
        }
    }
}
```

### Using Custom Rule

```php
use App\Rules\StrongPassword;

public function rules(): array
{
    return [
        'password' => ['required', 'string', 'min:8', new StrongPassword],
    ];
}
```

### Rule Objects with Parameters

```php
// app/Rules/ValidDomain.php
class ValidDomain implements ValidationRule
{
    public function __construct(
        protected array $allowedTlds
    ) {}

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        $tld = substr(strrchr($value, '.'), 1);

        if (!in_array($tld, $this->allowedTlds)) {
            $fail('The :attribute must have a valid top-level domain.');
        }
    }
}

// Usage
['website' => [new ValidDomain(['com', 'net', 'org'])]]
```

## Nested Validation

### Nested Objects

```php
public function rules(): array
{
    return [
        'user' => ['required', 'array'],
        'user.name' => ['required', 'string', 'max:255'],
        'user.email' => ['required', 'email'],
        'user.profile' => ['required', 'array'],
        'user.profile.bio' => ['nullable', 'string'],
        'user.profile.avatar' => ['nullable', 'url'],
    ];
}
```

### Nested Arrays

```php
public function rules(): array
{
    return [
        'items' => ['required', 'array', 'min:1'],
        'items.*.id' => ['required', 'integer', 'exists:products,id'],
        'items.*.quantity' => ['required', 'integer', 'min:1', 'max:100'],
        'items.*.price' => ['required', 'numeric', 'min:0'],
        'items.*.options' => ['nullable', 'array'],
        'items.*.options.color' => ['nullable', 'string'],
    ];
}
```

## Using Validated Data

### In Controller

```php
public function store(StoreProductRequest $request)
{
    // Access validated data
    $product = Product::create($request->validated());

    // Merge additional data
    $product = Product::create(array_merge(
        $request->validated(),
        ['slug' => Str::slug($request->name)]
    ));

    // Access individual validated fields
    $name = $request->validated('name');

    return new ProductResource($product);
}
```

### Preparation Hook

```php
// app/Http/Requests/StoreProductRequest.php
protected function prepareForValidation()
{
    $this->merge([
        'slug' => Str::slug($this->name),
        'user_id' => auth()->id(),
    ]);
}

// Or modify input
protected function prepareForValidation()
{
    $this->merge([
        'price' => $this->price * 100, // Convert to cents
    ]);
}
```

### After Validation Hook

```php
// app/Http/Requests/StoreProductRequest.php
protected function passedValidation()
{
    // Runs after validation passes
    $this->merge([
        'created_by' => auth()->id(),
    ]);
}
```

## Validation Response Format

### Customizing Failed Response

```php
// app/Exceptions/Handler.php
use Illuminate\Validation\ValidationException;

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
}
```

### Form Request with Custom Error Format

```php
// app/Http/Requests/StoreProductRequest.php
protected function failedValidation(Validator $validator)
{
    throw new HttpResponseException(
        response()->json([
            'success' => false,
            'message' => 'The given data was invalid.',
            'errors' => $validator->errors(),
        ], 422)
    );
}
```

## Best Practices

1. **Always use Form Requests** for API validation
2. **Validate early** - Form Request runs before controller
3. **Use specific rules** - Avoid generic rules when specific exists
4. **Provide helpful messages** - Custom messages improve UX
5. **Validate relationships** - Use `exists` and `unique` rules
6. **Sanitize input** - Use `prepareForValidation()` for cleanup
7. **Never trust client-side validation** - Always validate server-side
8. **Use Type Declarations** - PHP 8.1+ types add extra safety
