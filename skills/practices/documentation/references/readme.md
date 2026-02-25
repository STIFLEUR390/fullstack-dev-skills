# README - Documentation de Projet

Guide pour créer un README efficace pour les projets Laravel/Nuxt.

## Structure du README

```markdown
# Project Name

[Badges]

## Description
Brief description of what the project does and who it's for.

## Features
- Feature 1
- Feature 2

## Requirements
List of prerequisites

## Installation
Step-by-step installation guide

## Usage
How to use the project

## Configuration
Environment variables and options

## Development
Development setup and commands

## Testing
How to run tests

## Deployment
Deployment instructions

## Contributing
Contribution guidelines

## License
License information
```

## Template Complet

```markdown
# My Awesome Project

![CI Status](https://img.shields.io/github/actions/workflow/status/user/repo/ci.yml)
![Latest Version](https://img.shields.io/github/v/release/user/repo)
![License](https://img.shields.io/github/license/user/repo)
![PHP Version](https://img.shields.io/badge/php-%5E8.3-blue)
![Laravel](https://img.shields.io/badge/laravel-11.x-red)

A full-stack application built with Laravel 11 and Nuxt 3.

## 📝 Description

My Awesome Project is a web application that allows users to
manage their tasks and collaborate with team members in real-time.

## ✨ Features

- **User Authentication** - Secure authentication with Laravel Sanctum
- **Real-time Updates** - Live collaboration with Laravel Reverb
- **Task Management** - Create, edit, and organize tasks
- **Team Collaboration** - Share tasks with team members
- **Dark Mode** - Beautiful dark mode interface

## 📋 Requirements

Before you begin, ensure you have the following installed:

- **PHP** 8.3 or higher
- **Composer** 2.x or higher
- **Node.js** 20.x or higher
- **pnpm** 8.x or higher
- **MySQL** 8.0 or higher
- **Redis** 7.x or higher (for caching and queues)

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone https://github.com/user/my-awesome-project.git
cd my-awesome-project
```

### 2. Install Backend Dependencies

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate
php artisan db:seed
```

### 3. Install Frontend Dependencies

```bash
cd ../frontend
pnpm install
```

### 4. Configure Environment

Edit `backend/.env`:

```env
APP_NAME="My Awesome Project"
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost:8000

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=my_awesome_project
DB_USERNAME=root
DB_PASSWORD=

BROADCAST_CONNECTION=redis
CACHE_DRIVER=redis
QUEUE_CONNECTION=redis
SESSION_DRIVER=redis
```

Edit `frontend/.env`:

```env
NUXT_PUBLIC_API_URL=http://localhost:8000
```

### 5. Run Development Servers

```bash
# Terminal 1 - Backend
cd backend
php artisan serve

# Terminal 2 - Frontend
cd frontend
pnpm dev
```

Visit [http://localhost:3000](http://localhost:3000)

## 📖 Usage

### Creating a Task

```typescript
// composables/useTask.ts
const { createTask } = useTask()

const newTask = await createTask({
  title: 'My first task',
  description: 'This is a sample task',
  dueDate: new Date('2024-12-31'),
})
```

### Real-time Updates

```typescript
// The app automatically updates when tasks are created/modified
// Thanks to Laravel Reverb WebSocket integration
```

## ⚙️ Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `APP_ENV` | Application environment | `local` |
| `APP_DEBUG` | Enable debug mode | `true` |
| `DB_CONNECTION` | Database connection | `mysql` |
| `BROADCAST_CONNECTION` | Broadcast driver | `redis` |

### Additional Configuration

See [Configuration Guide](docs/configuration.md) for more details.

## 🛠️ Development

### Backend Commands

```bash
# Run tests
php artisan test

# Run tests with coverage
php artisan test --coverage

# Code analysis
php artisan pint --test
php artisan stan

# Clear cache
php artisan optimize:clear

# Generate IDE helper files
php artisan ide-helper:generate
```

### Frontend Commands

```bash
# Run tests
pnpm test

# Type checking
pnpm typecheck

# Linting
pnpm lint

# Format code
pnpm format

# Build for production
pnpm build
```

## 🧪 Testing

### Backend (Pest)

```bash
# Run all tests
pnpm pest

# Run specific test
pnpm pest tests/Feature/UserTest.php

# With coverage
pnpm pest --coverage

# Watch mode
pnpm pest --watch
```

### Frontend (Vitest)

```bash
# Run all tests
pnpm vitest

# UI mode
pnpm vitest --ui

# Coverage
pnpm vitest --coverage
```

### E2E (Playwright)

```bash
# Run E2E tests
pnpm exec playwright test

