# Guide d'Installation - Fullstack Dev Skills

Guide complet pour installer et configurer les skills Claude Code Fullstack Dev Skills.

---

## Prérequis

- **Claude Code** installé (v1.0+)
- **Git** pour cloner le dépôt
- **Accès** à `~/.claude/skills/`

---

## Méthode 1 : Installation Automatisée (Recommandée)

### Étape 1 : Cloner le dépôt

```bash
# Cloner dans le répertoire de votre choix
cd ~
git clone https://github.com/herold18/fullstack-dev-skills.git claude-skills/fullstack-dev-skills
cd claude-skills/fullstack-dev-skills
```

### Étape 2 : Synchroniser les skills

```bash
# Exécuter le script de synchronisation
./scripts/sync-skills.sh
```

Ce script :
- ✅ Copie tous les skills vers `~/.claude/skills/fullstack-dev-skills/`
- ✅ Copie le marketplace.json
- ✅ Crée les liens nécessaires

### Étape 3 : Vérifier l'installation

```bash
# Lancer la validation
./scripts/validate-skills.sh
```

Résultat attendu :
```
====================
✓ All validations passed!
```

### Étape 4 : Redémarrer Claude Code

```bash
# Quitter et relancer Claude Code
# Ou : Cmd/Ctrl + Shift + P → "Reload Window"
```

---

## Méthode 2 : Installation Manuelle

### Étape 1 : Créer le répertoire

```bash
mkdir -p ~/.claude/skills/fullstack-dev-skills
```

### Étape 2 : Copier les fichiers

```bash
# Copier tous les skills
cp -r ~/claude-skills/fullstack-dev-skills/skills/* ~/.claude/skills/fullstack-dev-skills/

# Copier le marketplace
cp ~/claude-skills/fullstack-dev-skills/.claude-plugin/marketplace.json ~/.claude/skills/fullstack-dev-skills/
```

### Étape 3 : Vérifier

```bash
ls ~/.claude/skills/fullstack-dev-skills/
# Devrait afficher : backend/, frontend/, database/, etc.
```

---

## Méthode 3 : Installation via Symbolic Link

### Pour les développeurs qui veulent contribuer

```bash
# Créer le lien symbolique
ln -s ~/claude-skills/fullstack-dev-skills/skills ~/.claude/skills/fullstack-dev-skills
```

Avantage : Les modifications sont immédiatement disponibles !

---

## Vérification de l'Installation

### Liste des skills installés

```bash
ls ~/.claude/skills/fullstack-dev-skills/
```

Devrait afficher :
```
api/              graphql/          nativephp/        testing/
ci-cd/            html-css/         nuxt-ui/          tauri/
code-review/      laravel/          php/              vue-js/
debug/            postgresql/       redis/
design-systems/   docker/           docker-compose/
documentation/    error-resolution/ security/
git/              mysql/            api-testing/
searxng/
```

### Test depuis Claude Code

Dans Claude Code, essayez :

```
"Create a Laravel model for User with name and email"
```

Claude devrait activer le skill Laravel automatiquement.

---

## Configuration Marketplace

### Emplacement du fichier

Le fichier `marketplace.json` doit être à :

```
~/.claude/skills/fullstack-dev-skills/marketplace.json
```

### Contenu

```json
{
  "name": "fullstack-dev-skills",
  "owner": {
    "name": "herold",
    "email": "herold@example.com"
  },
  "metadata": {
    "description": "Comprehensive Claude Code skills...",
    "version": "1.0.0"
  },
  "plugins": [
    // ... 27 skills
  ]
}
```

---

## Configuration MCP (Optionnel)

Les skills fonctionnent **sans MCP**, mais vous pouvez configurer Context7 pour une documentation à jour.

### Installer Context7 MCP

```bash
# Via npx
npx @context7/cli install

# Ou via npm global
npm install -g @context7/cli
```

### Configurer .mcp.json

Le fichier `.mcp.json` est déjà inclus dans le projet :

```json
{
  "mcpServers": {
    "context7": {
      "command": "npx",
      "args": ["@context7/cli", "serve"]
    }
  }
}
```

---

## Mise à Jour

### Mettre à jour les skills

```bash
cd ~/claude-skills/fullstack-dev-skills
git pull origin main
./scripts/sync-skills.sh
```

### Mettre à jour un skill spécifique

```bash
git pull origin main
./scripts/sync-skills.sh
```

---

## Désinstallation

```bash
# Supprimer les skills
rm -rf ~/.claude/skills/fullstack-dev-skills

# Supprimer le dépôt cloné (optionnel)
rm -rf ~/claude-skills/fullstack-dev-skills
```

---

## Résolution de Problèmes

### Skills non détectés

**Symptôme** : Claude Code ne voit pas les skills

**Solutions** :
```bash
# Vérifier le chemin
ls ~/.claude/skills/fullstack-dev-skills/

# Vérifier marketplace.json
cat ~/.claude/skills/fullstack-dev-skills/marketplace.json | jq .

# Redémarrer Claude Code complètement
killall "Claude Code"  # macOS
# Ou fermez totalement et relancez
```

### Erreur de validation

**Symptôme** : `validate-skills.sh` affiche des erreurs

**Solutions** :
```bash
# Vérifier que tous les fichiers référencés existent
./scripts/validate-skills.sh --verbose

# Si fichier manquant, créer ou corriger la référence
# dans SKILL.md du skill concerné
```

### Permissions refusées

```bash
# Rendre les scripts exécutables
chmod +x scripts/*.sh
```

### Path incorrect

```bash
# Vérifier votre HOME directory
echo $HOME

# Ajuster le chemin si nécessaire
export HOME=~/your-actual-home
```

---

## Structure Finale

Après installation, vous devriez avoir :

```
~/.claude/skills/fullstack-dev-skills/
├── marketplace.json              # Manifeste des 27 skills
├── api/                          # REST API skill
├── ci-cd/                        # CI/CD skill
├── code-review/                  # Code Review skill
├── debug/                        # Debug skill
├── design-systems/               # Design Systems skill
├── documentation/                # Documentation skill
├── docker/                       # Docker skill
├── docker-compose/               # Docker Compose skill
├── error-resolution/             # Error Resolution skill
├── git/                          # Git skill
├── graphql/                      # GraphQL skill
├── html-css/                     # HTML/CSS skill
├── laravel/                      # Laravel skill
├── mysql/                        # MySQL skill
├── nativephp/                    # NativePHP skill
├── nuxt-ui/                      # Nuxt UI skill
├── php/                          # PHP skill
├── postgresql/                   # PostgreSQL skill
├── redis/                        # Redis skill
├── searxng/                      # SearXNG skill
├── security/                     # Security skill
├── shadcn-vue/                   # shadcn-vue skill
├── tauri/                        # Tauri skill
├── testing/                      # Testing skill
├── api-testing/                  # API Testing skill
└── vue-js/                       # Vue.js skill
```

---

## Support

Pour toute question ou problème :

1. Vérifier le [README.md](../README.md)
2. Consulter [SKILL-TEMPLATE.md](SKILL-TEMPLATE.md)
3. Ouvrir une issue sur GitHub

---

**Version** : 1.0.0
**Date** : 2025-02-25
