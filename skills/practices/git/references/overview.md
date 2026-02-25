# Git - Vue d'Ensemble

Guide des fondamentaux Git pour le contrôle de version distribué.

## Concepts de Base

### Qu'est-ce que Git ?

Git est un système de contrôle de version distribué qui permet de :
- Suivre les changements dans le code
- Revenir aux versions précédentes
- Travailler en équipe sans conflits
- Expérimenter sans risque

### Architecture

```
Working Directory   →   Staging Area   →   Repository
(Dossier local)        (Index)            (Local .git)
     ↓                       ↓                    ↓
   git add              git commit          git push
                                                ↓
                                          Remote Repository
                                            (GitHub/GitLab)
```

## Commandes Essentielles

### Configuration Initiale

```bash
# Configuration utilisateur (une seule fois)
git config --global user.name "Your Name"
git config --global user.email "you@example.com"

# Éditeur par défaut
git config --global core.editor "code --wait"

# Branche principale
git config --global init.defaultBranch main

# Configuration par projet
cd mon-projet/
git config user.name "Your Name"
git config user.email "you@example.com"
```

### Démarrer un Projet

```bash
# Initialiser un nouveau dépôt
git init

# Cloner un dépôt existant
git clone https://github.com/user/repo.git
git clone git@github.com:user/repo.git

# Cloner dans un dossier spécifique
git clone https://github.com/user/repo.git mon-dossier
```

### Cycle de Travail de Base

```bash
# 1. Vérifier l'état
git status

# 2. Ajouter des fichiers au staging
git add file.txt              # Fichier spécifique
git add .                     # Tous les fichiers modifiés
git add *.js                  # Tous les fichiers JS
git add -A                    # Tous les fichiers (y compris supprimés)

# 3. Commiter les changements
git commit -m "message"
git commit -m "feat: add user authentication"

# 4. Envoyer vers le distant
git push
git push origin main
```

## Branches

### Création et Gestion

```bash
# Créer une nouvelle branche
git branch feature-nouvelle-fonctionnalite
git checkout -b feature-nouvelle-fonctionnalite  # Créer et switcher

# Switcher entre branches
git branch                            # Lister les branches
git branch -a                         # Toutes les branches (y compris remote)
git branch -r                         # Branches distantes uniquement
git checkout main                      # Changer de branche
git switch feature-branche             # Nouvelle syntaxe (Git 2.23+)

# Renommer une branche
git branch -m ancien-nom nouveau-nom

# Supprimer une branche
git branch -d feature-terminee        # Supprimer locale (si mergée)
git branch -D feature-forcee          # Supprimer locale (forcé)
git push origin --delete feature-branche  # Supprimer distante
```

### Comparaison de Branches

```bash
# Voir les différences
git diff main                      # Diff avec main
git diff origin/main               # Diff avec remote main
git diff feature-a feature-b       # Diff entre deux branches

# Voir ce qui est dans une branche mais pas dans l'autre
git log main..feature              # Commits dans feature mais pas dans main
git log feature..main              # Commits dans main mais pas dans feature
```

## Historique et Logs

```bash
# Voir l'historique
git log                           # Historique complet
git log --oneline                 # Une ligne par commit
git log --oneline -10             # 10 derniers commits
git log --graph --all             # Graphique des branches
git log --author="John"           # Commits d'un auteur

# Historique avec fichier
git log --follow file.txt         # Historique d'un fichier (incluant renommages)
git log --patch                   # Avec les diff

# Fichiers modifiés dans un commit
git show <commit-hash>            # Détails d'un commit
git show HEAD~1                   # Dernier commit
git show HEAD~2:path/to/file      # Fichier à un commit donné
```

## Diff

