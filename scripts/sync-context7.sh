#!/bin/bash

# sync-context7.sh - Synchronise la documentation Context7
#
# Ce script télécharge et cache la documentation des bibliothèques
# utilisées dans les skills pour un accès hors-ligne.

set -e

# Couleurs
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}Syncing Context7 documentation...${NC}"
echo ""

# Vérifier si @context7/cli est installé
if ! command -v npx &> /dev/null; then
    echo -e "${YELLOW}⚠ npx not found. Please install Node.js and npm.${NC}"
    exit 1
fi

# Liste des bibliothèques à synchroniser
LIBRARIES=(
    "/laravel/framework"
    "/nuxt/nuxt"
    "/vue/core"
    "/php/php-src"
    "/mysql/mysql-server"
    "/postgres/postgres"
)

echo "Syncing libraries:"
for lib in "${LIBRARIES[@]}"; do
    echo "  - $lib"
done
echo ""

# Synchroniser chaque bibliothèque
for lib in "${LIBRARIES[@]}"; do
    echo -e "${BLUE}Syncing $lib...${NC}"

    npx @context7/cli sync --include "$lib" 2>&1 || {
        echo -e "${YELLOW}⚠ Failed to sync $lib (may not be available yet)${NC}"
    }
done

echo ""
echo -e "${GREEN}✓ Context7 sync complete!${NC}"
echo ""
echo "Documentation is now cached locally and available offline."
echo ""
echo "To verify the cache:"
echo "  npx @context7/cli list"
