# GitLab CI

Configuration GitLab CI/CD pour Laravel et Nuxt.

## Structure de Base

```yaml
# .gitlab-ci.yml

stages:
  - test
  - build
  - deploy

variables:
  NODE_VERSION: "20"
  PHP_VERSION: "8.3"

before_script:
  - echo "Starting job..."
```

## Workflow Laravel

### Test + Build

```yaml
stages:
  - test
  - deploy

cache:
  key: ${CI_COMMIT_REF_SLUG}
  paths:
    - vendor/
    - node_modules/

.php:
  image: composer:latest
  before_script:
    - apt-get update && apt-get install -y git unzip
    - docker-php-ext-install pdo pdo_mysql mbstring bcmath soap intl gd zip

test:laravel:
  extends: .php
  stage: test
  services:
    - mysql:8.0
  variables:
    MYSQL_DATABASE: laravel_test
    MYSQL_ROOT_PASSWORD: password
    DB_HOST: mysql
    DB_DATABASE: laravel_test
    DB_USERNAME: root
    DB_PASSWORD: password
  script:
    - composer install --prefer-dist --no-progress --no-interaction
    - cp .env.example .env
    - php artisan key:generate
    - php artisan migrate --force
    - ./vendor/bin/pint --test
    - ./vendor/bin/phpstan analyse --memory-limit=2G
    - php artisan test
  coverage: '/^\s*Lines:\s*\d+.\d+\%/'

deploy:staging:
  extends: .php
  stage: deploy
  only:
    - develop
  script:
    - 'which ssh-agent || ( apt-get update -y && apt-get install openssh-client -y )'
    - eval $(ssh-agent -s)
    - ssh-add <(echo "$SSH_PRIVATE_KEY")
    - mkdir -p ~/.ssh
    - '[[ -f /.dockerenv ]] && echo -e "Host *\n\tStrictHostKeyChecking no\n\n" > ~/.ssh/config'
    - ssh $SSH_USER@$SSH_HOST "cd /var/www/app && git pull origin develop && composer install --no-dev && php artisan migrate --force && php artisan cache:clear"
```

## Workflow Nuxt

### Test + Build + Deploy

```yaml
stages:
  - lint
  - test
  - build
  - deploy

cache:
  key: ${CI_COMMIT_REF_SLUG}
  paths:
    - node_modules/

.node:
  image: node:20
  before_script:
    - corepack enable
    - corepack prepare pnpm@latest --activate
    - pnpm config set store-dir .pnpm-store

lint:nuxt:
  extends: .node
  stage: lint
  script:
    - pnpm install --frozen-lockfile
    - pnpm lint

test:nuxt:
  extends: .node
  stage: test
  script:
    - pnpm install --frozen-lockfile
    - pnpm nuxi typecheck
    - pnpm test:ci

build:nuxt:
  extends: .node
  stage: build
  script:
    - pnpm install --frozen-lockfile
    - pnpm build
  artifacts:
    paths:
      - .output/
    expire_in: 1 day

deploy:staging:
  extends: .node
  stage: deploy
  only:
    - develop
  dependencies:
    - build:nuxt
  script:
    - 'which ssh-agent || ( apt-get update -y && apt-get install openssh-client -y )'
    - eval $(ssh-agent -s)
    - ssh-add <(echo "$SSH_PRIVATE_KEY")
    - scp -r .output/* $SSH_USER@$SSH_HOST:/var/www/nuxt-staging/
  environment:
    name: staging
    url: https://staging.example.com

deploy:production:
  extends: .node
  stage: deploy
  only:
    - main
  dependencies:
    - build:nuxt
  script:
    - 'which ssh-agent || ( apt-get update -y && apt-get install openssh-client -y )'
    - eval $(ssh-agent -s)
    - ssh-add <(echo "$SSH_PRIVATE_KEY")
    - scp -r .output/* $SSH_USER@$SSH_HOST:/var/www/nuxt/
  when: manual
  environment:
    name: production
    url: https://example.com
```

## Parallel Jobs

```yaml
test:php-82:
  image: php:8.2-cli
  stage: test
  script:
    - composer install
    - php artisan test

test:php-83:
  image: php:8.3-cli
  stage: test
  script:
    - composer install
    - php artisan test

test:mysql:
  stage: test
  services:
    - mysql:8.0
  script:
    - php artisan test --database=mysql

test:postgres:
  stage: test
  services:
    - postgres:15
  script:
    - php artisan test --database=postgres
```

## Docker Build

```yaml
build:docker:
  stage: build
  image: docker:24
  services:
    - docker:24-dind
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker build -t $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA .
    - docker push $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
    - docker tag $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA $CI_REGISTRY_IMAGE:latest
    - docker push $CI_REGISTRY_IMAGE:latest
```