# UI mode
pnpm exec playwright test --ui
```

## 🚢 Deployment

### Production Build

```bash
# Backend
cd backend
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Frontend
cd frontend
pnpm build
```

### Environment

```bash
# .env for production
APP_ENV=production
APP_DEBUG=false
APP_KEY=<your-production-key>
```

### Deployment Platforms

See deployment guides:
- [Laravel Forge](docs/deploy/forge.md)
- [Vercel](docs/deploy/vercel.md)
- [Docker](docs/deploy/docker.md)

## 🤝 Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

### Development Setup

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow [PSR-12](https://www.php-fig.org/psr/psr-12/) for PHP
- Follow [Vue Style Guide](https://vuejs.org/style-guide/) for Vue
- Write tests for new features
- Update documentation

## 📄 License

This project is open-sourced software licensed under the [MIT license](LICENSE).

## 🙏 Acknowledgments

- [Laravel](https://laravel.com) - The PHP Framework For Web Artisans
- [Nuxt](https://nuxt.com) - The Intuitive Vue Framework
- [Tailwind CSS](https://tailwindcss.com) - A utility-first CSS framework
- [shadcn-vue](https://www.shadcn-vue.com) - Vue components

## 📞 Support

- **Documentation**: [https://docs.example.com](https://docs.example.com)
- **Issues**: [GitHub Issues](https://github.com/user/repo/issues)
- **Discussions**: [GitHub Discussions](https://github.com/user/repo/discussions)

---

Made with ❤️ by [Your Name](https://github.com/user)
```

## Badges Courants

### CI/CD

```markdown
![CI Status](https://img.shields.io/github/actions/workflow/status/user/repo/ci.yml)
![Codecov](https://img.shields.io/codecov/c/github/user/repo)
```

### Version

```markdown
![Latest Version](https://img.shields.io/github/v/release/user/repo)
![Packagist](https://img.shields.io/packagist/v/user/repo)
![npm](https://img.shields.io/npm/v/@user/repo)
```

### License

```markdown
![License](https://img.shields.io/github/license/user/repo)
![License](https://img.shields.io/npm/l/@user/repo)
```

### Plateformes

```markdown
![PHP](https://img.shields.io/badge/php-%5E8.3-blue)
![Laravel](https://img.shields.io/badge/laravel-11.x-red)
![Node](https://img.shields.io/node/v/20.x)
![Nuxt](https://img.shields.io/badge/nuxt-3.x-green)
```

### Statistiques

```markdown
![GitHub stars](https://img.shields.io/github/stars/user/repo)
![GitHub forks](https://img.shields.io/github/forks/user/repo)
![GitHub issues](https://img.shields.io/github/issues/user/repo)
```

## Sections Spéciales

### Roadmap

```markdown
## 🗺️ Roadmap

- [x] User authentication
- [x] Task creation and management
- [ ] Real-time collaboration
- [ ] File attachments
- [ ] Calendar view
- [ ] Mobile app
```

### Changelog

```markdown
## 📋 Changelog

See [CHANGELOG.md](CHANGELOG.md) for a list of changes in each version.

### Recent Changes

- **1.2.0** (2024-01-15)
  - Added real-time updates
  - Improved performance
  - Fixed bug with task deletion
```

### Screenshots

```markdown
## 📸 Screenshots

### Dashboard
![Dashboard](docs/images/dashboard.png)

### Task View
![Task View](docs/images/task.png)
```

### Architecture

```markdown
## 🏗️ Architecture

```
┌─────────────┐      ┌─────────────┐      ┌─────────────┐
│   Browser   │──────│   Nuxt      │──────│   Laravel   │
│  (Vue/Nuxt) │      │  (Frontend) │      │  (Backend)  │
└─────────────┘      └─────────────┘      └─────────────┘
                                                 │
                     ┌─────────────┐             │
                     │  Redis      │◄────────────┤
                     │  (Cache)    │             │
                     └─────────────┘             │
                                                 │
                     ┌─────────────┐             │
                     │  MySQL      │◄────────────┘
                     │ (Database)  │
                     └─────────────┘
```
```

## Scripts Npm

```markdown
## 📜 Scripts

### Backend

```bash
composer test          # Run tests
composer pint          # Fix code style
composer stan          # Static analysis
```

### Frontend

```bash
pnpm dev              # Start dev server
pnpm build            # Build for production
pnpm test             # Run tests
pnpm lint             # Lint code
```
```

## Support

```markdown
## 💬 Getting Help

- **Documentation**: [https://docs.example.com](https://docs.example.com)
- **Forum**: [https://forum.example.com](https://forum.example.com)
- **Discord**: [Join our Discord](https://discord.gg/example)
- **Email**: support@example.com
```

## Checklist de README

- [ ] Titre du projet
- [ ] Description courte
- [ ] Badges (CI, version, license)
- [ ] Features list
- [ ] Prérequis
- [ ] Instructions d'installation
- [ ] Exemples d'utilisation
- [ ] Configuration
- [ ] Commandes de développement
- [ ] Instructions de test
- [ ] Instructions de déploiement
- [ ] Guide de contribution
- [ ] License
- [ ] Contact/support

## Ressources

- [Make a README](https://www.makeareadme.com/) - Générateur de README
- [Awesome README](https://github.com/matiassingers/awesome-readme) - Exemples de README
- [Badges](https://shields.io/) - Générateur de badges

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de documentation
