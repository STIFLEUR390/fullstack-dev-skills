---
name: graphql
description: This skill should be used when the user asks to "create a GraphQL schema", "define GraphQL types", "write GraphQL resolvers", "create GraphQL queries", "create GraphQL mutations", "setup GraphQL subscriptions", or mentions "Lighthouse", "GraphQL SDL", "@lazy", "@complexity", "N+1 problem", or "dataloader". Covers GraphQL API design with Laravel Lighthouse, schema definition, queries, mutations, subscriptions, resolvers, and performance optimization.
version: 1.0.0
user-invocable: true
category: backend
tags: [graphql, api, schema, resolvers, lighthouse, subscriptions, queries, mutations]
related-skills: laravel, php, api, mysql, postgresql
references: references/overview.md, references/schema.md, references/resolvers.md, references/lighthouse.md, references/best-practices.md
versions:
  lighthouse: "6.0"
  php: "8.3"
  laravel: "11.0"
license: MIT
---

# GraphQL Skill

Progressive guidance for GraphQL API development with Laravel Lighthouse, covering schema design, resolvers, queries, mutations, subscriptions, and performance optimization.

## Quick Start

```graphql
# graphql/schema.graphql
type Query {
    user(id: ID! @eq): User @find
    users: [User!]! @paginate
}

type Mutation {
    createUser(input: CreateUserInput! @spread): User @create
    updateUser(input: UpdateUserInput! @spread): User @update
}

type User {
    id: ID!
    name: String!
    email: String!
    posts: [Post!]! @hasMany
    createdAt: DateTime! @rename(attribute: "created_at")
}
```

```php
# app/GraphQL/Queries/UserQuery.php
namespace App\GraphQL\Queries;

final class UserQuery
{
    public function __invoke($_, array $args)
    {
        return User::findOrFail($args['id']);
    }
}
```

## When to Use

Activate this skill when:
- Creating or editing `graphql/schema.graphql` files
- Working with GraphQL types, inputs, enums, or unions
- Writing custom resolvers or mutations
- Implementing GraphQL subscriptions
- Optimizing N+1 queries with dataloaders
- Using Lighthouse directives (`@lazy`, `@complexity`, `@spread`, etc.)
- User mentions "GraphQL", "Lighthouse", "SDL", "resolvers"

## Critical Rules

1. **Schema-first approach** - Define schema in SDL first, then implement resolvers
2. **Prefer built-in directives** - Use Lighthouse's `@create`, `@update`, `@paginate` before writing custom resolvers
3. **Avoid N+1 queries** - Always use `@lazy` or dataloaders for relation fields
4. **Complexity limits** - Use `@complexity` directive to prevent deep query abuse
5. **Type safety** - Leverage PHP 8.3 types and strict mode in resolvers

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Understanding GraphQL fundamentals |
| **Schema** | [schema.md](references/schema.md) | Defining types, inputs, enums, unions |
| **Resolvers** | [resolvers.md](references/resolvers.md) | Writing custom resolvers and dataloaders |
| **Lighthouse** | [lighthouse.md](references/lighthouse.md) | Using Lighthouse directives and features |
| **Best Practices** | [best-practices.md](references/best-practices.md) | Naming, errors, performance patterns |

## Quick Reference

### Basic Schema Definition

```graphql
# graphql/schema.graphql
type Query {
    posts: [Post!]! @paginate(type: PAGINATOR, defaultCount: 20)
    post(id: ID! @eq): Post @find
}

type Mutation {
    createPost(title: String!, content: String!): Post! @create
}

type Post {
    id: ID!
    title: String!
    content: String!
    author: User! @belongsTo
    comments: [Comment!]! @hasMany
    createdAt: DateTime! @rename(attribute: "created_at")
}
```

### Custom Resolver

```php
// app/GraphQL/Queries/FeedQuery.php
namespace App\GraphQL\Queries;

use App\Models\Post;
use Illuminate\Support\Facades\Auth;

final class FeedQuery
{
    public function __invoke($_, array $args)
    {
        return Post::query()
            ->whereHas('author.followers', fn($q) => $q->where('user_id', Auth::id()))
            ->latest()
            ->paginate($args['first'] ?? 20);
    }
}
```

```graphql
# In schema.graphql
type Query {
    feed(first: Int = 20): PostPaginator! @field(resolver: "App\\\\GraphQL\\\\Queries\\\\FeedQuery")
}
```

### Mutation with Validation

```php
// app/GraphQL/Mutations/CreatePostMutation.php
namespace App\GraphQL\Mutations;

use App\GraphQL\Validators\CreatePostValidator;
use App\Models\Post;
use Illuminate\Support\Facades\Auth;

final class CreatePostMutation
{
    public function __invoke($_, array $args)
    {
        (new CreatePostValidator)->validate($args);

        return Auth::user()->posts()->create($args);
    }
}
```

### Avoid N+1 with @lazy

```graphql
type Post {
    comments: [Comment!]! @hasMany @lazy
    author: User! @belongsTo @lazy
}
```

### Complexity Protection

```graphql
type Query {
    searchPosts(
        query: String!
        first: Int = 10
        includeComments: Boolean = false
    ): PostPaginator! @complexity(resolver: "App\\\\GraphQL\\\\Complexity\\\\SearchComplexity")
}
```

```php
// app/GraphQL/Complexity/SearchComplexity.php
namespace App\GraphQL\Complexity;

final class SearchComplexity
{
    public function __invoke(int $childrenComplexity, array $args): int
    {
        $complexity = $args['first'] ?? 10;

        if ($args['includeComments'] ?? false) {
            $complexity *= 5; // Comments are expensive
        }

        return $complexity + $childrenComplexity;
    }
}
```

## Context7 Integration

Before implementing complex features, verify via Context7:

1. **Resolve Lighthouse docs**: `mcp__context7__resolve-library-id` with "laravel lighthouse"
2. **Query patterns**: `mcp__context7__query-docs` with libraryId `/nuwave/lighthouse`

Example queries:
- "Lighthouse @complexity directive usage"
- "Lighthouse custom field resolver with arguments"
- "Lighthouse @lazy directive for N+1 prevention"
- "Lighthouse subscriptions with Pusher"

## Related Skills

- **laravel**: Laravel models, relationships, and services
- **php**: PHP 8.3+ types and standard library
- **api**: REST API design patterns for comparison
- **mysql**: MySQL optimization for GraphQL queries
- **postgresql**: PostgreSQL features and JSONB support
