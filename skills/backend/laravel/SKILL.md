---
name: laravel
description: This skill should be used when the user asks to "create a Laravel controller", "generate a Laravel model", "create a migration", "Laravel routing", "Laravel validation", "Eloquent relationships", "Laravel queues", "Laravel jobs", or works with .php files in a Laravel project. Covers Laravel 12 features, routes, controllers, models, migrations, services, queues, events, testing with Pest.
version: 2.0.0
user-invocable: true
category: backend
tags: [laravel, php, backend, framework, api, eloquent]
related-skills: php, mysql, postgresql, api, testing
references: references/overview.md, references/patterns.md, references/gotchas.md, references/laravel12.md
versions:
  laravel: "12.0"
  php: "8.3"
license: MIT
---

# Laravel Framework Skill

Progressive guidance for Laravel 12 projects with modern patterns and best practices.

## Quick Start

```php
// app/Actions/CreateUserAction.php
namespace App\Actions;

final class CreateUserAction
{
    public function execute(array $data): User
    {
        return User::query()->create($data);
    }
}

// app/Http/Controllers/UserController.php
public function store(CreateUserRequest $request, CreateUserAction $action)
{
    $user = $action->execute($request->validated());
    return new UserResource($user);
}
```

## When to Use

Activate this skill when:
- Creating or editing `.php` files in a Laravel project
- Working with routes (routes/web.php, routes/api.php)
- Creating controllers, models, migrations, requests, resources
- Implementing business logic (services, actions)
- Setting up queues, jobs, events
- Writing tests with Pest
- User mentions "Laravel", "Eloquent", "Artisan"

## Critical Rules

1. **Thin controllers** - Delegate business logic to Action classes or Services
2. **Form Requests** - Validation always in Form Request classes, never in controllers
3. **API Resources** - Use Resources for API responses, never return models directly
4. **Migrations** - Always create migrations before models to define schema first
5. **Type hints** - Use strict types and readonly properties where possible

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Starting a new Laravel project |
| **Patterns** | [patterns.md](references/patterns.md) | Implementing Actions, Services, Repositories |
| **Gotchas** | [gotchas.md](references/gotchas.md) | Debugging common issues |
| **Laravel 12** | [laravel12.md](references/laravel12.md) | New Laravel 12 features and changes |

### Templates

| Template | Purpose |
|----------|---------|
| [controller.php.md](references/templates/controller.php.md) | Controller with Action injection |
| [action.php.md](references/templates/action.php.md) | Single-purpose Action class |
| [model.php.md](references/templates/model.php.md) | Eloquent model with relationships |
| [migration.php.md](references/templates/migration.php.md) | Database migration |
| [request.php.md](references/templates/request.php.md) | Form Request validation |
| [resource.php.md](references/templates/resource.php.md) | API Resource transformation |
| [job.php.md](references/templates/job.php.md) | Queued job |
| [test.php.md](references/templates/test.php.md) | Pest test |

## Quick Reference

### Artisan Commands

```bash
# Controller
php artisan make:controller UserController --api

# Model with migration and resource
php artisan make:model User -m -r

# Migration
php artisan make:migration create_users_table

# Request
php artisan make:request StoreUserRequest

# Resource
php artisan make:resource UserResource

# Job
php artisan make:job ProcessOrder

# Test
php artisan make:test UserTest --pest
```

### Route Definition

```php
// routes/api.php
Route::apiResource('users', UserController::class);
Route::prefix('users')->group(function () {
    Route::get('{user}/orders', [UserOrderController::class, 'index']);
});
```

### Eloquent Relationships

```php
// User has many Orders
public function orders(): HasMany
{
    return $this->hasMany(Order::class);
}

// Order belongs to User
public function user(): BelongsTo
{
    return $this->belongsTo(User::class);
}
```

## Context7 Integration

Before implementing complex features, verify via Context7:

1. **Resolve Laravel docs**: `mcp__context7__resolve-library-id` with "laravel"
2. **Query patterns**: `mcp__context7__query-docs` with libraryId `/laravel/framework`

Example queries:
- "Laravel 11 Form Request validation rules"
- "Eloquent relationship types with examples"
- "Laravel queue jobs with batches"
- "Pest testing Laravel features"

## Related Skills

- **php**: PHP 8.3+ types and standard library
- **mysql**: MySQL schema and optimization
- **postgresql**: PostgreSQL features and optimization
- **api**: REST API design patterns
- **testing**: Testing strategies with Pest/Vitest
