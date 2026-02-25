# GraphQL Best Practices

Comprehensive guide to GraphQL API design, covering naming conventions, error handling, performance patterns, and security practices.

## Naming Conventions

### Types and Fields

Follow a consistent naming convention throughout your schema:

```graphql
# Types use PascalCase
type User {
  # Fields use camelCase
  id: ID!
  firstName: String!
  lastName: String!
  emailAddress: String!  # Be descriptive, avoid abbreviations
}

# Relationships are singular nouns (not "userId")
type Post {
  author: User!  # Not "user" or "userId"
  comments: [Comment!]!
}

# Boolean fields prefix with "is", "has", "should", "can"
type User {
  isActive: Boolean!
  hasVerifiedEmail: Boolean!
  canPost: Boolean!
}
```

### Queries vs Mutations

```graphql
# Queries: nouns, describe what data is returned
type Query {
  user: User
  users: [User!]!
  posts: [Post!]!
  searchResults: SearchResult!
}

# Mutations: verb + noun, describe action performed
type Mutation {
  createUser: User!
  updateUser: User!
  deleteUser: User!
  publishPost: Post!
  unpublishPost: Post!
}
```

### Arguments

```graphql
# Use descriptive argument names
type Query {
  # Good: descriptive
  postsAfterDate(after: DateTime!): [Post!]!

  # Bad: unclear what "date" means
  postsByDate(date: DateTime!): [Post!]!
}

# For mutations, use "input" suffix for complex inputs
type Mutation {
  createUser(input: CreateUserInput!): User!
}
```

### Enums

```graphql
# Use PascalCase, descriptive names
enum PostStatus {
  DRAFT
  PUBLISHED
  ARCHIVED
  UNDER_REVIEW  # Use underscores for multi-word
}

# Avoid
enum Status {
  draft  # Inconsistent capitalization
  Published
}
```

## Schema Design

### Prefer Specific Types Over Generic Strings

```graphql
# Bad: generic strings
type User {
  role: String!
  status: String!
}

# Good: enums
type User {
  role: UserRole!
  status: UserStatus!
}

enum UserRole {
  ADMIN
  EDITOR
  VIEWER
}

enum UserStatus {
  ACTIVE
  INACTIVE
  SUSPENDED
}
```

### Use Non-Null Appropriately

```graphql
# Non-null for required fields
type User {
  id: ID!  # Always present
  name: String!  # Always present
  email: String!  # Always present
}

# Nullable for optional fields
type User {
  bio: String  # May not exist
  avatar: String  # May not exist
  phone: String  # May not exist
}
```

### Avoid Deep Nesting

```graphql
# Bad: deeply nested
type Query {
  users {
    posts {
      comments {
        author {
          posts {
            comments {
              # Too deep!
            }
          }
        }
      }
    }
  }
}

# Good: limit depth or use connections
type Query {
  users(first: Int = 20): UserConnection! @paginate(type: CONNECTION)
}

type UserConnection {
  edges: [UserEdge!]!
  pageInfo: PageInfo!
}

type PageInfo {
  hasNextPage: Boolean!
  hasPreviousPage: Boolean!
  startCursor: String
  endCursor: String
}
```

### Use Input Types for Mutations

```graphql
# Bad: many individual arguments
type Mutation {
  createUser(
    firstName: String!
    lastName: String!
    email: String!
    password: String!
    bio: String
    avatar: String
  ): User!
}

# Good: input type
type Mutation {
  createUser(input: CreateUserInput!): User!
}

input CreateUserInput {
  firstName: String!
  lastName: String!
  email: String!
  password: String!
  profile: UserProfileInput
}

input UserProfileInput {
  bio: String
  avatar: String
}
```

### Define Return Types for Mutations

```graphql
# Bad: always return the model
type Mutation {
  deleteUser(id: ID!): User!  # What if user doesn't exist?
}

# Good: define result types
type Mutation {
  deleteUser(id: ID!): DeleteUserResult!
}

union DeleteUserResult = User | NotFoundError | AuthorizationError

# Or use payload pattern
type DeleteUserPayload {
  success: Boolean!
  user: User
  errors: [Error!]!
}

type Mutation {
  deleteUser(id: ID!): DeleteUserPayload!
}
```

