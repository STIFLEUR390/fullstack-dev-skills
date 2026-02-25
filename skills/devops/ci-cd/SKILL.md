---
name: ci-cd
description: This skill should be used when the user asks to "create GitHub Actions workflow", "setup CI/CD", "automate tests", "deploy to production", "configure GitHub Actions", "create workflow for Laravel/Nuxt", or needs automated testing/deployment pipelines. Covers GitHub Actions, GitLab CI, workflows for Laravel, Nuxt, Docker, automated testing, deployment strategies, secrets management, and pipeline best practices.
version: 1.0.0
user-invocable: true
category: devops
tags: [ci-cd, github-actions, gitlab-ci, deployment, automation, pipeline, workflows]
related-skills: docker, docker-compose, testing, laravel, nuxt-ui
references: references/overview.md, references/laravel-workflows.md, references/nuxt-workflows.md, references/deployment.md
---

# CI/CD - Continuous Integration & Deployment

Automation des tests, builds et déploiements avec GitHub Actions et GitLab CI.

## Quick Start

Active ce skill pour créer des workflows GitHub Actions qui automatisent :
- Les tests (PHPUnit, Pest, Vitest)
- Le linting (Pint, ESLint, Prettier)
- Le build des assets
- Le déploiement sur VPS/Cloud

## When to Use

- Créer ou modifier des fichiers `.github/workflows/*.yml`
- Configurer GitLab CI (`.gitlab-ci.yml`)
- Automatiser les tests Laravel ou Nuxt
- Déployer automatiquement sur production
- Gérer les secrets dans GitHub/GitLab

## Critical Rules

1. **Toujours utiliser des secrets** pour les données sensibles (API keys, tokens)
2. **Paralleliser les jobs** quand c'est possible (matrix strategy)
3. **Cacher les dépendances** (node_modules, vendor) pour accélérer
4. **Tester en PR** avant de merger (required checks)
5. **Ne jamais déployer automatiquement sur main sans tests passants

## Workflows Laravel

### Workflow Complet

```yaml
name: Laravel CI/CD

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    runs-on: ubuntu-latest

    strategy:
      matrix:
        php-version: ['8.3']
        laravel-version: ['11.*']

    services:
      mysql:
        image: mysql:8.0
        env:
          MYSQL_ROOT_PASSWORD: password
          MYSQL_DATABASE: test_db
        ports:
          - 3306:3306
        options: --health-cmd="mysqladmin ping" --health-interval=10s --health-timeout=5s --health-retries=3

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup PHP
        uses: shivammathur/setup-php@v2
        with:
          php-version: ${{ matrix.php-version }}
          extensions: dom, curl, libxml, mbstring, zip, pcntl, pdo, pdo_mysql, bcmath, soap, intl, gd, exif, iconv
          coverage: xdebug

      - name: Copy .env
        run: cp .env.example .env

      - name: Install Composer dependencies
        run: composer install --prefer-dist --no-progress --no-interaction

      - name: Generate key
        run: php artisan key:generate

      - name: Run migrations
        run: php artisan migrate --force
        env:
          DB_DATABASE: test_db
          DB_USER: root
          DB_PASSWORD: password

      - name: Run Pint
        run: ./vendor/bin/pint --test

      - name: Run PHPStan
        run: ./vendor/bin/phpstan analyse --memory-limit=2G

      - name: Run Tests
        run: php artisan test --coverage

      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          files: ./coverage.xml
```

## Workflows Nuxt

### Workflow Nuxt 4

```yaml
name: Nuxt CI/CD

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  lint-and-test:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'pnpm'

      - name: Install pnpm
        uses: pnpm/action-setup@v2
        with:
          version: 8

      - name: Install dependencies
        run: pnpm install --frozen-lockfile

      - name: Type check
        run: pnpm nuxi typecheck

      - name: Lint
        run: pnpm lint

      - name: Test
        run: pnpm test

  build:
    needs: lint-and-test
    runs-on: ubuntu-latest
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'pnpm'

      - name: Install pnpm
        uses: pnpm/action-setup@v2

      - name: Install dependencies
        run: pnpm install --frozen-lockfile

      - name: Build
        run: pnpm build
        env:
          NUXT_PUBLIC_API_URL: ${{ secrets.NUXT_PUBLIC_API_URL }}

      - name: Upload build artifacts
        uses: actions/upload-artifact@v3
        with:
          name: dist
          path: .output/public
```