## Deploy Kubernetes

```yaml
deploy:k8s:
  stage: deploy
  image: bitnami/kubectl:latest
  script:
    - kubectl set image deployment/app app=$CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
    - kubectl rollout status deployment/app
```

## Environments

```yaml
deploy:staging:
  stage: deploy
  script:
    - ./deploy.sh staging
  environment:
    name: staging
    url: https://staging.example.com
  only:
    - develop

deploy:production:
  stage: deploy
  script:
    - ./deploy.sh production
  environment:
    name: production
    url: https://example.com
  when: manual
  only:
    - main
```

## Variables

### Définir dans GitLab

Settings → CI/CD → Variables

| Variable | Type | Protected | Masked |
|----------|------|-----------|--------|
| `SSH_PRIVATE_KEY` | File | ✅ | ✅ |
| `SSH_HOST` | Variable | ✅ | |
| `SSH_USER` | Variable | ✅ | |
| `DB_PASSWORD` | Variable | | ✅ |

### Utiliser dans le pipeline

```yaml
script:
  - echo $DB_PASSWORD
  - echo $SSH_PRIVATE_KEY > ~/.ssh/id_rsa
```

## Rules

```yaml
job1:
  script: echo "Always runs"
  rules:
    - when: always

job2:
  script: echo "Only on main"
  rules:
    - if: '$CI_COMMIT_BRANCH == "main"'

job3:
  script: echo "Only on tags"
  rules:
    - if: '$CI_COMMIT_TAG'

job4:
  script: echo "Only when files change"
  rules:
    - changes:
        - "src/**/*"

job5:
  script: echo "Manual trigger"
  rules:
    - when: manual

job6:
  script: echo "Allow failure"
  allow_failure: true
```

## Artifacts

```yaml
test:
  stage: test
  script:
    - vendor/bin/phpunit --coverage-clover coverage.xml
  artifacts:
    paths:
      - coverage.xml
      - storage/logs/
    expire_in: 1 week
    reports:
      coverage_report:
        coverage_format: cobertura
        path: coverage.xml
```

## Cache

```yaml
cache:
  key:
    files:
      - composer.lock
  paths:
    - vendor/
  policy: pull-push

cache:pull:
  cache:
    key:
      files:
        - composer.lock
    paths:
      - vendor/
    policy: pull
```

## Templates

```yaml
.php-template:
  image: composer:latest
  cache:
    key: ${CI_COMMIT_REF_SLUG}-php
    paths:
      - vendor/
  before_script:
    - composer install --prefer-dist --no-progress

test:unit:
  extends: .php-template
  script:
    - php artisan test --testsuite=Unit

test:feature:
  extends: .php-template
  script:
    - php artisan test --testsuite=Feature
```

## Inclusion

```yaml
include:
  - local: '/templates/.gitlab-ci-template.yml'
  - project: 'my-group/common-ci'
    ref: main
    file: '/laravel-ci.yml'
  - remote: 'https://example.com/ci-template.yml'
```

## Secrets

```yaml
before_script:
  - echo $SECRET_VAR > .env
  - export SECRET_KEY=$(echo $SECRET_KEY_BASE64 | base64 -d)
```

## Notifications

### Slack

```yaml
notify-success:
  stage: .post
  script:
    - |
      curl -X POST $SLACK_WEBHOOK_URL \
        -H 'Content-Type: application/json' \
        -d '{"text":"Pipeline $CI_PIPELINE_URL succeeded"}'
  when: on_success

notify-failure:
  stage: .post
  script:
    - |
      curl -X POST $SLACK_WEBHOOK_URL \
        -H 'Content-Type: application/json' \
        -d '{"text":"Pipeline $CI_PIPELINE_URL failed"}'
  when: on_failure
```

## GitLab vs GitHub Actions

| Feature | GitLab CI | GitHub Actions |
|---------|-----------|----------------|
| Configuration | `.gitlab-ci.yml` | `.github/workflows/*.yml` |
| Runners | Self-hosted default | GitHub-hosted default |
| Artifacts | Built-in | Built-in |
| Cache | Built-in | Built-in |
| Registry | Built-in | Use GHCR |
| Environments | Built-in | Built-in |
| Secrets | Protected/Masked | Environments |
| Matrix | `parallel:` | `strategy.matrix:` |

## Bonnes Pratiques

1. **Cache intelligents** : clé basée sur composer.lock/package-lock
2. **Artifacts limités** : durée d'expiration définie
3. **Jobs parallèles** : pour les tests multi-versions
4. **Environments** : staging/production séparés
5. **Rules** : conditions d'exécution claires
6. **Secrets** : masked et protected quand nécessaire
7. **Docker layers** : utiliser le cache Docker
