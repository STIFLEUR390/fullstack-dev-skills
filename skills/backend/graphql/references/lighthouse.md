# Laravel Lighthouse

Complete guide to Laravel Lighthouse, the GraphQL server for Laravel. Covers schema definition, directives, subscriptions, and advanced features.

## Installation

```bash
composer require nuwave/lighthouse
php artisan vendor:publish --provider="Nuwave\Lighthouse\LighthouseServiceProvider" --tag=lighthouse-config
php artisan vendor:publish --provider="Nuwave\Lighthouse\LighthouseServiceProvider" --tag=lighthouse-schema
```

## Configuration

### Basic Config

```php
// config/lighthouse.php
return [
    'schema' => [
        'register' => base_path('graphql/schema.graphql'),
    ],

    'route' => [
        'uri' => 'graphql',
        'middleware' => ['web', 'auth:sanctum'],
    ],

    'namespaces' => [
        'queries' => 'App\\GraphQL\\Queries',
        'mutations' => 'App\\GraphQL\\Mutations',
        'subscriptions' => 'App\\GraphQL\\Subscriptions',
        'types' => 'App\\GraphQL\\Types',
        'interfaces' => 'App\\GraphQL\\Interfaces',
        'unions' => 'App\\GraphQL\\Unions',
        'scalars' => 'App\\GraphQL\\Scalars',
    ],

    'security' => [
        'query_max_complexity' => 1000,
        'query_max_depth' => 10,
        'disable_introspection' => env('LIGHTHOUSE_DISABLE_INTROSPECTION', false),
    ],
];
```

## Core Directives

### CRUD Directives

#### @find

Find a single record by ID:

```graphql
type Query {
    user(id: ID! @eq): User @find
    post(slug: String! @eq): Post @find(key: "slug")
}
```

#### @first

Get first record matching criteria:

```graphql
type Query {
    latestPost: Post @first(key: "id", orderBy: [ { column: "created_at", order: DESC } ])
}
```

#### @paginate

Paginated results:

```graphql
type Query {
    # Simple paginator
    users: [User!]! @paginate(type: PAGINATOR, defaultCount: 20)

    # Cursor-based paginator (recommended)
    posts: [Post!]! @paginate(type: CONNECTION, defaultCount: 20)

    # With max count
    comments(first: Int = 10, page: Int): [Comment!]! @paginate(maxCount: 100)

    # With scoped query
    publishedPosts: [Post!]! @paginate(scopes: ["published"])
}
```

Return types:
- `PAGINATOR`: Returns `[Model!]!` with paginator metadata
- `CONNECTION`: Returns connection type with edges/nodes (recommended for Relay)

```graphql
type PostPaginator {
    data: [Post!]!
    paginatorInfo: PaginatorInfo!
}

type PostConnection {
    edges: [PostEdge!]!
    pageInfo: PageInfo!
}

type PostEdge {
    node: Post!
    cursor: String!
}
```

#### @create

Create new record:

```graphql
type Mutation {
    createUser(
        name: String!
        email: String!
        password: String!
    ): User @create
}

# Or with input spread
type Mutation {
    createUser(input: CreateUserInput! @spread): User! @create
}
```

#### @update

Update existing record:

```graphql
type Mutation {
    updateUser(
        id: ID!
        name: String
        email: String
    ): User @update

    updateUserWithInput(
        id: ID!
        input: UpdateUserInput! @spread
    ): User @update
}
```

#### @upsert

Update or insert:

```graphql
type Mutation {
    upsertUser(
        id: ID
        email: String!
        name: String!
    ): User @upsert
}
```

#### @delete

Delete record:

```graphql
type Mutation {
    deleteUser(id: ID!): User @delete @can(ability: "delete", find: "id")
}
```

### Filtering & Sorting

#### @where

Custom where clause:

```graphql
type Query {
    posts(
        status: String @where(key: "status")
        createdAfter: DateTime @where(key: "created_at", operator: ">=")
    ): [Post!]! @all
}
```

#### @eq

Equality check:

```graphql
type Query {
    user(id: ID! @eq): User @find
    userByEmail(email: String! @eq): User @find(key: "email")
}
```

