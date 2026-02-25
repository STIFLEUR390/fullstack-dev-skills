# GraphQL Resolvers & Data Loaders

Complete guide to writing GraphQL resolvers with Laravel Lighthouse, covering custom resolvers, mutations, subscriptions, and performance optimization with dataloaders.

## Custom Field Resolvers

### Basic Resolver

```php
// app/GraphQL/Queries/UserQuery.php
namespace App\GraphQL\Queries;

use App\Models\User;

final class UserQuery
{
    public function __invoke($_, array $args)
    {
        return User::findOrFail($args['id']);
    }
}
```

Register in schema:
```graphql
type Query {
    user(id: ID!): User @field(resolver: "App\\\\GraphQL\\\\Queries\\\\UserQuery")
}
```

### Resolver with Arguments

```php
// app/GraphQL/Queries/FeedQuery.php
namespace App\GraphQL\Queries;

use App\Models\Post;
use Illuminate\Support\Facades\Auth;

final class FeedQuery
{
    public function __invoke($_, array $args)
    {
        $query = Post::query()
            ->whereHas('author.followers', fn($q) => $q->where('user_id', Auth::id()))
            ->with(['author', 'tags']);

        if (isset($args['first'])) {
            return $query->paginate($args['first']);
        }

        return $query->get();
    }
}
```

### Resolver Class with Methods

```php
// app/GraphQL/Queries/PostQueries.php
namespace App\GraphQL\Queries;

use App\Models\Post;
use Illuminate\Support\Facades\Auth;

final class PostQueries
{
    public function popular($_, array $args)
    {
        return Post::query()
            ->with('author')
            ->orderBy('views', 'desc')
            ->limit($args['limit'] ?? 10)
            ->get();
    }

    public function trending($_, array $args)
    {
        return Post::query()
            ->where('created_at', '>=', now()->subDays(7))
            ->with('author')
            ->orderBy('views', 'desc')
            ->limit($args['limit'] ?? 10)
            ->get();
    }

    public function byTag($_, array $args)
    {
        return Post::query()
            ->whereHas('tags', fn($q) => $q->where('slug', $args['slug']))
            ->with(['author', 'tags'])
            ->paginate($args['first'] ?? 20);
    }
}
```

```graphql
type Query {
    popularPosts(limit: Int = 10): [Post!]!
        @field(resolver: "App\\\\GraphQL\\\\Queries\\\\PostQueries@popular")

    trendingPosts(limit: Int = 10): [Post!]!
        @field(resolver: "App\\\\GraphQL\\\\Queries\\\\PostQueries@trending")

    postsByTag(slug: String!, first: Int = 20): PostPaginator!
        @field(resolver: "App\\\\GraphQL\\\\Queries\\\\PostQueries@byTag")
}
```

## Mutations

### Basic Mutation

```php
// app/GraphQL/Mutations/CreatePostMutation.php
namespace App\GraphQL\Mutations;

use App\Models\Post;
use Illuminate\Support\Facades\Auth;

final class CreatePostMutation
{
    public function __invoke($_, array $args)
    {
        $post = Auth::user()->posts()->create([
            'title' => $args['title'],
            'content' => $args['content'],
            'status' => 'PUBLISHED',
        ]);

        return $post;
    }
}
```

### Mutation with Validation

```php
// app/GraphQL/Mutations/CreatePostMutation.php
namespace App\GraphQL\Mutations;

use App\GraphQL\Validators\CreatePostValidator;
use App\Models\Post;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

final class CreatePostMutation
{
    public function __invoke($_, array $args)
    {
        $validator = new CreatePostValidator();

        try {
            $validated = $validator->validate($args);
        } catch (ValidationException $e) {
            throw new \Nuwave\Lighthouse\Execution\ValidationException(
                $e->validator,
                $e->response
            );
        }

        return Auth::user()->posts()->create($validated);
    }
}
```

### Mutation with Relationships