## Error Handling

### Use Descriptive Error Messages

```php
// Bad: generic error
throw new Error('Failed');

// Good: specific error
throw new Error(
    'Failed to create user: email already exists',
    null,
    null,
    ['code' => 'EMAIL_EXISTS', 'field' => 'email']
);
```

### Validation Errors

```graphql
mutation CreateUser($input: CreateUserInput!) {
  createUser(input: $input) {
    user {
      id
      name
    }
    errors {
      field
      message
    }
  }
}
```

Response structure:
```json
{
  "errors": [
    {
      "message": "Validation failed",
      "extensions": {
        "validation": {
          "email": ["The email must be a valid email address."],
          "password": ["The password must be at least 8 characters."]
        }
      }
    }
  ]
}
```

### Error Types

```php
// Define custom error types
class ValidationError extends \Exception
{
    public function __construct(
        public readonly array $errors,
    ) {
        parent::__construct('Validation failed');
    }
}

// In your resolver
try {
    $validated = $this->validator->validate($input);
} catch (ValidationException $e) {
    throw new ValidationError($e->errors());
}
```

## Performance

### Avoid Overfetching

Let clients specify fields, don't always return everything:

```graphql
query GetUser {
  user(id: "123") {
    id
    name  # Client chooses fields
  }
}
```

### Use Data Loaders

Always batch load relationships:

```graphql
type Post {
  author: User! @belongsTo @lazy
  comments: [Comment!]! @hasMany @lazy
}
```

### Implement Pagination

For any list that could grow large:

```graphql
type Query {
  users(first: Int = 20, after: String): UserConnection!
    @paginate(type: CONNECTION)
}
```

### Set Query Limits

```php
// config/lighthouse.php
'security' => [
    'query_max_complexity' => 1000,
    'query_max_depth' => 10,
],
```

### Use Complexity Analysis

```graphql
type Query {
  search(
    term: String!
    first: Int = 10
    includeFullText: Boolean = false
  ): SearchResult! @complexity(resolver: "App\\GraphQL\\Complexity@search")
}
```

## Security

### Authentication

```graphql
type Mutation {
  createUser(input: CreateUserInput!): User!
    @create
    @guard(with: ["api"])

  deletePost(id: ID!): Post!
    @delete
    @guard(with: ["api"])
    @can(ability: "delete", find: "id")
}
```

### Rate Limiting

```php
// app/Providers/GraphQLServiceProvider.php
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Support\Facades\RateLimiter;

RateLimiter::for('graphql', function (Request $request) {
    return Limit::perMinute(60)->by($request->user()?->id ?: $request->ip());
});
```

### Disable Introspection in Production

```php
// config/lighthouse.php
'security' => [
    'disable_introspection' => env('LIGHTHOUSE_DISABLE_INTROSPECTION', false),
],
```

### Input Validation

Always validate inputs:

```graphql
type Mutation {
  createUser(
    name: String! @rules(apply: ["required", "min:3", "max:255"])
    email: String! @rules(apply: ["email", "unique:users,email"])
    password: String! @rules(apply: ["min:8", "confirmed"])
  ): User! @create
}
```

### Sanitize HTML Content

```php
// In your mutation resolver
public function __invoke($_, array $args)
{
    $args['content'] = strip_tags($args['content'], '<p><a><strong><em>');
    return Post::create($args);
}
```

## Documentation

### Document Types

```graphql
"""
A user of the application

Users can create posts and comments.
"""
type User {
  """
  Unique identifier for the user
  """
  id: ID!

  """
  The user's display name
  """
  name: String!
}
```

### Document Complex Fields

```graphql
type Post {
  """
  Calculated score based on views, likes, and comments.

  Score = (views * 1) + (likes * 5) + (comments * 10)
  """
  score: Float! @method(name: "calculateScore")
}
```

### Document Deprecated Fields

```graphql
type User {
  """
  @deprecated(reason: "Use `emailAddress` instead. Will be removed in v2.0")
  """
  email: String!

  emailAddress: String!
}
```

## Testing