#### @neq

Not equal:

```graphql
type Query {
    activePosts(status: String! @neq): [Post!]! @all
}
```

#### @whereIn

Where in clause:

```graphql
type Query {
    postsByTags(ids: [ID!] @whereIn): [Post!]! @all
}
```

#### @orderBy

Sort results:

```graphql
type Query {
    posts(
        orderBy: PostOrderBy @orderBy
    ): [Post!]! @all
}

enum PostOrderBy {
    CREATED_AT_ASC
    CREATED_AT_DESC
    TITLE_ASC
    TITLE_DESC
}
```

### Relationship Directives

#### @hasMany

```graphql
type User {
    posts: [Post!]! @hasMany
    publishedPosts: [Post!]! @hasMany(relation: "posts", scopes: ["published"])
}
```

With pagination:
```graphql
type User {
    posts: [Post!]! @hasMany(type: PAGINATOR, defaultCount: 20)
}
```

#### @belongsTo

```graphql
type Post {
    author: User! @belongsTo
}
```

#### @belongsToMany

```graphql
type Post {
    tags: [Tag!]! @belongsToMany(pivot: "post_tag")
}
```

#### @morphOne

```graphql
type Post {
    image: Image! @morphOne
}
```

#### @morphMany

```graphql
type Post {
    comments: [Comment!]! @morphMany
}
```

### Performance Directives

#### @lazy

Batch load relationships to prevent N+1:

```graphql
type Post {
    author: User! @belongsTo @lazy
    comments: [Comment!]! @hasMany @lazy
    tags: [Tag!]! @belongsToMany @lazy
}
```

#### @complexity

Define query complexity:

```graphql
type Query {
    search(
        term: String!
        first: Int = 10
        includeComments: Boolean = false
    ): PostPaginator! @complexity(resolver: "App\\GraphQL\\Complexity@search")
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
            $complexity *= 3;
        }

        return $complexity + $childrenComplexity;
    }
}
```

#### @cache

Cache resolver results:

```graphql
type Query {
   热门Posts: [Post!]! @cache(maxAge: 300, private: true)
}
```

### Validation Directives

#### @rules

Apply validation rules:

```graphql
type Mutation {
    createUser(
        name: String! @rules(apply: ["required", "min:3", "max:255"])
        email: String! @rules(apply: ["email", "unique:users,email"])
        password: String! @rules(apply: ["min:8", "confirmed"])
    ): User @create
}
```

#### @validator

Use Form Request:

```graphql
type Mutation {
    createUser(input: CreateUserInput! @spread): User!
        @create
        @validator(class: "App\\GraphQL\\Validators\\CreateUserValidator")
}
```

```php
// app/GraphQL/Validators/CreateUserValidator.php
namespace App\GraphQL\Validators;

use Nuwave\Lighthouse\Validation\Validator;

class CreateUserValidator extends Validator
{
    public function rules(): array
    {
        return [
            'name' => ['required', 'min:3'],
            'email' => ['required', 'email', 'unique:users,email'],
            'password' => ['required', 'min:8'],
        ];
    }

    public function messages(): array
    {
        return [
            'email.unique' => 'This email is already taken.',
        ];
    }
}
```

### Authentication & Authorization

#### @guard

Require authentication:

```graphql
type Query {
    me: User @guard @auth
    myPosts: [Post!]! @guard @hasMany
}
```

With specific guard:
```graphql
type Query {
    apiMe: User @guard(with: ["api"]) @auth
}
```

#### @auth

Get authenticated user:

```graphql
type Query {
    me: User! @guard @auth
}
```

#### @can

Authorization check:

```graphql
type Mutation {
    updateUser(id: ID!, input: UpdateUserInput! @spread): User!
        @update
        @can(ability: "update", find: "id")

    deleteUser(id: ID!): User!
        @delete
        @can(ability: "delete", find: "id")

    publishPost(id: ID!): Post!
        @field(resolver: "App\\GraphQL\\Mutations@publishPost")
        @can("publish", "id")
}
```