```php
// app/GraphQL/Mutations/CreatePostWithTagsMutation.php
namespace App\GraphQL\Mutations;

use App\Models\Post;
use App\Models\Tag;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

final class CreatePostWithTagsMutation
{
    public function __invoke($_, array $args)
    {
        return DB::transaction(function () use ($args) {
            $post = Auth::user()->posts()->create([
                'title' => $args['title'],
                'content' => $args['content'],
            ]);

            // Sync tags
            if (isset($args['tagIds'])) {
                $post->tags()->sync($args['tagIds']);
            }

            // Or create new tags
            if (isset($args['tags'])) {
                $tags = collect($args['tags'])->map(fn($name) => Tag::firstOrCreate(['name' => $name]));
                $post->tags()->saveMany($tags);
            }

            return $post->load('tags');
        });
    }
}
```

### Mutation with Error Handling

```php
// app/GraphQL/Mutations/DeletePostMutation.php
namespace App\GraphQL\Mutations;

use App\Models\Post;
use Nuwave\Lighthouse\Execution\Utils\Subscription;
use Illuminate\Support\Facades\Auth;

final class DeletePostMutation
{
    public function __invoke($_, array $args)
    {
        $post = Post::findOrFail($args['id']);

        if ($post->user_id !== Auth::id()) {
            throw new \GraphQL\Error\Error('Unauthorized');
        }

        $post->delete();

        // Broadcast subscription
        Subscription::broadcast('postDeleted', $post);

        return $post;
    }
}
```

## Field Resolvers

### Computed Fields

```php
// app/GraphQL/Types/UserType.php
namespace App\GraphQL\Types;

use App\Models\User;
use GraphQL\Type\Definition\ResolveInfo;
use Nuwave\Lighthouse\Support\Contracts\GraphQLContext;

final class UserType
{
    public function fullName(User $user, array $args, GraphQLContext $context, ResolveInfo $info): string
    {
        return $user->first_name . ' ' . $user->last_name;
    }

    public function avatarUrl(User $user, array $args): string
    {
        return $user->avatar ?? 'https://example.com/default-avatar.png';
    }

    public function postCount(User $user): int
    {
        return $user->posts()->count();
    }
}
```

```graphql
type User {
    id: ID!
    firstName: String!
    lastName: String!
    fullName: String! @field(resolver: "App\\\\GraphQL\\\\Types\\\\UserType@fullName")
    avatarUrl: String! @field(resolver: "App\\\\GraphQL\\\\Types\\\\UserType@avatarUrl")
    postCount: Int! @field(resolver: "App\\\\GraphQL\\\\Types\\\\UserType@postCount")
}
```

## N+1 Problem & Data Loaders

### The N+1 Problem

```graphql
query Bad {
  users {
    id
    name
    posts {  # This causes N+1 queries
      id
      title
    }
  }
}
```

Without batching, this results in:
1 query for users
+ N queries for each user's posts
= N + 1 total queries

### Solution 1: Eager Loading

```php
// app/GraphQL/Queries/UsersQuery.php
public function __invoke($_, array $args)
{
    return User::with('posts', 'profile')->get();
}
```

### Solution 2: Lighthouse @lazy Directive

```graphql
type User {
  id: ID!
  name: String!
  posts: [Post!]! @hasMany @lazy
  profile: Profile @hasOne @lazy
}
```

The `@lazy` directive automatically batches queries.

### Solution 3: Custom DataLoader

```php
// app/GraphQL/Loaders/UserPostsLoader.php
namespace App\GraphQL\Loaders;

use App\Models\Post;
use Nuwave\Lighthouse\Execution\DataLoader\BatchLoader;
use Illuminate\Database\Eloquent\Collection;

class UserPostsLoader extends BatchLoader
{
    public function resolve(array $keys): Collection
    {
        // Load posts for all users at once
        $posts = Post::query()
            ->whereIn('user_id', $keys)
            ->get()
            ->groupBy('user_id');

        // Return collection keyed by user ID
        return collect($keys)->mapWithKeys(fn($key) => [
            $key => $posts->get($key, collect()),
        ]);
    }
}
```

Register in config:
```php
// config/lighthouse.php
'batched_relations' => [
    'User.posts' => App\GraphQL\Loaders\UserPostsLoader::class,
],
```

## Subscriptions

### Basic Subscription

