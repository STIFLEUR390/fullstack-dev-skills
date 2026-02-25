# Git - Workflows

Guide des workflows Git et stratégies de branchement.

## Feature Branch Workflow

Le workflow le plus courant pour les équipes.

### Processus

```bash
# 1. Créer une branche feature
git checkout main
git pull
git checkout -b feature/user-authentication

# 2. Travailler sur la feature
# ... faire des commits ...
git add .
git commit -m "feat: add login form"

# 3. Pusher la branche
git push -u origin feature/user-authentication

# 4. Créer une Pull Request
# Sur GitHub/GitLab, créer une PR de feature -> main

# 5. Review et modifications
# ... faire des changements suite aux reviews ...
git add .
git commit -m "fix: address review comments"
git push

# 6. Merger la PR
# Via l'interface GitHub/GitLab (merge commit ou squash)

# 7. Supprimer la branche
git checkout main
git pull
git branch -d feature/user-authentication
git push origin --delete feature/user-authentication
```

### Avantages

- **Isolation** - Chaque feature est isolée
- **Flexibilité** - Facile d'abandonner une feature
- **Review** - Les PRs facilitent la review
- **Historique propre** - Main reste toujours stable

### Règles

1. **Jamais de commits directement sur main** - Toujours créer une branche
2. **Une branche = une feature** - Garder les branches focalisées
3. **Commits fréquents** - Committer souvent mais pas de WIP
4. **Rebase avant le merge** - Synchroniser avec main régulièrement

## Git Flow Workflow

Workflow plus structuré pour les releases.

### Branches

```
main (ou master)
  ↓ Releases mergées ici
  ↓ Tags de production
develop
  ↓ Features mergées ici
feature/*          →  Nouvelles fonctionnalités
release/*          →  Préparation de release
hotfix/*           →  Corrections urgentes en production
```

### Processus Complet

```bash
# 1. Créer une branche feature depuis develop
git checkout develop
git pull
git checkout -b feature/new-feature

# 2. Travailler sur la feature
# ... commits ...
git push -u origin feature/new-feature

# 3. Merger dans develop
# PR: feature/new-feature -> develop
git checkout develop
git pull
git branch -d feature/new-feature

# 4. Créer une branche release
git checkout develop
git checkout -b release/1.0.0

# 5. Préparer la release
# ... corrections de bugs, mise à jour de version ...
git commit -m "chore: bump version to 1.0.0"
git push -u origin release/1.0.0

# 6. Merger la release dans main et develop
# PR: release/1.0.0 -> main
# PR: release/1.0.0 -> develop
git checkout main
git merge --no-ff release/1.0.0
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin main --tags

git checkout develop
git merge --no-ff release/1.0.0
git push

# 7. Hotfix si nécessaire
git checkout main
git checkout -b hotfix/critical-bug
# ... correction ...
git checkout main
git merge --no-ff hotfix/critical-bug
git tag -a v1.0.1 -m "Hotfix version 1.0.1"
git push origin main --tags

git checkout develop
git merge --no-ff hotfix/critical-bug
git push
```

### Avantages

- **Gestion de releases** - Parfait pour les releases planifiées
- **Hottracking** - Facile de gérer les corrections urgentes
- **Développement parallèle** - Plusieurs features en même temps

### Inconvénients

- **Complexité** - Plus de branches à gérer
- **Overhead** - Peut être lourd pour les petits projets

## GitHub Flow

Workflow simplifié pour déploiement continu.

### Processus

```bash
# 1. Créer une branche depuis main
git checkout main
git pull
git checkout -b feature/new-feature

# 2. Travailler et committer
git add .
git commit -m "feat: add new feature"

# 3. Pusher et créer une PR
git push -u origin feature/new-feature

# 4. Review et discussion
# Sur GitHub, revoir la PR

# 5. Déployer en pré-production (optionnel)
# GitHub Actions peut déployer automatiquement

# 6. Merger dans main après approbation
# Via l'interface GitHub

# 7. Déployer en production immédiatement
# GitHub Actions peut déployer automatiquement
```

### Règles