```bash
# Voir les changements non commités
git diff                         # Changements non staged
git diff --staged                # Changements staged
git diff HEAD                    # Tous les changements (staged + unstaged)

# Diff avec fichier spécifique
git diff file.txt
git diff --staged file.txt

# Diff entre branches
git diff main feature
git diff origin/main..HEAD

# Diff avec un commit
git diff HEAD~1                   # Diff avec le commit précédent
git diff <commit-hash>           # Diff avec un commit spécifique
```

## Stash

```bash
# Stasher les changements temporaires
git stash                        # Stasher les changements
git stash save "message"         # Avec un message
git stash list                   # Lister les stashs
git stash show                   # Voir le contenu
git stash show stash@{0}         # Voir un stash spécifique

# Restaurer un stash
git stash pop                    # Appliquer et supprimer
git stash apply                  # Appliquer sans supprimer
git stash apply stash@{1}        # Appliquer un stash spécifique

# Supprimer un stash
git stash drop                   # Supprimer le dernier
git stash drop stash@{1}         # Supprimer un stash spécifique
git stash clear                  # Supprimer tous les stashs
```

## Annuler des Changements

```bash
# Annuler des changements dans le working directory
git restore file.txt             # Restaurer un fichier
git restore .                    # Restaurer tous les fichiers
git checkout -- file.txt         # Ancienne syntaxe

# Unstage des fichiers
git restore --staged file.txt    # Unstage
git reset HEAD file.txt          # Ancienne syntaxe

# Annuler des commits
git commit --amend               # Modifier le dernier commit
git reset --soft HEAD~1          # Annuler commit, garder changements staged
git reset HEAD~1                 # Annuler commit, garder changements unstaged
git reset --hard HEAD~1          # Annuler commit et changements (DANGER!)

# Revenir à un commit
git revert <commit-hash>         # Nouveau commit qui annule
git checkout <commit-hash>       # Aller à un commit (detached HEAD)
```

## Remote

```bash
# Voir les remotes
git remote -v

# Ajouter un remote
git remote add origin https://github.com/user/repo.git

# Changer l'URL du remote
git remote set-url origin git@github.com:user/repo.git

# Supprimer un remote
git remote remove origin

# Récupérer les changements
git fetch origin                 # Récupérer sans merger
git pull origin main             # Récupérer et merger
git pull --rebase origin main    # Récupérer et rebase

# Envoyer les changements
git push                         # Pusher la branche courante
git push origin main             # Pusher vers main
git push -u origin feature       # Pusher et set upstream
git push --all                   # Pusher toutes les branches
git push --tags                  # Pusher tous les tags
```

## Tags

```bash
# Créer des tags
git tag v1.0.0                   # Tag léger
git tag -a v1.0.0 -m "Version 1.0.0"  # Tag annoté

# Voir les tags
git tag                          # Lister les tags
git show v1.0.0                  # Voir les détails d'un tag

# Pusher des tags
git push origin v1.0.0           # Pusher un tag
git push --tags                  # Pusher tous les tags

# Supprimer des tags
git tag -d v1.0.0                # Supprimer local
git push origin --delete v1.0.0  # Supprimer distant
```

## Ignorer des Fichiers

```gitignore
# .gitignore

# Dépendances
node_modules/
vendor/
__pycache__/

# Environnement
.env
.env.local
.env.*.local

# Logs
*.log
npm-debug.log*
yarn-debug.log*

# OS
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
*.swp
*.swo

# Build
dist/
build/
public/build/

# Temporary
*.tmp
.cache/
```

```bash
# Voir ce qui est ignoré
git check-ignore -v file.txt
git status --ignored             # Voir les fichiers ignorés
```

## Aliases Utiles

```bash
# Créer des alias
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.ci commit
git config --global alias.st status
git config --global alias.unstage 'reset HEAD --'
git config --global alias.last 'log -1 HEAD'
git config --global alias.visual 'log --pretty=format:"%h %s" --graph'
```

## Prochaines Étapes

- Voir [workflows.md](workflows.md) pour les workflows Git
- Voir [conventional-commits.md](conventional-commits.md) pour le format des messages
