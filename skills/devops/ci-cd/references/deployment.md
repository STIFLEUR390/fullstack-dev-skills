# Deployment Strategies

Stratégies de déploiement pour applications Laravel et Nuxt.

## Stratégies de Déploiement

### 1. Rolling Update

Mise à jour progressive sans downtime.

```yaml
name: Rolling Deploy

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Deploy to servers
        run: |
          for server in server1 server2 server3; do
            ssh $server "cd /var/www/app && git pull && php artisan migrate --force"
            sleep 30  # Attendre avant le prochain serveur
          done
```

**Avantages**: Pas de downtime
**Inconvénients**: Plusieurs versions coexistent temporairement

### 2. Blue-Green Deployment

Deux environnements identiques, bascule instantanée.

```yaml
name: Blue-Green Deploy

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Deploy to Green
        run: |
          # Déployer sur Green (inactif)
          ssh green-server "cd /var/www/app && git pull && composer install"

      - name: Run tests on Green
        run: |
          curl -f https://green.example.com/health || exit 1

      - name: Switch traffic to Green
        run: |
          # Bascule du load balancer
          kubectl patch service app -p '{"spec":{"selector":{"version":"green"}}}'
```

**Avantages**: Rollback instantané
**Inconvénients**: Double les ressources

### 3. Canary Deployment

Déploiement partiel pour tester.

```yaml
name: Canary Deploy

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Deploy canary (10%)
        run: |
          # Déployer sur 10% des serveurs
          for i in {1..3}; do
            ssh server-$i "cd /var/www/app && git pull"
          done

      - name: Monitor metrics
        run: |
          # Surveiller erreurs, latence
          ./scripts/monitor-canary.sh

      - name: Full deploy
        if: success()
        run: |
          # Déployer sur 100%
          ./scripts/deploy-all.sh
```

### 4. Zero-Downtime Deploy

```yaml
name: Zero-Downtime Deploy

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Deploy to new folder
        run: |
          ssh server "
            mkdir -p /var/www/releases/$(date +%Y%m%d%H%M%S)
            cp -r /var/www/app/current /var/www/releases/$(date +%Y%m%d%H%M%S)
            cd /var/www/releases/$(date +%Y%m%d%H%M%S)
            git pull
            composer install --no-dev
            php artisan migrate --force
          "

      - name: Switch symlink
        run: |
          ssh server "
            ln -nfs /var/www/releases/$(date +%Y%m%d%H%M%S) /var/www/app/current
            sudo systemctl reload php8.3-fpm
          "
```

## Déploiement Laravel

### Via SSH

```yaml
name: Deploy Laravel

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
        env:
          DEPLOY_KEY: ${{ secrets.VPS_SSH_KEY }}
        with:
          host: ${{ secrets.VPS_HOST }}
          username: ${{ secrets.VPS_USER }}
          key: ${{ secrets.VPS_SSH_KEY }}
          script_stop: true
          script: |
            cd /var/www/app

            # Pull latest
            git pull origin main

            # Install dependencies
            composer install --no-dev --optimize-autoloader

            # Run migrations
            php artisan migrate --force

            # Clear caches
            php artisan config:cache
            php artisan route:cache
            php artisan view:cache

            # Restart services
            sudo systemctl reload php8.3-fpm
```

### Via Laravel Forge

```yaml
name: Trigger Forge Deploy

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Trigger Forge
        run: |
          curl -X POST https://forge.laravel.com/servers/$SERVER_ID/sites/$SITE_ID/deploy \
            -H "Authorization: Bearer ${{ secrets.FORGE_API_TOKEN }}"
```

### Via Envoyer

```yaml
name: Deploy with Envoyer

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Trigger Envoyer
        run: |
          curl -X POST ${{ secrets.ENVOYER_WEBHOOK_URL }}
```

## Déploiement Nuxt

### Via Vercel

```yaml
name: Deploy to Vercel

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Deploy to Vercel
        uses: amondnet/vercel-action@v25
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: ${{ secrets.VERCEL_PROJECT_ID }}
          vercel-args: '--prod'
          working-directory: ./
```

### Via Netlify

```yaml
name: Deploy to Netlify

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Deploy to Netlify
        uses: nwtgck/actions-netlify@v2.0
        with:
          publish-dir: '.output/public'
          production-branch: main
          github-token: ${{ secrets.GITHUB_TOKEN }}
          deploy-message: "Deploy from GitHub Actions"
        env:
          NETLIFY_AUTH_TOKEN: ${{ secrets.NETLIFY_TOKEN }}
          NETLIFY_SITE_ID: ${{ secrets.NETLIFY_SITE_ID }}
```

### Via Cloudflare Pages

```yaml
name: Deploy to Cloudflare Pages

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Build
        run: pnpm build

      - name: Deploy to Cloudflare Pages
        uses: cloudflare/pages-action@v1
        with:
          apiToken: ${{ secrets.CLOUDFLARE_API_TOKEN }}
          accountId: ${{ secrets.CLOUDFLARE_ACCOUNT_ID }}
          projectName: my-nuxt-app
          directory: .output/public
```

