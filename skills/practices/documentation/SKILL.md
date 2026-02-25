---
name: documentation
description: This skill should be used when the user asks to "write documentation", "create README", "PHPDoc comments", "API documentation", "document code", "inline comments", or works on writing or improving documentation. Covers documentation practices, API docs, PHPDoc, README files, and comment guidelines.
version: 1.0.0
user-invocable: true
category: practices
tags: [documentation, readme, phpdoc, api-docs, comments]
related-skills: laravel, php, api, vue-js
references: references/overview.md, references/phpdoc.md, references/readme.md
license: MIT
---

# Documentation Skill

Guidance for writing effective documentation, from README to code comments to API docs.

## Quick Start

```php
/**
 * Create a new user.
 *
 * @param array<string, mixed> $data User data
 * @return User The created user
 * @throws ValidationException If validation fails
 */
public function create(array $data): User
{
    return User::query()->create($data);
}
```

```markdown
# README Template

## Project Name
Brief description of what this project does.

## Installation
```bash
composer install
cp .env.example .env
php artisan key:generate
```

## Usage
[How to use the project]
```

## When to Use

Activate this skill when:
- Writing or updating README files
- Adding PHPDoc or JSDoc comments
- Creating API documentation
- Documenting complex code logic
- User mentions "docs", "documentation", "README"

## Critical Rules

1. **Document WHY, not WHAT** - Code shows what it does, explain why
2. **Keep comments current** - Outdated comments are worse than no comments
3. **Self-documenting code** - Good names are better than comments
4. **Document APIs** - Public APIs always need documentation
5. **README first** - Every project needs a clear README

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Documentation principles |
| **PHPDoc** | [phpdoc.md](references/phpdoc.md) | PHP documentation format |
| **README** | [readme.md](references/readme.md) | README structure |

## Quick Reference

### PHPDoc Format

```php
/**
 * Class level documentation
 *
 * Short description of the class.
 *
 * Longer description can span multiple lines
 * and provide more context about the class.
 *
 * @package App\Services
 * @author Your Name
 */
class UserService
{
    /**
     * Create a new user.
     *
     * Creates a user with the provided data after validation.
     * Sends a welcome email upon successful creation.
     *
     * @param array<string, mixed> $data User data including:
     *   - name: string (required)
     *   - email: string (required, unique)
     *   - password: string (required, min 8 chars)
     *
     * @return User The newly created user instance
     *
     * @throws ValidationException If data validation fails
     * @throws \RuntimeException If email cannot be sent
     *
     * @example
     * ```php
     * $user = $service->create([
     *     'name' => 'John Doe',
     *     'email' => 'john@example.com',
     *     'password' => 'secret123',
     * ]);
     * ```
     */
    public function create(array $data): User
    {
        // Implementation
    }

    /**
     * Get user by email.
     *
     * @param string $email The user's email address
     * @return User|null The user if found, null otherwise
     */
    public function findByEmail(string $email): ?User
    {
        return User::query()->where('email', $email)->first();
    }
}
```

### JSDoc / TSDoc Format

```ts
/**
 * Fetches user data from the API.
 *
 * Makes a GET request to retrieve user information
 * and caches the result for 5 minutes.
 *
 * @param id - The unique identifier of the user
 * @param signal - Optional AbortSignal for cancellation
 * @returns Promise resolving to user data
 * @throws {Error} When the API request fails
 * @example
 * ```ts
 * const user = await fetchUser(123)
 * console.log(user.name)
 * ```
 */
export async function fetchUser(
  id: number,
  signal?: AbortSignal
): Promise<User> {
  const response = await fetch(`/api/users/${id}`, { signal })
  if (!response.ok) throw new Error('Failed to fetch user')
  return response.json()
}

/**
 * User composable options.
 */
export interface UseUserOptions {
  /**
   * Auto-fetch user data on mount.
   * @default true
   */
  autoFetch?: boolean
  /**
   * Callback when user data is loaded.
   */
  onSuccess?: (user: User) => void
  /**
   * Callback when an error occurs.
   */
  onError?: (error: Error) => void
}
```

