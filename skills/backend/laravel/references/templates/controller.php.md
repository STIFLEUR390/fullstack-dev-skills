# Controller Template

Contrôleur Laravel avec Action injection et Resource.

```php
<?php

namespace App\Http\Controllers;

use App\Actions\CreateUserAction;
use App\Actions\UpdateUserAction;
use App\Actions\DeleteUserAction;
use App\Http\Requests\StoreUserRequest;
use App\Http\Requests\UpdateUserRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

final class UserController extends Controller
{
    public function index(): AnonymousResourceCollection
    {
        $users = User::query()
            ->with('orders') // Eager load si nécessaire
            ->paginate(20);

        return UserResource::collection($users);
    }

    public function store(
        StoreUserRequest $request,
        CreateUserAction $action
    ): UserResource {
        $user = $action->execute($request->validated());

        return new UserResource($user);
    }

    public function show(User $user): UserResource
    {
        $user->load(['orders', 'profile']); // Eager load si nécessaire

        return new UserResource($user);
    }

    public function update(
        UpdateUserRequest $request,
        User $user,
        UpdateUserAction $action
    ): UserResource {
        $user = $action->execute($user, $request->validated());

        return new UserResource($user);
    }

    public function destroy(
        User $user,
        DeleteUserAction $action
    ): JsonResponse {
        $action->execute($user);

        return response()->json([], 204);
    }
}
```

## Usage

```bash
php artisan make:controller UserController --api
```

## Points Clés

1. **Type hints** sur toutes les méthodes
2. **Action injection** pour la logique métier
3. **Form Request** pour la validation
4. **API Resources** pour les réponses
5. **Route model binding** automatique (`User $user`)