### Query Tests

```php
// tests/GraphQL/UserTest.php
use App\Models\User;
use Tests\TestCase;

class UserTest extends TestCase
{
    public function test_can_get_user(): void
    {
        $user = User::factory()->create();

        $this->graphQL(/** @lang GraphQL */ '
            query GetUser($id: ID!) {
                user(id: $id) {
                    id
                    name
                    email
                }
            }
        ', [
            'id' => $user->id,
        ])->assertJson([
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                ],
            ],
        ]);
    }

    public function test_returns_validation_errors(): void
    {
        $this->graphQL(/** @lang GraphQL */ '
            mutation CreateUser($input: CreateUserInput!) {
                createUser(input: $input) {
                    id
                    name
                    errors {
                        field
                        message
                    }
                }
            }
        ', [
            'input' => [
                'name' => 'A',  // Too short
                'email' => 'invalid-email',
            ],
        ])->assertJsonStructure([
            'errors' => [
                ['extensions' => ['validation']],
            ],
        ]);
    }
}
```

### Subscription Tests

```php
// tests/GraphQL/SubscriptionTest.php
use Illuminate\Support\Facades\Bus;
use Nuwave\Lighthouse\Subscriptions\Subscriber;

class PostCreatedSubscriptionTest extends TestCase
{
    public function test_authorizes_admin_users(): void
    {
        $user = User::factory()->admin()->make();

        $subscription = new Subscriber([], $user);

        $this->assertTrue(
            (new PostCreatedSubscription())->authorize($subscription, request())
        );
    }

    public function test_filters_published_posts(): void
    {
        $subscription = new PostCreatedSubscription();
        $subscriber = new Subscriber([], auth()->user());

        $publishedPost = Post::factory()->published()->make();
        $draftPost = Post::factory()->draft()->make();

        $this->assertTrue(
            $subscription->filter($subscriber, $publishedPost)
        );

        $this->assertFalse(
            $subscription->filter($subscriber, $draftPost)
        );
    }
}
```

## API Versioning

### URL Versioning

```php
// routes/web.php
Route::group(['prefix' => 'v1'], function () {
    Route::post('graphql', [\Nuwave\Lighthouse\GraphQLController::class, 'query']);
});

Route::group(['prefix' => 'v2'], function () {
    Route::post('graphql', [\App\Http\Controllers\V2\GraphQLController::class, 'query']);
});
```

### Schema Versioning

```graphql
# graphql/v1/schema.graphql
type User {
  id: ID!
  name: String!
  email: String!
}

# graphql/v2/schema.graphql
type User {
  id: ID!
  firstName: String!  # Breaking change: new field structure
  lastName: String!
  emailAddress: String!
  profile: UserProfile  # New: nested profile
}
```

## Monitoring

### Query Logging

```php
// app/Providers/AppServiceProvider.php
use Nuwave\Lighthouse\LighthouseServiceProvider;

public function boot(): void
{
    if (config('app.debug')) {
        \GraphQL::debug();
    }
}
```

### Track Query Complexity

```php
// In your resolver
public function __invoke($_, array $args, $context, $info)
{
    $complexity = $info->field->complexityFn($args);

    if ($complexity > 100) {
        Log::warning('Complex query detected', [
            'complexity' => $complexity,
            'query' => $info->operation->ast->source->body,
        ]);
    }

    // ... resolver logic
}
```

### Track Field Usage

```php
// Track which fields are most used
public function __invoke($_, array $args, $context, $info)
{
    $fieldPath = $info->path;
    Analytics::trackFieldUsage($fieldPath);

    // ... resolver logic
}
```

## Summary Checklist

- [ ] Use consistent naming (PascalCase for types, camelCase for fields)
- [ ] Prefix booleans with is/has/can
- [ ] Use enums instead of generic strings
- [ ] Apply @lazy to all relations
- [ ] Implement pagination for lists
- [ ] Set query complexity and depth limits
- [ ] Validate all inputs
- [ ] Implement authorization (@can, @guard)
- [ ] Document types and fields
- [ ] Write tests for queries and mutations
- [ ] Monitor query performance
- [ ] Use connection types for large lists
