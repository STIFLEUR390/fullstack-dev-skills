# Guide de Démarrage Rapide

Comment utiliser vos **fullstack-dev-skills** dès maintenant.

## 🚀 En 3 Minutes

### 1. Les skills sont déjà synchronisés !

```bash
# Vérification
ls ~/.claude/skills/fullstack-dev-skills/skills/
```

### 2. Redémarrez Claude Code

Fermez et rouvrez Claude Code pour charger les skills.

### 3. Utilisez immédiatement

```
Hey Claude, utilise le skill Laravel pour créer un modèle User avec les champs name, email et password.
```

---

## 📋 Catégories de Skills

### Backend Development
- **Laravel** - Framework PHP
- **PHP** - Langage PHP moderne
- **GraphQL** - APIs GraphQL
- **API REST** - APIs RESTful

### Database
- **MySQL** - Base de données MySQL
- **PostgreSQL** - Base de données PostgreSQL

### Frontend Development
- **Nuxt UI** - Composants UI
- **Vue.js** - Framework Vue
- **shadcn-vue** - Composants accessibles
- **HTML/CSS** - Web basics

### DevOps
- **Docker** - Conteneurs

### Development Practices
- **Git** - Version control
- **Testing** - Tests
- **Security** - Sécurité
- **Code Review** - Revue de code
- **Documentation** - Documentation

---

## 💡 Exemples d'Utilisation

### Laravel Backend

```
Crée un nouveau projet Laravel avec :
- Migration pour la table users (id, uuid, name, email, password, timestamps)
- Modèle User avec relations
- Contrôleur UserController avec méthodes index, store, show, update, destroy
- Form Request StoreUserRequest avec validation
- API Resource UserResource
```

### Nuxt UI Frontend

```
Crée une page dashboard avec Nuxt UI :
- DashboardSidebar avec menu
- DashboardNavbar avec search
- Card component pour les stats
- Table component pour les données
- Button component pour les actions
```

### Vue.js Composable

```
Crée un composable useFetch pour :
- Charger des données depuis une API
- Gérer les états loading, error, data
- Refetch automatique
```

### Git Workflow

```
Montre-moi comment :
1. Créer une branche feature/add-login
2. Faire des commits avec conventional commits
3. Push et créer une PR
4. Rebase sur main si accepté
```

---

## 🎯 Par Tâche Courante

### Je veux créer une API REST...

```
Utilise les skills :
1. API REST - Pour le design de l'API
2. Laravel - Pour l'implémentation
3. Security - Pour la validation
```

### Je veux créer un composant UI...

```
Utilise les skills :
1. Nuxt UI - Pour le composant de base
2. Vue.js - Pour la logique
3. HTML/CSS - Pour le styling
```

### Je veux optimiser ma base de données...

```
Utilise les skills :
1. MySQL ou PostgreSQL - Selon votre DB
2. Laravel - Pour les migrations
3. Performance - Pour les indexes
```

---

## 🔍 Recherche par Mots-Clés

| Mot-Clé | Skill à Utiliser |
|----------|----------------|
| "migration Laravel" | Laravel |
| "composant Nuxt" | Nuxt UI |
| "Vue ref reactive" | Vue.js |
| "API endpoint" | API REST |
| "SQL query" | MySQL / PostgreSQL |
| "docker container" | Docker |
| "conventional commit" | Git |
| "test Pest" | Testing |
| "OWASP" | Security |
| "code review" | Code Review |

---

## 📚 Pour Aller Plus Loin

Chaque skill a une documentation complète dans `references/` :

- **overview.md** - Vue d'ensemble
- **patterns.md** - Patterns de conception
- **gotchas.md** - Erreurs à éviter
- **templates/** - Code complet à copier

---

## ⚡ Tips & Tricks

### 1. Soyez Spécifique

```
❌ "Aide-moi avec Laravel"
✅ "Crée un modèle Laravel User avec relations hasMany Post"
```

### 2. Mentionnez le Contexte

```
"Pour un blog Laravel avec Nuxt, crée un composant pour afficher la liste des articles avec pagination."
```

### 3. Demandez des Templates

```
"Montre-moi un template de form validation Laravel avec règles email, password et password_confirmation."
```

---

## 🎓 Learning Path

### Débutant

1. **Git** - Pour gérer votre code
2. **Laravel** - Votre framework principal
3. **Vue.js** - Frontend moderne
4. **MySQL** - Base de données

### Intermédiaire

1. **Nuxt UI** - Composants UI
2. **Testing** - Tests automatisés
3. **Security** - Sécurité OWASP
4. **Docker** - Conteneurisation

### Avancé

1. **GraphQL** - Alternatives REST
2. **PostgreSQL** - DB avancée
3. **Code Review** - Qualité de code
4. **Design Systems** - UI/UX cohérence

---

**Vous êtes prêt ! 🚀 Commencez à utiliser vos skills maintenant.**
