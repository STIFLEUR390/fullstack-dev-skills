# Form Request Template

Form Request Laravel pour la validation et l'autorisation.

```php
<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Contracts\Validation\Validator;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Support\Str;

final class StoreProductRequest extends FormRequest
{
    /**
     * Détermine si l'utilisateur est autorisé à faire cette requête.
     */
    public function authorize(): bool
    {
        // Option 1: Toujours autorisé
        // return true;

        // Option 2: Via Policy
        // return $this->user()->can('create', Product::class);

        // Option 3: Logique personnalisée
        return $this->user()?->isAdmin() ?? false;
    }

    /**
     * Règles de validation.
     *
     * @return array<string, ValidationRule|array|string>
     */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'slug' => ['nullable', 'string', 'unique:products,slug'],
            'description' => ['nullable', 'string'],
            'price' => ['required', 'numeric', 'min:0', 'max:999999.99'],
            'category_id' => ['required', 'exists:categories,id'],
            'is_active' => ['boolean'],
            'tags' => ['array'],
            'tags.*' => ['string', 'max:50'],
            'images' => ['array', 'max:5'],
            'images.*' => ['image', 'max:2048'], // 2MB max
        ];
    }

    /**
     * Prépare les données pour la validation.
     */
    protected function prepareForValidation(): void
    {
        $this->merge([
            'slug' => $this->slug ?: Str::slug($this->name),
            'is_active' => $this->boolean('is_active'),
        ]);
    }

    /**
     * Messages de validation personnalisés.
     */
    public function messages(): array
    {
        return [
            'name.required' => 'Le nom est obligatoire.',
            'price.required' => 'Le prix est obligatoire.',
            'price.min' => 'Le prix doit être positif.',
            'category_id.exists' => 'La catégorie sélectionnée n\'existe pas.',
            'images.*.image' => 'Chaque fichier doit être une image.',
            'images.*.max' => 'Les images ne peuvent pas dépasser 2MB.',
        ];
    }

    /**
     * Attributs de validation personnalisés.
     */
    public function attributes(): array
    {
        return [
            'name' => 'nom',
            'price' => 'prix',
            'category_id' => 'catégorie',
        ];
    }

    /**
     * Gère un échec de validation.
     */
    protected function failedValidation(Validator $validator): void
    {
        $response = response()->json([
            'success' => false,
            'message' => 'Validation errors',
            'errors' => $validator->errors(),
        ], 422);

        throw new HttpResponseException($response);
    }

    /**
     * Données validées avec transformation.
     */
    public function validated(): array
    {
        $data = parent::validated();

        // Ajouter automatiquement l'utilisateur
        $data['user_id'] = $this->user()->id;

        // Transformer les tags
        if (isset($data['tags'])) {
            $data['tags'] = array_map('strtolower', $data['tags']);
        }

        return $data;
    }
}
```

## Update Request

```php
<?php

namespace App\Http\Requests;

final class UpdateProductRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('update', $this->product);
    }

    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'string', 'max:255'],
            'price' => ['sometimes', 'numeric', 'min:0'],
            // ignore l'ID actuel pour la règle unique
            'slug' => ['sometimes', 'string', 'unique:products,slug,' . $this->product->id],
        ];
    }

    protected function prepareForValidation(): void
    {
        if ($this->has('name')) {
            $this->merge([
                'slug' => Str::slug($this->name),
            ]);
        }
    }
}
```

## Validation Conditionnelle

```php
<?php

public function rules(): array
{
    $rules = [
        'type' => ['required', 'in:physical,digital'],
        'name' => ['required', 'string'],
    ];

    // Règles conditionnelles
    if ($this->type === 'physical') {
        $rules['weight'] = ['required', 'numeric'];
        $rules['dimensions'] = ['required', 'string'];
    } elseif ($this->type === 'digital') {
        $rules['download_url'] = ['required', 'url'];
        $rules['license'] = ['required', 'string'];
    }

    return $rules;
}
```

## Points Clés

1. **authorize()** : Toujours vérifier les permissions
2. **rules()** : Retourne un tableau de règles
3. **prepareForValidation()** : Transforme les données avant validation
4. **messages()** : Messages d'erreur personnalisés
5. **failedValidation()** : Format de réponse JSON
6. **validated()** : Surcharge pour transformer les données validées