1. **Main est toujours déployable** - Ne rien mergé si cassé
2. **Branches courtes** - Les features ne durent que quelques jours
3. **Déploiement continu** - Chaque merge dans main va en production
4. **Pull Requests** - Toutes les modifications passent par des PRs

## Trunk-Based Development

Tous les développeurs travaillent sur trunk (main).

### Processus

```bash
# Tous travaillent sur main ou des branches très courtes

# 1. Créer une branche feature
git checkout main
git checkout -b feature/small-change

# 2. Faire les changements (max quelques heures)
git add .
git commit -m "feat: add small change"

# 3. Rebase sur main et merger
git checkout main
git pull
git checkout feature/small-change
git rebase main
git checkout main
git merge --ff-only feature/small-change
git push

# 4. Supprimer la branche
git branch -d feature/small-change
```

### Règles

1. **Branches courtes** - Maximum quelques heures ou 1 jour
2. **Pas de longues features** - Tout doit être petit
3. **Feature flags** - Utiliser des flags pour les features inachevées
4. **CI/CD** - Tests automatisés obligatoires

### Avantages

- **Pas de merge hell** - Les branches fusionnent souvent
- **Historique linéaire** - Facile à comprendre
- **Intégration continue** - Toujours intégrable

## Rebase vs Merge

### Merge

```bash
# Crée un merge commit
git checkout main
git merge feature-branch

# Historique:
# * abc123 (HEAD -> main) Merge branch 'feature-branch'
# |\
# | * def456 (feature-branch) Feature work
# * | ghi789 Main work
# |/
# * jkl012 Previous commit
```

**Quand utiliser :**
- Préservation de l'historique complet
- Travail d'équipe visible
- Branches publiques (jamais rebase)

### Rebase

```bash
# Réécrit l'historique
git checkout feature-branch
git rebase main

# Historique:
# * abc123 (feature-branch) Feature work
# * def456 Main work
# * ghi789 Previous commit
```

**Quand utiliser :**
- Branches privées (pas encore partagées)
- Historique linéaire souhaité
- Avant un merge dans main

### Bonnes Pratiques

```bash
# Rebase interactif pour nettoyer
git rebase -i HEAD~5
# Commandes: pick, reword, edit, squash, drop, fixup

# Rebase avant de merger
git checkout feature-branch
git fetch origin
git rebase origin/main
git push origin feature-branch --force-with-lease

# JAMAIS rebase des branches publiées
# ❌ git rebase origin/main (sur main partagée)
# ❌ git push --force (sans --force-with-lease)
```

## Résolution de Conflits

### Quand un conflit arrive

```bash
# Lors d'un merge/rebase
git checkout main
git merge feature-branch
# CONFLIT (content): Merge conflict in file.txt

# ou lors d'un rebase
git checkout feature-branch
git rebase main
# CONFLIT (content): Merge conflict in file.txt
```

### Étapes de résolution

```bash
# 1. Voir les conflits
git status
# both modified:   file.txt

# 2. Ouvrir le fichier
# file.txt contient:
# <<<<<<< HEAD
# Code de main
# =======
# Code de feature
# >>>>>>> feature-branch

# 3. Résoudre manuellement
# Choisir, modifier, ou combiner le code
# Supprimer les marqueurs

# 4. Marquer comme résolu
git add file.txt

# 5. Continuer
git merge --continue    # Pour un merge
git rebase --continue   # Pour un rebase

# OU annuler
git merge --abort      # Annuler le merge
git rebase --abort     # Annuler le rebase
```

### Outils de fusion

```bash
# Utiliser un outil de merge
git mergetool

# Configurer l'outil
git config --global merge.tool vscode
git config --global mergetool.vscode.cmd 'code --wait $MERGED'
```

## Stratégies de Merge

### Fast-Forward

```bash
# Quand main n'a pas changé
git checkout main
git merge --ff-only feature-branch

# Historique linéaire
```

### No Fast-Forward

```bash
# Toujours créer un merge commit
git checkout main
git merge --no-ff feature-branch

# Historique montre la branche
```

### Squash

```bash
# Écraser tous les commits en un seul
git checkout main
git merge --squash feature-branch
git commit -m "feat: complete feature"

# Un seul commit dans main
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les commandes de base
- Voir [conventional-commits.md](conventional-commits.md) pour le format des messages
