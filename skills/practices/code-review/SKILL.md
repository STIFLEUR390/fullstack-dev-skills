---
name: code-review
description: This skill should be used when the user asks to "review code", "do a code review", "check pull request", "code review checklist", "review best practices", or works on reviewing PRs and providing feedback. Covers code review patterns, what to check, feedback guidelines, and review checklists.
version: 1.0.0
user-invocable: true
category: practices
tags: [code-review, pull-request, feedback, quality, best-practices]
related-skills: git, laravel, vue-js, testing
references: references/overview.md, references/checklist.md, references/feedback.md
license: MIT
---

# Code Review Skill

Guidance for effective code reviews, constructive feedback, and maintaining code quality.

## Quick Start

```markdown
## Code Review Checklist

### Functionality
- [ ] Does the code implement the requirements?
- [ ] Are edge cases handled?
- [ ] Is error handling appropriate?

### Code Quality
- [ ] Is the code readable and understandable?
- [ ] Are variable/function names descriptive?
- [ ] Is there unnecessary complexity?

### Testing
- [ ] Are tests included and passing?
- [ ] Do tests cover edge cases?
- [ ] Are tests meaningful, not just coverage?
```

## When to Use

Activate this skill when:
- Reviewing a pull request
- Providing code feedback
- Creating code review guidelines
- Setting up review processes
- User mentions "review", "PR", "feedback"

## Critical Rules

1. **Be constructive** - Feedback should be helpful, not critical
2. **Explain why** - Don't just point out problems, explain the reasoning
3. **Praise good code** - Acknowledge well-written solutions
4. **Keep reviews small** - Large PRs are hard to review effectively
5. **Focus on the code** - Critique the code, not the person

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Code review fundamentals |
| **Checklist** | [checklist.md](references/checklist.md) | What to check in reviews |
| **Feedback** | [feedback.md](references/feedback.md) | How to give feedback |

## Quick Reference

### Review Checklist

```markdown
## Functionality
- [ ] Implements the requirements correctly
- [ ] Handles edge cases and error conditions
- [ ] No obvious bugs or logic errors
- [ ] User inputs are validated
- [ ] No performance issues

## Code Quality
- [ ] Code is readable and self-documenting
- [ ] Variable and function names are descriptive
- [ ] No code duplication (DRY principle)
- [ ] Functions/classes have single responsibility
- [ ] Appropriate use of comments (only for WHY, not WHAT)

## Architecture & Design
- [ ] Follows project architecture patterns
- [ ] Proper separation of concerns
- [ ] No tight coupling between components
- [ ] Appropriate data structures and algorithms
- [ ] Scalable and maintainable design

## Testing
- [ ] Tests are included and passing
- [ ] Tests cover happy path and edge cases
- [ ] Tests are meaningful and readable
- [ ] No hardcoded test data
- [ ] Integration tests where appropriate

## Security
- [ ] No security vulnerabilities (XSS, SQLi, etc.)
- [ ] Proper authentication/authorization
- [ ] Input validation and sanitization
- [ ] Sensitive data is protected
- [ ] No hardcoded credentials

## Documentation
- [ ] Code is self-documenting where possible
- [ ] Complex logic has comments
- [ ] Public APIs are documented
- [ ] README/examples updated if needed
- [ ] Changelog updated

## Style & Consistency
- [ ] Follows project coding standards
- [ ] Consistent naming conventions
- [ ] Proper formatting and indentation
- [ ] No commented-out code
- [ ] No console.log or debug statements
```

### Review Feedback Examples

```markdown
## Good Feedback Examples

### Positive
- "Great use of the Action pattern here, keeps the controller clean!"
- "Love the test coverage, especially the edge case for empty input."
- "This is much cleaner than the previous approach, nice refactor!"

### Constructive
- "Consider renaming `$data` to `$userData` for clarity."
- "This query might be slow with large datasets. Could we add an index or use eager loading?"
- "I think we should validate the input before processing. What do you think about using a Form Request?"

### Explanatory
- "I suggested using `str()` helper instead of `substr()` because it handles multibyte characters correctly."
- "Let's use `toCollection()` here instead of `collect()` to avoid creating a collection twice."

### Requesting Changes
- "This needs a bit more refactoring before merging. The method is doing too many things."
- "We need more test coverage before this can be merged, especially for the error cases."

## Bad Feedback Examples

- "This is wrong." (unhelpful, no explanation)
- "Rewrite this." (too vague)
- "I don't like it." (subjective, no reasoning)
```

### Code Review Process

```bash
# 1. Prepare
# Set up local environment
git checkout feature-branch
pnpm install
cp .env.example .env

# 2. Review locally
# Run tests
pnpm test
# Run linter
pnpm lint
# Check functionality manually

# 3. Review the PR
# Look at the diff as a whole first
# Then go file by file
# Leave comments and suggestions

# 4. Approve or request changes
# If changes requested, follow up after fixes
```

### Common Issues to Catch

```php
// Laravel-specific issues

// ❌ Mass assignment vulnerability
$user->create($request->all()); // DANGEROUS
// ✅ Use only or validated data
$user->create($request->validated());
$user->create($request->only(['name', 'email']));

// ❌ N+1 query problem
$posts = Post::all();
foreach ($posts as $post) {
    echo $post->user->name; // Query for each post!
}
// ✅ Eager load
$posts = Post::with('user')->get();

// ❌ Fat controller
public function store(Request $request)
{
    // 100 lines of business logic
}
// ✅ Delegate to Action
public function store(CreateUserRequest $request, CreateUserAction $action)
{
    $user = $action->execute($request->validated());
    return new UserResource($user);
}

// ❌ Direct model return in API
public function show(User $user)
{
    return $user; // Exposes all fields!
}
// ✅ Use API Resource
public function show(User $user)
{
    return new UserResource($user);
}
```

```typescript
// Vue-specific issues

// ❌ Mutating props directly
const props = defineProps<{ count: number }>()
props.count++ // ERROR

// ❌ Forgetting .value
const count = ref(0)
console.log(count) // Wrong: returns ref object
// ✅
console.log(count.value) // Correct

// ❌ Watch side effects
watch(count, (newVal) => {
    count.value++ // Infinite loop!
})

// ❌ Poor reactive structure
const state = reactive({
  user: null as User | null,
  posts: [] as Post[],
  loading: false,
  // 20 more properties...
})
// ✅ Split into focused refs
const user = ref<User | null>(null)
const posts = ref<Post[]>([])
const isLoading = ref(false)
```

### Review Templates

```markdown
## PR Review Template

### Summary
[Brief summary of what this PR does]

### What I liked
- [Specific examples of good code]

### Issues to address
- [ ] [Issue 1 with explanation]
- [ ] [Issue 2 with explanation]

### Suggestions (optional)
- [Optional improvements]

### Overall
- [ ] Approve
- [ ] Request changes
- [ ] Needs more review
```

## Related Skills

- **git**: Git workflows and branching
- **laravel**: Laravel best practices
- **vue-js**: Vue best practices
- **testing**: Test quality assessment