### README Structure

```markdown
# Project Name

![CI Status](https://img.shields.io/github/actions/workflow/status/user/repo/ci.yml)
![Latest Version](https://img.shields.io/github/v/release/user/repo)
![License](https://img.shields.io/github/license/user/repo)

Brief description of what this project does and who it's for.

## Features

- Feature 1 with brief description
- Feature 2 with brief description
- Feature 3 with brief description

## Requirements

- PHP 8.3+
- Composer
- Node.js 20+
- MySQL 8.0+

## Installation

\`\`\`bash
# Clone repository
git clone https://github.com/user/repo.git
cd repo

# Install PHP dependencies
composer install

# Install Node dependencies
pnpm install

# Setup environment
cp .env.example .env
php artisan key:generate

# Run migrations
php artisan migrate
php artisan db:seed

\`\`\`

## Usage

\`\`\`php
use App\Services\UserService;

$user = (new UserService())->create([
    'name' => 'John Doe',
    'email' => 'john@example.com',
]);
\`\`\`

## Configuration

Configuration options and environment variables.

| Variable | Description | Default |
|----------|-------------|---------|
| `APP_ENV` | Application environment | `production` |
| `APP_DEBUG` | Enable debug mode | `false` |

## Testing

\`\`\`bash
# Run tests
pnpm pest

# With coverage
pnpm pest --coverage
\`\`\`

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
```

### API Documentation (OpenAPI/Swagger)

```yaml
# openapi.yaml
openapi: 3.0.0
info:
  title: User API
  version: 1.0.0
  description: API for managing users

paths:
  /users:
    get:
      summary: List all users
      tags: [Users]
      parameters:
        - name: page
          in: query
          schema:
            type: integer
            default: 1
        - name: per_page
          in: query
          schema:
            type: integer
            default: 15
            maximum: 100
      responses:
        '200':
          description: Successful response
          content:
            application/json:
              schema:
                type: object
                properties:
                  data:
                    type: array
                    items:
                      $ref: '#/components/schemas/User'
    post:
      summary: Create a new user
      tags: [Users]
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/CreateUserRequest'
      responses:
        '201':
          description: User created successfully
        '422':
          description: Validation error

components:
  schemas:
    User:
      type: object
      properties:
        id:
          type: integer
          example: 1
        name:
          type: string
          example: John Doe
        email:
          type: string
          format: email
          example: john@example.com
```

### Inline Comment Guidelines

```php
// ❌ Bad: Restating the obvious
// Increment the counter
$count++;

// ✅ Good: Explaining why
// Reset counter daily at midnight for statistics
$count++;

// ❌ Bad: Commenting bad code instead of fixing
// Check if user is admin or moderator
if ($user->role_id === 1 || $user->role_id === 2) {

// ✅ Good: Self-documenting code
if ($user->can('manage-posts')) {

// ✅ Good: Explaining complex logic
// Calculate compound interest using the formula:
// A = P(1 + r/n)^(nt)
// Where P=principal, r=rate, n=compounding frequency, t=time
$amount = $principal * pow(1 + $rate / $compoundFrequency, $compoundFrequency * $time);

// ✅ Good: Documenting workarounds
// TODO: Remove this workaround when Stripe API supports batch refunds
// See: https://github.com/stripe/stripe-php/issues/1234
foreach ($refunds as $refund) {
    $refund->process();
}

// ✅ Good: Warning for future developers
// WARNING: Changing this order will break the legacy API integration
// Order must match the XML schema definition
$fields = ['name', 'email', 'phone'];
```

## Related Skills

- **laravel**: Laravel framework patterns
- **php**: PHP language features
- **api**: API design and documentation
- **vue-js**: Vue component documentation
