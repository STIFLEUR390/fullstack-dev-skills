# GraphQL Schema Definition

Complete guide to defining GraphQL schemas with Laravel Lighthouse, covering types, inputs, enums, unions, and directives.

## Type Definitions

### Object Types

Objects are the core building blocks of a GraphQL schema:

```graphql
type User {
  id: ID!
  name: String!
  email: String!
  age: Int
  balance: Float
  isActive: Boolean!
  createdAt: DateTime! @rename(attribute: "created_at")
  updatedAt: DateTime! @rename(attribute: "updated_at")
}
```

### Scalar Types

Built-in scalars:
- `Int` - Signed 32-bit integer
- `Float` - Signed double-precision floating-point
- `String` - UTF-8 character sequence
- `Boolean` - true or false
- `ID` - Unique identifier, serialized as String

Custom scalars (Lighthouse provides):
```graphql
scalar Date @scalar(class: "Nuwave\\Lighthouse\\Schema\\Types\\Scalars\\Date")
scalar DateTime @scalar(class: "Nuwave\\Lighthouse\\Schema\\Types\\Scalars\\DateTime")

type Post {
  publishedAt: DateTime!
}
```

### Enums

Enumerated types with restricted values:

```graphql
enum PostStatus {
  DRAFT
  PUBLISHED
  ARCHIVED
}

type Post {
  status: PostStatus!
}

type Query {
  posts(status: PostStatus): [Post!]!
}
```

With descriptions:
```graphql
"""
The status of a post
"""
enum PostStatus {
  """
  Post is not yet published
  """
  DRAFT

  """
  Post is visible to public
  """
  PUBLISHED

  """
  Post is archived and not visible
  """
  ARCHIVED
}
```

### Input Types

Input objects for complex mutation arguments:

```graphql
input CreateUserInput {
  name: String!
  email: String! @rules(apply: ["email", "unique:users,email"])
  password: String! @rules(apply: ["min:8"])
  profile: CreateProfileInput
}

input CreateProfileInput {
  bio: String
  avatar: String
  birthdate: Date
}

type Mutation {
  createUser(input: CreateUserInput! @spread): User! @create
}
```

### Lists and Non-Null

```graphql
# List of users (nullable)
users: [User!]

# Non-null list of users
users: [User!]!

# Non-null list of non-null users
users: [User!]!
```

## Type Modifiers

### Rename Attribute

Map GraphQL field to database column:

```graphql
type User {
  id: ID!
  firstName: String! @rename(attribute: "first_name")
  lastName: String! @rename(attribute: "last_name")
  fullName: String! @method(name: "full_name")
}
```

### Hide Sensitive Fields

```graphql
type User {
  id: ID!
  name: String!
  email: String!
  password: String! @hide
  rememberToken: String! @hide
}
```

## Relationships

### One-to-One

```graphql
type User {
  profile: Profile! @hasOne
}

type Profile {
  user: User! @belongsTo
}
```

### One-to-Many

```graphql
type User {
  posts: [Post!]! @hasMany
}

type Post {
  user: User! @belongsTo
}
```

### Many-to-Many

```graphql
type Post {
  tags: [Tag!]! @belongsToMany
  categories: [Category!]! @belongsToMany(
    relation: "categories"
    scopes: ["active"]
  )
}

type Tag {
  posts: [Post!]! @belongsToMany
}
```

### Has Many Through

```graphql
type Mechanic {
  carOwners: [CarOwner!]! @hasManyThrough(
    related: "App\\Models\\CarOwner"
    through: "App\\Models\\Car"
  )
}
```

### Morph One/Many

```graphql
type Post {
  image: Image! @morphOne
  comments: [Comment!]! @morphMany
}

type Image {
  imageable: MorphTo! @morphTo
}
```

### Morph ManyToMany

```graphql
type Post {
  tags: [Tag!]! @morphToMany
}

type Tag {
  posts: [Post!]! @morphedByMany
}
```

## Interfaces

Interfaces define shared fields:

```graphql
interface Node {
  id: ID!
}

type User implements Node {
  id: ID!
  name: String!
}

type Post implements Node {
  id: ID!
  title: String!
}

type Query {
  node(id: ID!): Node @find
}
```

