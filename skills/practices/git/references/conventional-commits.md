# Git - Conventional Commits

Spécification pour les messages de commit structurés.

## Format

### Structure

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

### Exemples

```bash
# Simple
feat: add user authentication

# Avec scope
feat(auth): add JWT token support

# Avec body
fix(api): resolve race condition in user creation

The race condition occurred when multiple users were created
simultaneously. Added database unique constraint and proper
error handling.

Closes #123

# Breaking change
feat!: change user ID format from int to UUID

BREAKING CHANGE: user.id is now a UUID instead of integer.
Migrate existing data before upgrading.
```

## Types

| Type | Description | Exemple |
|------|-------------|---------|
| `feat` | Nouvelle fonctionnalité | `feat: add dark mode` |
| `fix` | Correction de bug | `fix: resolve memory leak` |
| `docs` | Documentation seulement | `docs: update README` |
| `style` | Style (formatting, etc.) | `style: format code with prettier` |
| `refactor` | Refactoring | `refactor: extract user service` |
| `perf` | Amélioration performance | `perf: cache database queries` |
| `test` | Ajout/modification tests | `test: add unit tests for user` |
| `build` | Build system | `build: update webpack config` |
| `ci` | CI/CD | `ci: add github actions workflow` |
| `chore` | Tâches diverses | `chore: update dependencies` |
| `revert` | Revert d'un commit | `revert: feat: add dark mode` |

## Scope

Le scope indique la partie du code affectée.

### Scopes Courants

```bash
# Par module/feature
feat(auth): add OAuth2 support
fix(database): resolve connection timeout
docs(api): update authentication endpoint

# Par couche
feat(controller): add user creation endpoint
fix(middleware): resolve CORS issue
refactor(model): extract user validation

# Par composant (frontend)
feat(button): add loading state
fix(modal): resolve overlay issue
style(form): improve input styling
```

## Description

### Règles

```bash
# ✅ Bon
feat: add user authentication
fix(api): resolve timeout in user creation
docs(readme): update installation instructions

# ❌ Mauvais
feat: Add User Authentication  # Pas de majuscule
fix: bug                       # Trop vague
feat: added user auth          # Participe passé
style: changed color            # Pas d'info
```

### Règles à respecter

1. **Minuscule** - Commencer par une minuscule
2. **Impératif** - Utiliser le présent, pas le participe passé
3. **Pas de point final** - Ne pas terminer par un point
4. **Concis** - Maximum 50-72 caractères

## Body

Le corps donne plus de contexte sur le changement.

```bash
feat(api): add user pagination

Implemented cursor-based pagination for the user list endpoint.
This approach is more efficient than offset-based pagination
for large datasets.

- Added `after` and `before` parameters
- Return `pageInfo` with hasNextPage and hasPreviousPage
- Default limit of 20 users per page

Closes #156
```

### Règles du corps

1. **Qu'est-ce et pourquoi** - Expliquer quoi et pourquoi, pas comment
2. **72 caractères par ligne** - Pour lisibilité
3. **Utiliser la voix active** - "Added" pas "Was added"
4. **Liste des changements** - Utiliser des puces

## Footer

### Références aux issues

```bash
# Fermer automatiquement l'issue
feat: add user profile

Closes #123
Fixes #456
Resolves #789

# Seulement référencer (ne pas fermer)
feat: add user profile

References #123
Related to #456
```

### Breaking Changes

```bash
# Format spécial
feat!: change API authentication

BREAKING CHANGE: The API now uses Bearer tokens instead of
API keys. All clients must be updated before deploying.

# Ou avec type
feat(api)!: remove deprecated endpoint

BREAKING CHANGE: Endpoint /api/v1/users has been removed.
Use /api/v2/users instead.
```

## Exemples Complets

### Feature Standard

```bash
feat(auth): add OAuth2 authentication

Implemented OAuth2 authentication with support for
Google and GitHub providers.

Users can now link multiple OAuth accounts to
their profile for flexible authentication.

Closes #234
```

### Bug Fix

```bash
fix: resolve session expiration issue

The session was expiring too early due to incorrect
timezone handling in the middleware.

Fixed by storing expiry time as UTC instead of
local time.

Fixes #567
```

### Breaking Change

```bash
feat(database)!: migrate from MySQL to PostgreSQL

BREAKING CHANGE: The application now uses PostgreSQL
instead of MySQL. This change requires:

1. Migration of existing data
2. Update of database configuration
3. Deployment of new migrations

See migration guide at /docs/migration-guide.md
```

### Documentation

```bash
docs(readme): update installation instructions

Added step-by-step installation guide for
Windows, macOS, and Linux.

Also added troubleshooting section for
common installation issues.
```

### Refactoring

```bash
refactor(auth): extract validation logic

Extracted user validation logic into a separate
ValidationService class for better reusability
and testability.

This change does not affect functionality but
improves code organization.
```

## Automatisation

### Commitlint

```bash
# Installer commitlint
npm install -g @commitlint/cli @commitlint/config-conventional

# Configurer
echo "export default { extends: ['@commitlint/config-conventional'] };" > commitlint.config.js

# Utiliser avec Husky
npm install --save-dev husky
npx husky-init
echo "npx --no -- commitlint --edit \$1" > .husky/commit-msg
chmod +x .husky/commit-msg
```

### Git Hooks

```bash
# .git/hooks/commit-msg
#!/bin/bash
# Vérifier le format du commit

commit_regex='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\(.+\))?: .{1,50}'

if ! grep -qE "$commit_regex" "$1"; then
    echo "Invalid commit message format"
    echo "Expected: <type>[optional scope]: <description>"
    exit 1
fi
```

### VS Code Extension

Installer l'extension "Commit Message Editor" ou "Conventional Commits" pour aider à écrire des messages conformes.

## Alias Git

```bash
# Aliases pour les types
git config --global alias.commit-fmt "!f() { git commit -m \"feat: $1\"; }; f"
git config --global alias.commit-fix "!f() { git commit -m \"fix: $1\"; }; f"
git config --global alias.commit-docs "!f() { git commit -m \"docs: $1\"; }; f"

# Utilisation
git commit-fmt "add user authentication"
git commit-fix "resolve timeout issue"
git commit-docs "update API documentation"
```

## Checklist

- [ ] Type valide (feat, fix, docs, etc.)
- [ ] Description commence par minuscule
- [ ] Description est à l'impératif présent
- [ ] Pas de point final à la description
- [ ] Body explique le pourquoi
- [ ] Breaking changes documentés
- [ ] Issues référencées si applicable
