# GraphQL Overview

GraphQL is a query language for APIs that enables clients to request exactly the data they need, making it more efficient than traditional REST endpoints.

## Core Concepts

### Operations

GraphQL defines three types of operations:

**1. Queries** - Fetch data (read-only)
```graphql
query GetUser {
  user(id: "123") {
    id
    name
    email
    posts {
      id
      title
    }
  }
}
```

**2. Mutations** - Modify data (create, update, delete)
```graphql
mutation CreateUser {
  createUser(input: { name: "John", email: "john@example.com" }) {
    id
    name
  }
}
```

**3. Subscriptions** - Real-time data updates
```graphql
subscription OnPostCreated {
  postCreated {
    id
    title
    author {
      name
    }
  }
}
```

### Schema Definition Language (SDL)

The schema defines the structure of your API:

```graphql
type User {
  id: ID!
  name: String!
  email: String!
  posts: [Post!]!
}

type Post {
  id: ID!
  title: String!
  content: String!
  author: User!
}

type Query {
  user(id: ID!): User
  users: [User!]!
}

type Mutation {
  createUser(name: String!, email: String!): User!
}

type Subscription {
  postCreated: Post!
}
```

### Type System

| Type | Description | Example |
|------|-------------|---------|
| `Scalar` | Primitive types | `Int`, `Float`, `String`, `Boolean`, `ID` |
| `Object` | Complex types with fields | `User`, `Post` |
| `Interface` | Abstract types with shared fields | `Node` |
| `Union` | Types that can be one of several | ` SearchResult = User \| Post ` |
| `Enum` | Restricted set of values | `enum Status { ACTIVE, INACTIVE }` |
| `Input` | Input objects for mutations | `input CreateUserInput { name: String! }` |

### Arguments and Nullability

```graphql
type Query {
  # Required argument
  user(id: ID!): User

  # Optional argument with default
  posts(limit: Int = 10): [Post!]!

  # Nullable return
  search(term: String): [Post]

  # Non-null list of non-null items
  featuredPosts: [Post!]!
}
```

## GraphQL vs REST

| Feature | GraphQL | REST |
|---------|---------|------|
| Data Fetching | Client specifies fields | Fixed response structure |
| Endpoints | Single endpoint | Multiple endpoints |
| Overfetching | No | Common issue |
| Underfetching | No | Requires multiple requests |
| Caching | Complex (POST-based) | Simple (HTTP cache) |
| Versioning | Schema evolution | URL versioning |

## Laravel Lighthouse

Lighthouse is a GraphQL server for Laravel that integrates with:

- **Eloquent** - Automatic resolvers from models
- **Validation** - Form Request integration
- **Auth** - Built-in authentication directives
- **Pagination** - Paginator and connection types
- **Subscriptions** - Real-time with Pusher/Laravel Echo

### Key Benefits

1. **Schema-first** - Define API structure in SDL
2. **Convention over configuration** - Minimal code for CRUD
3. **Extensible** - Custom resolvers when needed
4. **Type-safe** - Strong typing throughout

## Common Use Cases

### 1. Mobile Applications
- Reduced bandwidth usage
- Single request for multiple data requirements
- Offline-first architecture support

### 2. Complex Relationships
```graphql
query Dashboard {
  me {
    orders(status: "pending") {
      id
      total
      items {
        product { name price }
        quantity
      }
    }
  }
}
```

### 3. Aggregation Services
- Combine data from multiple sources
- Unified schema for microservices
- Flexible data transformation

### 4. Real-time Features
```graphql
subscription MessageAdded($chatId: ID!) {
  messageAdded(chatId: $chatId) {
    id
    content
    sender { name }
    timestamp
  }
}
```

## Performance Considerations

### 1. Query Depth Limit
Prevent deeply nested queries:
```graphql
# Bad: unlimited depth
user { posts { comments { user { posts... } } } }

# Good: limit depth
user @maxDepth(3) { posts { comments { user } } }
```

### 2. Query Complexity
Calculate query cost:
```graphql
type Query {
  posts(first: Int = 10): [Post!]!
    @complexity(resolver: "App\\GraphQL\\Complexity@posts")
}
```

### 3. N+1 Prevention
Use dataloading:
```graphql
type Post {
  author: User! @belongsTo @lazy
}
```

## Security Best Practices

1. **Rate limiting** - Apply per-complexity limits
2. **Query depth limiting** - Prevent abuse
3. **Authorization** - Use `@can` directive
4. **Input validation** - Validate all inputs
5. **Introspection** - Disable in production

```graphql
type Mutation {
  deletePost(id: ID!): Post! @can(ability: "delete", find: "id")
}
```
