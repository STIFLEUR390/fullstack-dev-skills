# CI/CD Overview

Concepts fondamentaux du Continuous Integration et Continuous Deployment.

## Principes CI/CD

### Continuous Integration (CI)

Automatiser l'intégration des changements de code :

1. **Tests automatiques** à chaque push/PR
2. **Linting** pour maintenir la qualité
3. **Build** pour vérifier la compilation
4. **Feedback rapide** aux développeurs

### Continuous Deployment (CD)

Automatiser le déploiement en production :

1. **Déploiement automatique** après validation
2. **Zero downtime** pendant le déploiement
3. **Rollback automatique** en cas d'erreur
4. **Monitoring** post-déploiement

## GitHub Actions vs GitLab CI

| Feature | GitHub Actions | GitLab CI |
|---------|----------------|-----------|
| Intégration | Native GitHub | Native GitLab |
| Syntaxe | YAML | YAML |
| runners | Ubuntu, Windows, macOS | Ubuntu, Windows, macOS |
| Minutes gratuits | 2000/mois (public) | 400/mois (public) |
| Artifacts | 90 jours | 30 jours |
| Cache | Oui | Oui |
| Matrix | Oui | Oui |
| Secrets | Oui | Oui |

## Structure d'un Workflow

```yaml
name: Workflow Name          # Nom affiché
on:                           # Déclencheurs
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:                         # Jobs à exécuter
  job-name:
    runs-on: ubuntu-latest    # Runner
    steps:                    # Étapes
      - name: Step name
        uses: action@v1       # Action réutilisable
      - name: Run command
        run: echo "Hello"
```

## Déclencheurs (Triggers)

### Push sur branches

```yaml
on:
  push:
    branches:
      - main
      - develop
      - 'feature/**'  # Wildcard
```

### Pull Request

```yaml
on:
  pull_request:
    types: [opened, synchronize, reopened]
    branches: [main]
```

### Manuel (workflow_dispatch)

```yaml
on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Environment'
        required: true
        default: 'staging'
        type: choice
        options:
          - staging
          - production
```

### Schedule (Cron)

```yaml
on:
  schedule:
    - cron: '0 2 * * *'  # Tous les jours à 2h du matin
```

### Events Dépendants

```yaml
on:
  workflow_run:
    workflows: ['Tests']
    types: [completed]
    branches: [main]
```

## Actions Courantes

### Checkout

```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 0  # Historique complet
```

### Setup PHP

```yaml
- uses: shivammathur/setup-php@v2
  with:
    php-version: '8.3'
    extensions: mbstring, pdo, pdo_mysql
    ini-values: post_max_size=256M
    coverage: xdebug
```

### Setup Node.js

```yaml
- uses: actions/setup-node@v4
  with:
    node-version: '20'
    cache: 'npm'  # ou 'pnpm'
```

### Cache

```yaml
- uses: actions/cache@v3
  with:
    path: |
      vendor
      node_modules
    key: ${{ runner.os }}-deps-${{ hashFiles('**/composer.lock') }}
```

### Upload Artifact

```yaml
- uses: actions/upload-artifact@v3
  with:
    name: build-artifacts
    path: dist/
    retention-days: 30
```

### Download Artifact

```yaml
- uses: actions/download-artifact@v3
  with:
    name: build-artifacts
    path: ./dist
```

## Jobs et Steps

### Variables d'Environnement

```yaml
jobs:
  build:
    env:
      NODE_ENV: production
      API_URL: ${{ secrets.API_URL }}
    steps:
      - name: Use env
        run: echo ${{ env.API_URL }}
```

### Secrets

```yaml
steps:
  - name: Use secret
    run: echo "${{ secrets.MY_SECRET }}"
```

### Outputs (Partage entre jobs)

```yaml
jobs:
  job1:
    runs-on: ubuntu-latest
    steps:
      - id: step1
        run: echo "result=value" >> $GITHUB_OUTPUT
    outputs:
      output1: ${{ steps.step1.outputs.result }}

  job2:
    needs: job1
    runs-on: ubuntu-latest
    steps:
      - run: echo "${{ needs.job1.outputs.output1 }}"
```

## Conditonals

### Si une condition est remplie

```yaml
- name: Deploy only on main
  if: github.ref == 'refs/heads/main'
  run: ./deploy.sh

- name: Skip if draft PR
  if: github.event.pull_request.draft == false
  run: ./test.sh

- name: Only on success
  if: success()
  run: echo "Previous steps succeeded"

- name: Only on failure
  if: failure()
  run: echo "Something failed"
```

## Matrix Strategy

### Tests multi-versions

```yaml
strategy:
  matrix:
    php: ['8.2', '8.3']
    laravel: ['10.*', '11.*']
    os: [ubuntu-latest, windows-latest]
    exclude:
      - os: windows-latest
        php: '8.3'
```

## Containers

### Utiliser Docker

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    container:
      image: composer:latest
    steps:
      - run: composer install
```

### Services

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_PASSWORD: postgres
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432
```

## Best Practices

1. **Toujours cacher** les dépendances
2. **Paralleliser** avec matrix strategy
3. **Utiliser des secrets** pour les données sensibles
4. **Required checks** sur les PRs
5. **Ne jamais commit** de secrets
6. **Versionner** les actions (@v4, pas @main)
7. **Timeout** sur les jobs longs
8. **Notifications** sur échec

## Variables Contextuelles

| Variable | Description |
|----------|-------------|
| `github.event_name` | Nom de l'événement |
| `github.ref` | Branche ou tag |
| `github.sha` | Commit SHA |
| `github.repository` | owner/repo |
| `github.actor` | Utilisateur |
| `github.run_number` | Numéro du run |
| `github.workspace` | Chemin du workspace |