## Déploiement

### Deploy sur VPS (SSH)

```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Deploy to VPS
        uses: appleboy/ssh-action@v1.0.0
        with:
          host: ${{ secrets.VPS_HOST }}
          username: ${{ secrets.VPS_USER }}
          key: ${{ secrets.VPS_SSH_KEY }}
          script: |
            cd /var/www/app
            git pull origin main
            composer install --no-dev --optimize-autoloader
            php artisan migrate --force
            php artisan config:cache
            php artisan route:cache
            php artisan view:cache
            sudo systemctl reload php8.3-fpm
            sudo systemctl reload nginx
```

### Deploy Docker (Docker Compose)

```yaml
name: Deploy Docker

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Deploy to VPS
        uses: appleboy/ssh-action@v1.0.0
        with:
          host: ${{ secrets.VPS_HOST }}
          username: ${{ secrets.VPS_USER }}
          key: ${{ secrets.VPS_SSH_KEY }}
          script: |
            cd /var/www/app
            docker-compose pull
            docker-compose up -d --build
            docker image prune -f
```

## Secrets Management

### Définir des Secrets dans GitHub

```bash
# Via CLI
gh secret set VPS_HOST --body "your-vps-ip"
gh secret set VPS_USER --body "ubuntu"
gh secret set VPS_SSH_KEY < ~/.ssh/id_rsa

# Via GitHub UI
# Settings → Secrets and variables → Actions → New repository secret
```

### Secrets Courants

| Secret | Description |
|--------|-------------|
| `VPS_HOST` | IP du serveur |
| `VPS_USER` | Utilisateur SSH |
| `VPS_SSH_KEY` | Clé privée SSH |
| `DB_PASSWORD` | Mot de passe BDD |
| `API_TOKEN` | Token API externe |
| `NUXT_PUBLIC_API_URL` | URL API pour Nuxt |

## Patterns Avancés

### Matrix Strategy (Tests Multi-Versions)

```yaml
test:
  runs-on: ubuntu-latest
  strategy:
    matrix:
      php: ['8.2', '8.3']
      laravel: ['10.*', '11.*']
      database: [mysql, postgresql]
      os: [ubuntu-latest, windows-latest]

  steps:
    # ... steps
```

### Cache Dependencies

```yaml
- name: Cache Composer
  uses: actions/cache@v3
  with:
    path: vendor
    key: ${{ runner.os }}-composer-${{ hashFiles('**/composer.lock') }}

- name: Cache Node
  uses: actions/cache@v3
  with:
    path: node_modules
    key: ${{ runner.os }}-node-${{ hashFiles('**/pnpm-lock.yaml') }}
```

### Parallel Jobs

```yaml
jobs:
  php-tests:
    runs-on: ubuntu-latest
    # ...

  js-tests:
    runs-on: ubuntu-latest
    # ...

  deploy:
    needs: [php-tests, js-tests]
    runs-on: ubuntu-latest
    # ...
```

## Branch Protection

### Configurer la Protection

```bash
# Via CLI
gh api repos/:owner/:repo/branches/main/protection \
  --method PUT \
  -f required_status_checks='{"strict":true,"contexts":["ci/ci.yml"]}' \
  -f enforce_admins=true \
  -f required_pull_request_reviews='{"required_approving_review_count":1}' \
  -f restrictions=null
```

### Règles Recommandées

- ✅ Require pull request before merging
- ✅ Require status checks to pass before merging
- ✅ Require branches to be up to date before merging
- ❌ Do not allow bypassing the above settings

## Référence

| Concept | Référence |
|---------|-----------|
| Laravel Workflows | [laravel-workflows.md](references/laravel-workflows.md) |
| Nuxt Workflows | [nuxt-workflows.md](references/nuxt-workflows.md) |
| Deployment Strategies | [deployment.md](references/deployment.md) |
| GitLab CI | [gitlab-ci.md](references/gitlab-ci.md) |
