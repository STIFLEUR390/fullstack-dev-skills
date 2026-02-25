#!/bin/bash

# sync-skills.sh - Synchronise les skills vers ~/.claude/skills/
#
# Ce script copie les skills fullstack-dev-skills vers le répertoire
# des skills Claude Code personnel.

set -e

# Couleurs pour le feedback
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Répertoires
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="$HOME/.claude/skills/fullstack-dev-skills"

echo -e "${BLUE}Syncing fullstack-dev-skills${NC}"
echo "From: ${SOURCE_DIR}"
echo "To:   ${TARGET_DIR}"
echo ""

# Créer le dossier cible si nécessaire
mkdir -p "$TARGET_DIR"

# Afficher ce qui va être synchronisé
echo -e "${YELLOW}Syncing:${NC}"
echo "  - Skills (frontend, backend, database, practices, design, devops)"
echo "  - Templates et configurations"
echo ""

# Copier les skills (excluant les fichiers inutiles)
rsync -av --delete \
  --exclude='.git*' \
  --exclude='node_modules' \
  --exclude='*.log' \
  --exclude='.DS_Store' \
  --exclude='scripts/*.sh' \
  "$SOURCE_DIR/" "$TARGET_DIR/"

# Vérifier si la synchronisation a réussi
if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✓ Skills synced successfully!${NC}"
    echo ""
    echo -e "${YELLOW}Next steps:${NC}"
    echo "  1. Restart Claude Code"
    echo "  2. Skills will be available automatically"
    echo ""
    echo -e "${BLUE}Available skills:${NC}"
    echo "  - Laravel: /laravel:model, /laravel:controller, /laravel:migrate"
    echo "  - Nuxt UI: /ui:component, /ui:form, /ui:modal"
    echo "  - Vue.js: /vue:component, /vue:composable"
    echo "  - PHP: /php:class, /php:function"
else
    echo ""
    echo -e "${RED}✗ Sync failed!${NC}"
    exit 1
fi