```php
// app/GraphQL/Subscriptions/PostCreatedSubscription.php
namespace App\GraphQL\Subscriptions;

use Illuminate\Http\Request;
use Nuwave\Lighthouse\Subscriptions\Subscriber;
use Nuwave\Lighthouse\Schema\Types\GraphQLSubscription;
use Nuwave\Lighthouse\Support\Contracts\GraphQLContext;

final class PostCreatedSubscription extends GraphQLSubscription
{
    public function authorize(Subscriber $subscriber, Request $request): bool
    {
        return $subscriber->context->user?->id !== null;
    }

    public function filter(Subscriber $subscriber, mixed $root): bool
    {
        // Only notify if post is published
        return $root->status === 'PUBLISHED';
    }
}
```

```graphql
type Subscription {
  postCreated: Post! @subscription(class: "App\\\\GraphQL\\\\Subscriptions\\\\PostCreatedSubscription")
}
```

### Trigger Subscription

```php
// app/GraphQL/Mutations/CreatePostMutation.php
use Nuwave\Lighthouse\Execution\Utils\Subscription;

public function __invoke($_, array $args)
{
    $post = Auth::user()->posts()->create($args);

    // Broadcast to subscribers
    Subscription::broadcast('postCreated', $post);

    return $post;
}
```

### Filtered Subscription

```php
// app/GraphQL/Subscriptions/MessageAddedSubscription.php
namespace App\GraphQL\Subscriptions;

use Nuwave\Lighthouse\Subscriptions\Subscriber;

final class MessageAddedSubscription extends GraphQLSubscription
{
    public function authorize(Subscriber $subscriber, Request $request): bool
    {
        $chatId = $subscriber->args['chatId'] ?? null;

        return $subscriber->context->user
            ?->chats()
            ->where('id', $chatId)
            ->exists() ?? false;
    }

    public function filter(Subscriber $subscriber, mixed $root): bool
    {
        return $root->chat_id === $subscriber->args['chatId'];
    }
}
```

```graphql
type Subscription {
  messageAdded(chatId: ID!): Message!
    @subscription(class: "App\\\\GraphQL\\\\Subscriptions\\\\MessageAddedSubscription")
}
```

## Error Handling

### Custom Error Formatting

```php
// app/GraphQL/Exceptions/Handler.php
namespace App\GraphQL\Exceptions;

use GraphQL\Error\Error;
use Nuwave\Lighthouse\Execution\ErrorHandler;
use Illuminate\Validation\ValidationException;

final class ErrorHandler implements ErrorHandler
{
    public function handler(?Error $error, ?callable $next): ?array
    {
        if ($error === null) {
            return $next(null);
        }

        $previous = $error->getPrevious();

        if ($previous instanceof ValidationException) {
            return [
                'message' => 'Validation failed',
                'validation' => $previous->errors(),
                'extensions' => [
                    'category' => 'validation',
                ],
            ];
        }

        return $next($error);
    }
}
```

### Validation Error Response

```graphql
mutation CreateUser($input: CreateUserInput!) {
  createUser(input: $input) {
    id
    name
  }
}
```

Error response:
```json
{
  "errors": [
    {
      "message": "Validation failed",
      "extensions": {
        "validation": {
          "email": ["The email field is required."],
          "password": ["The password must be at least 8 characters."]
        }
      }
    }
  ]
}
```

## Performance Optimization

### Query Complexity

```php
// app/GraphQL/Complexity/SearchComplexity.php
namespace App\GraphQL\Complexity;

final class SearchComplexity
{
    public function __invoke(int $childrenComplexity, array $args): int
    {
        $complexity = $args['first'] ?? 10;

        // Multiply by factor for expensive operations
        if ($args['includeRelations'] ?? false) {
            $complexity *= 3;
        }

        return $complexity + $childrenComplexity;
    }
}
```

### Depth Limiting

```php
// config/lighthouse.php
'security' => [
    'query_max_complexity' => 1000,
    'query_max_depth' => 10,
    'disable_introspection' => env('LIGHTHOUSE_DISABLE_INTROSPECTION', false),
],
```

### Query Logging

```php
// app/Providers/GraphQLServiceProvider.php
namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Nuwave\Lighthouse\LighthouseServiceProvider;

class GraphQLServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        if (config('app.debug')) {
            \GraphQL::debug(); // Enable query logging
        }
    }
}
```