With policy:
```php
// app/Policies/PostPolicy.php
class PostPolicy
{
    public function publish(User $user, Post $post): bool
    {
        return $user->id === $post->user_id;
    }
}
```

### Other Useful Directives

#### @rename

Rename database column:

```graphql
type User {
    firstName: String! @rename(attribute: "first_name")
    lastName: String! @rename(attribute: "last_name")
}
```

#### @method

Call model method:

```graphql
type User {
    fullName: String! @method(name: "full_name")
    avatarUrl: String! @method(name: "avatar_url")
}
```

#### @hide

Hide from introspection:

```graphql
type User {
    password: String! @hide
    rememberToken: String! @hide
}
```

#### @deprecated

Mark as deprecated:

```graphql
type User {
    oldField: String @deprecated(reason: "Use newField instead")
    newField: String!
}
```

#### @trim

Trim input strings:

```graphql
input CreateUserInput {
    name: String! @trim
    email: String! @trim
}
```

#### @convertEmptyStringsToNull

```graphql
input UpdateUserInput {
    bio: String @convertEmptyStringsToNull
}
```

## Subscriptions

### Setup

Install required packages:
```bash
composer require pusher/pusher-php-server
npm install --save-dev laravel-echo pusher-js
```

Configure broadcasting:
```php
// config/broadcasting.php
'connections' => [
    'pusher' => [
        'driver' => 'pusher',
        'key' => env('PUSHER_APP_KEY'),
        'secret' => env('PUSHER_APP_SECRET'),
        'app_id' => env('PUSHER_APP_ID'),
        'options' => [
            'cluster' => env('PUSHER_APP_CLUSTER'),
            'useTLS' => true,
        ],
    ],
],
```

### Define Subscription

```graphql
type Subscription {
    postCreated: Post!
        @subscription(class: "App\\GraphQL\\Subscriptions\\PostCreatedSubscription")

    commentAdded(postId: ID!): Comment!
        @subscription(class: "App\\GraphQL\\Subscriptions\\CommentAddedSubscription")
}
```

### Subscription Class

```php
// app/GraphQL/Subscriptions/PostCreatedSubscription.php
namespace App\GraphQL\Subscriptions;

use Illuminate\Http\Request;
use Nuwave\Lighthouse\Subscriptions\Subscriber;
use Nuwave\Lighthouse\Schema\Types\GraphQLSubscription;

final class PostCreatedSubscription extends GraphQLSubscription
{
    public function authorize(Subscriber $subscriber, Request $request): bool
    {
        return $subscriber->context->user?->isAdmin() ?? false;
    }

    public function filter(Subscriber $subscriber, mixed $root): bool
    {
        // Only notify for published posts
        return $root->status === 'PUBLISHED';
    }
}
```

### Trigger Subscription

```php
// In your mutation or service
use Nuwave\Lighthouse\Execution\Utils\Subscription;

public function create(array $data): Post
{
    $post = Post::create($data);

    // Broadcast to subscribers
    Subscription::broadcast('postCreated', $post);

    return $post;
}
```

## Namespaces

Custom namespace configuration:

```php
// config/lighthouse.php
'namespaces' => [
    'models' => ['App', 'App\\Models'],
    'queries' => 'App\\GraphQL\\Queries',
    'mutations' => 'App\\GraphQL\\Mutations',
    'subscriptions' => 'App\\GraphQL\\Subscriptions',
    'types' => 'App\\GraphQL\\Types',
    'interfaces' => 'App\\GraphQL\\Interfaces',
    'unions' => 'App\\GraphQL\\Unions',
    'scalars' => 'App\\GraphQL\\Scalars',
    'directives' => 'App\\GraphQL\\Directives',
],
```

## Schema Stitching

Combine multiple schemas:

```php
// app/Providers/LighthouseServiceProvider.php
namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Nuwave\Lighthouse\Schema\Source\SchemaSourceProvider;

class LighthouseServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(SchemaSourceProvider::class, function () {
            return new ConcatenatedSchemaSource([
                base_path('graphql/schema.graphql'),
                base_path('graphql/users.graphql'),
                base_path('graphql/posts.graphql'),
            ]);
        });
    }
}
```
