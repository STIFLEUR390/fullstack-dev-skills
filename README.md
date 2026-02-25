# Fullstack Dev Skills

Collection de skills Claude Code professionnels pour le développement fullstack avec Laravel 12, Nuxt 4, NativePHP, Tauri, PHP 8.3, MySQL, PostgreSQL, Docker, Redis, et les meilleures pratiques (Git, Testing, Security, CI/CD, Debug, Error Resolution).

## 🚀 26 Skills Professionnels

### Frontend (5)
| Skill | Description |
|-------|-------------|
| **Nuxt UI** | Composants UI v4 avec Tailwind Variants theming, forms, modals, tables |
| **Vue.js** | Vue 3 Composition API, composables, réactivité, VueUse integration |
| **shadcn-vue** | Composants accessibles avec Radix Vue primitives |
| **HTML/CSS** | HTML5 sémantique, CSS3 layouts, responsive design, Tailwind CSS |

### Backend (6)
| Skill | Description |
|-------|-------------|
| **Laravel** | Laravel 12+ : routes, controllers, models, migrations, queues, testing |
| **PHP** | PHP 8.3+ : types modernes (readonly, union, intersection), patterns |
| **API REST** | Design, validation, versioning, error handling, OpenAPI docs |
| **GraphQL** | Schema Lighthouse, resolvers, queries, mutations, subscriptions |
| **Redis** | Cache, queues, pub/sub, sessions, rate limiting, distributed locks |
| **NativePHP** | Apps natives PHP v2 (desktop Electron) et v3 (mobile iOS/Android) |

### Cross-Platform (2)
| Skill | Description |
|-------|-------------|
| **NativePHP** | Desktop (Electron) et mobile avec PHP/Laravel - window, menus, dialogs |
| **Tauri** | Desktop léger avec Rust + WebView, Nuxt 4 integration via nuxtor |

### Database (2)
| Skill | Description |
|-------|-------------|
| **MySQL** | Schema design, indexes, queries, optimisation Laravel 12 |
| **PostgreSQL** | JSONB, indexes avancés, functions, Laravel integration |

### DevOps (4)
| Skill | Description |
|-------|-------------|
| **Docker** | Containers, multi-stage builds, Laravel/Nuxt environments |
| **Docker Compose** | Orchestrateur multi-services (Laravel + Nuxt + DB + Redis) |
| **CI/CD** | GitHub Actions, GitLab CI, workflows, déploiement zero-downtime |
| **Tauri** | Cross-platform desktop apps avec Rust backend + Nuxt frontend |

### Practices (7)
| Skill | Description |
|-------|-------------|
| **Git** | Workflows, branching strategies, conventional commits, rebasing |
| **Testing** | Pest (Laravel), Vitest (Nuxt), Playwright (E2E), TDD/BDD |
| **API Testing** | Pest/PHPUnit pour APIs REST/GraphQL, mocking, assertions |
| **Security** | OWASP Top 10, auth Laravel, encryption, validation |
| **Code Review** | Patterns, guidelines Laravel/Vue, feedback |
| **Documentation** | API docs PHPDoc/Nuxt, README, inline comments |
| **Debug** | Laravel Telescope, Nuxt DevTools, debugging strategies |
| **Error Resolution** | Analyse erreurs avec questions de clarification |
| **SearXNG** | Recherche web privacy-focused pour documentation |

### Design (1)
| Skill | Description |
|-------|-------------|
| **Design Systems** | Design tokens, component consistency, UI/UX best practices |

---

## 📦 Installation

### Via Git Clone

```bash
# Cloner le dépôt
git clone https://github.com/herold18/fullstack-dev-skills.git ~/claude-skills/fullstack-dev-skills
cd ~/claude-skills/fullstack-dev-skills

# Synchroniser vers ~/.claude/skills/
./scripts/sync-skills.sh

# Redémarrer Claude Code
```

### Via Installation Manuel

```bash
# Copier les skills
cp -r skills/* ~/.claude/skills/

# Copier le marketplace
cp .claude-plugin/marketplace.json ~/.claude/skills/marketplace.json
```

### Vérifier l'installation

```bash
# Lancer la validation
./scripts/validate-skills.sh

# Devrait afficher : ✓ All validations passed!
```

---

## 🎯 Utilisation

Les skills sont activés automatiquement selon le contexte :

### Laravel
```
"Create a Laravel model" → /laravel:model
"Generate a migration" → /laravel:migrate
"Add a controller" → /laravel:controller
```