Custom interface resolution:
```graphql
interface Commentable {
  id: ID!
  comments: [Comment!]!
}

type Post implements Commentable {
  id: ID!
  comments: [Comment!]!
}

type Video implements Commentable {
  id: ID!
  comments: [Comment!]!
}
```

## Unions

Unions represent types that can be one of several:

```graphql
union SearchResult = User | Post | Comment

type Query {
  search(term: String!): [SearchResult!]!
}
```

With custom resolver:
```php
// app/GraphQL/Types/SearchResultType.php
namespace App\GraphQL\Types;

use GraphQL\Type\Definition\Type;
use Nuwave\Lighthouse\Schema\TypeRegistry;

class SearchResultType
{
    public function __invoke(TypeRegistry $registry): Type
    {
        return new UnionType([
            'name' => 'SearchResult',
            'types' => function () use ($registry) {
                return [
                    $registry->get('User'),
                    $registry->get('Post'),
                    $registry->get('Comment'),
                ];
            },
            'resolveType' => function ($value) {
                if ($value instanceof \App\Models\User) {
                    return 'User';
                }
                if ($value instanceof \App\Models\Post) {
                    return 'Post';
                }
                if ($value instanceof \App\Models\Comment) {
                    return 'Comment';
                }
                throw new \Exception('Unknown type');
            },
        ]);
    }
}
```

## Directives Reference

### Schema Directives

| Directive | Description |
|-----------|-------------|
| `@deprecated` | Mark field as deprecated |
| `@rename` | Rename database column |
| `@method` | Use model method |
| `@hide` | Exclude from introspection |
| `@guard` | Require authentication |
| `@can` | Authorization check |
| `@complexity` | Query complexity calculation |
| `@lazy` | Batch loading for N+1 prevention |
| `@spread` | Spread input object |
| `@eq` | Where clause equality |
| `@neq` | Where clause not equal |
| `@whereIn` | Where in clause |
| `@where` | Custom where clause |
| `@paginate` | Paginated results |
| `@find` | Find single record |
| `@first` | Get first record |
| `@create` | Create record |
| `@update` | Update record |
| `@delete` | Delete record |
| `@upsert` | Update or insert |

### Full Example Schema

```graphql
# graphql/schema.graphql

"""
A user of the application
"""
type User {
  """
  Unique identifier
  """
  id: ID!

  """
  User's full name
  """
  name: String!

  """
  User's email address
  """
  email: String! @privacy

  """
  User's posts
  """
  posts: [Post!]! @hasMany @lazy

  """
  User's profile
  """
  profile: Profile @hasOne

  """
  Creation timestamp
  """
  createdAt: DateTime! @rename(attribute: "created_at")
}

"""
A blog post
"""
type Post {
  id: ID!
  title: String!
  content: String!
  status: PostStatus!
  author: User! @belongsTo @lazy
  tags: [Tag!]! @belongsToMany
  createdAt: DateTime! @rename(attribute: "created_at")
  updatedAt: DateTime! @rename(attribute: "updated_at")
}

"""
Post status enumeration
"""
enum PostStatus {
  DRAFT
  PUBLISHED
  ARCHIVED
}

"""
Paginated posts
"""
type PostPaginator {
  data: [Post!]!
  paginatorInfo: PaginatorInfo!
}

"""
Query root
"""
type Query {
  """
  Get all users with pagination
  """
  users(
    """
    Number of items per page
    """
    first: Int = 20
  ): UserPaginator! @paginate

  """
  Get a single user by ID
  """
  user(id: ID! @eq): User @find

  """
  Get posts with optional filters
  """
  posts(
    status: PostStatus @where(key: "status")
    first: Int = 20
  ): PostPaginator! @paginate
}

"""
Mutation root
"""
type Mutation {
  """
  Create a new user
  """
  createUser(
    """
    User input data
    """
    input: CreateUserInput! @spread
  ): User! @create

  """
  Update an existing user
  """
  updateUser(
    """
    User ID
    """
    id: ID! @eq
    """
    User input data
    """
    input: UpdateUserInput! @spread
  ): User! @update @can(ability: "update", find: "id")

  """
  Delete a user
  """
  deleteUser(id: ID! @eq): User! @delete @can(ability: "delete", find: "id")
}

"""
User creation input
"""
input CreateUserInput {
  name: String!
  email: String! @rules(apply: ["email", "unique:users,email"])
  password: String! @rules(apply: ["min:8"])
  profileId: ID
}
```