### Via VPS + PM2

```yaml
name: Deploy Nuxt to VPS

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Build
        run: pnpm build

      - name: Deploy to VPS
        uses: appleboy/ssh-action@v1.0.0
        with:
          host: ${{ secrets.VPS_HOST }}
          username: ${{ secrets.VPS_USER }}
          key: ${{ secrets.VPS_SSH_KEY }}
          source: ".output/*"
          target: "/var/www/nuxt-app"
          strip_components: 1

      - name: Restart PM2
        uses: appleboy/ssh-action@v1.0.0
        with:
          host: ${{ secrets.VPS_HOST }}
          username: ${{ secrets.VPS_USER }}
          key: ${{ secrets.VPS_SSH_KEY }}
          script: |
            cd /var/www/nuxt-app
            pm2 restart nuxt-app
```

## Déploiement Docker

### Via Docker Compose

```yaml
name: Deploy Docker Compose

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
            docker-compose pull
            docker-compose up -d --build
            docker image prune -f
```

### Via Docker Registry

```yaml
name: Build and Push Docker Image

on:
  push:
    branches: [main]

jobs:
  build-and-push:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Login to DockerHub
        uses: docker/login-action@v3
        with:
          username: ${{ secrets.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}

      - name: Build and push
        uses: docker/build-push-action@v5
        with:
          context: .
          push: true
          tags: |
            username/app:latest
            username/app:${{ github.sha }}
          cache-from: type=registry,ref=username/app:buildcache
          cache-to: type=registry,ref=username/app:buildcache,mode=max
```

## Déploiement Kubernetes

### Via kubectl

```yaml
name: Deploy to Kubernetes

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup kubectl
        uses: azure/setup-kubectl@v3

      - name: Configure kubeconfig
        run: |
          mkdir -p ~/.kube
          echo "${{ secrets.KUBE_CONFIG }}" | base64 -d > ~/.kube/config

      - name: Deploy to Kubernetes
        run: |
          kubectl set image deployment/app app=username/app:${{ github.sha }}
          kubectl rollout status deployment/app
```

### Via Helm

```yaml
name: Deploy with Helm

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Helm
        uses: azure/setup-helm@v3

      - name: Deploy with Helm
        run: |
          helm upgrade --install my-app ./helm-chart \
            --set image.tag=${{ github.sha }} \
            --namespace production
```

## Health Checks

### Laravel

```yaml
- name: Health check
  run: |
    for i in {1..30}; do
      if curl -f https://app.example.com/api/health; then
        echo "Application is healthy"
        exit 0
      fi
      echo "Waiting for application... ($i/30)"
      sleep 2
    done
    echo "Health check failed"
    exit 1
```

### Nuxt

```yaml
- name: Health check Nuxt
  run: |
    curl -f https://app.example.com/ || exit 1
```

## Rollback

### Manuel

```yaml
name: Rollback

on:
  workflow_dispatch:

jobs:
  rollback:
    runs-on: ubuntu-latest

    steps:
      - name: Rollback deployment
        uses: appleboy/ssh-action@v1.0.0
        with:
          host: ${{ secrets.VPS_HOST }}
          username: ${{ secrets.VPS_USER }}
          key: ${{ secrets.VPS_SSH_KEY }}
          script: |
            cd /var/www/app
            git rollback
            composer install --no-dev
            php artisan migrate:rollback --step=1
            sudo systemctl reload php8.3-fpm
```

### Automatique

```yaml
jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Deploy
        id: deploy
        continue-on-error: true
        run: ./deploy.sh

      - name: Health check
        id: health
        if: steps.deploy.outcome == 'success'
        run: curl -f https://app.example.com/health

      - name: Rollback on failure
        if: steps.health.outcome == 'failure'
        run: ./rollback.sh
```

## Monitoring Post-Déploiement

```yaml
- name: Monitor deployment
  run: |
    # Attendre stabilization
    sleep 60

    # Vérifier les logs d'erreur
    ssh server "tail -100 /var/log/app/error.log | grep -i error && exit 1"

    # Vérifier les métriques
    curl -s https://app.example.com/metrics | jq '.errors' | grep -q "^0$"
```

## Notifications

### Slack

```yaml
- name: Notify deployment success
  if: success()
  uses: 8398a7/action-slack@v3
  with:
    status: success
    text: 'Deployed to production successfully!'
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}

- name: Notify deployment failure
  if: failure()
  uses: 8398a7/action-slack@v3
  with:
    status: failure
    text: 'Deployment failed! Check logs.'
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

### Discord

```yaml
- name: Notify Discord
  uses: sarisia/actions-status-discord@v1
  with:
    webhook: ${{ secrets.DISCORD_WEBHOOK }}
    title: 'Deployment ${{ job.status }}'
```

## Environments

```yaml
jobs:
  deploy-staging:
    runs-on: ubuntu-latest
    environment:
      name: staging
      url: https://staging.example.com
    # ...

  deploy-production:
    runs-on: ubuntu-latest
    environment:
      name: production
      url: https://example.com
    # ...
```