### Nuxt UI
```
"Create a button component" → /ui:component
"Build a form" → /ui:form
"Add a modal" → /ui:modal
```

### Vue.js
```
"Create a composable" → /vue:composable
"Make a component" → /vue:component
```

### Redis
```
"Setup Redis cache" → /redis:cache
"Configure queue worker" → /redis:queue
"Implement pub/sub" → /redis:pubsub
```

### CI/CD
```
"Create GitHub Actions workflow" → /ci-cd:workflow
"Setup deployment pipeline" → /ci-cd:deploy
```

### API Testing
```
"Write API test with Pest" → /api-testing:pest
"Test authentication" → /api-testing:auth
"Mock HTTP request" → /api-testing:mock
```

---

## 📁 Structure

```
fullstack-dev-skills/
├── .claude-plugin/
│   └── marketplace.json          # Manifeste des 27 skills
├── .mcp.json                     # Configuration MCP (Context7, Nuxt, SearXNG)
├── skills/                       # Skills organisés par catégorie
│   ├── frontend/                 # Nuxt UI, Vue.js, shadcn-vue, HTML/CSS
│   ├── backend/                  # Laravel, PHP, API, GraphQL, Redis
│   ├── cross-platform/           # NativePHP, Tauri
│   ├── database/                 # MySQL, PostgreSQL
│   ├── devops/                   # Docker, Docker Compose, CI/CD
│   ├── practices/                # Git, Testing, API Testing, Security, etc.
│   └── design/                   # Design Systems
├── docs/
│   ├── SKILL-TEMPLATE.md         # Template pour créer un skill
│   ├── CONTEXT7-GUIDE.md         # Guide Context7
│   └── RECOMMENDATIONS.md        # Suggestions de nouveaux skills
├── scripts/
│   ├── sync-skills.sh            # Synchronisation vers ~/.claude/skills/
│   ├── validate-skills.sh        # Validation des skills
│   └── sync-context7.sh          # Sync Context7 (optionnel)
├── README.md
└── LICENSE (MIT)
```

---

## 🔧 Configuration

### Marketplace (.claude-plugin/marketplace.json)

Le manifeste définit les 27 skills avec leurs métadonnées :

```json
{
  "name": "fullstack-dev-skills",
  "metadata": {
    "description": "Comprehensive Claude Code skills for fullstack development...",
    "version": "1.0.0"
  },
  "plugins": [
    {
      "name": "laravel",
      "description": "Laravel 12+ framework...",
      "category": "backend",
      "keywords": ["laravel", "php", "framework"],
      "strict": true
    }
    // ... 26 autres skills
  ]
}
```

### MCP (.mcp.json)

Configuration des serveurs MCP :
- **Context7** : Documentation locale Laravel, Nuxt, Vue, PHP, etc.
- **SearXNG** : Recherche web privacy-focused
- **Nuxt Remote** : Documentation Nuxt UI et Nuxt

---

## 🔒 Aucun Envoi de Données

Tous les skills respectent la privacy :

- ✅ **Context7** en mode cache local (pas d'appels API externes)
- ✅ **MCP Nuxt/Nuxt UI** en lecture seule
- ✅ **Fichiers references/** locaux pour documentation détaillée
- ✅ **Pas d'envoi de code** vers des services externes

---

## 📚 Créer un Nouveau Skill

```bash
# Utiliser le template
cp docs/SKILL-TEMPLATE.md skills/my-new-skill/SKILL.md

# Éditer le SKILL.md avec le frontmatter YAML
# Ajouter les fichiers references/

# Mettre à jour marketplace.json
# Lancer validate-skills.sh
# Sync avec sync-skills.sh
```

Voir [docs/SKILL-TEMPLATE.md](docs/SKILL-TEMPLATE.md) pour le guide complet.

---

## 🤝 Contribution

Contributions welcome !

1. Fork le projet
2. Créer une branche (`git checkout -b feature/new-skill`)
3. Commit (`git commit -m 'Add new skill'`)
4. Push (`git push origin feature/new-skill`)
5. Ouvrir une Pull Request

---

## 📄 Licence

MIT License - voir [LICENSE](LICENSE)

---

## 🙏 Remerciements

- **Claude Code** par Anthropic
- **Laravel** par Taylor Otwell
- **Nuxt** par Nuxt Team
- **Vue.js** par Evan You
- **Context7** pour la documentation locale

---

**Version**: 1.0.0
**Skills**: 26
**Catégories**: 7 (Frontend, Backend, Cross-Platform, Database, DevOps, Practices, Design)
