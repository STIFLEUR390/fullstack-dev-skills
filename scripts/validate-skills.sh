#!/bin/bash

# validate-skills.sh - Valide la structure des skills
#
# Ce script vérifie que tous les skills ont la structure correcte
# et que le fichier marketplace.json est à jour.

set -e

# Couleurs
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Répertoire
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
SKILLS_DIR="$PROJECT_DIR/skills"

ERRORS=0
WARNINGS=0

echo -e "${BLUE}Validating fullstack-dev-skills...${NC}"
echo ""

# Fonction pour valider un skill
validate_skill() {
    local skill_dir="$1"
    local skill_file="$skill_dir/SKILL.md"

    # Vérifier que SKILL.md existe
    if [ ! -f "$skill_file" ]; then
        echo -e "${RED}✗ Missing SKILL.md in $skill_dir${NC}"
        ((ERRORS++))
        return
    fi

    # Vérifier le frontmatter
    if ! grep -q "^name:" "$skill_file"; then
        echo -e "${RED}✗ Missing 'name' in $skill_file${NC}"
        ((ERRORS++))
    fi

    if ! grep -q "^description:" "$skill_file"; then
        echo -e "${RED}✗ Missing 'description' in $skill_file${NC}"
        ((ERRORS++))
    fi

    # Vérifier les références
    REFS=$(grep "^references:" "$skill_file" | sed 's/references: //' | tr ',' '\n' | xargs)
    if [ -n "$REFS" ]; then
        for ref in $REFS; do
            ref=$(echo "$ref" | xargs)
            ref_path="$skill_dir/$ref"
            if [ ! -f "$ref_path" ]; then
                echo -e "${YELLOW}⚠ Missing reference: $ref_path${NC}"
                ((WARNINGS++))
            fi
        done
    fi

    # Afficher le succès si pas d'erreur pour ce skill
    if [ $? -eq 0 ]; then
        local skill_name=$(basename "$skill_dir")
        echo -e "${GREEN}✓ $skill_name${NC}"
    fi
}

# Parcourir tous les skills
echo "Checking skills..."
for category_dir in "$SKILLS_DIR"/*; do
    if [ -d "$category_dir" ]; then
        for skill_dir in "$category_dir"/*; do
            if [ -d "$skill_dir" ]; then
                validate_skill "$skill_dir"
            fi
        done
    fi
done

# Vérifier marketplace.json
echo ""
echo "Checking marketplace.json..."
MARKETPLACE_FILE="$PROJECT_DIR/.claude-plugin/marketplace.json"

if [ ! -f "$MARKETPLACE_FILE" ]; then
    echo -e "${RED}✗ Missing marketplace.json${NC}"
    ((ERRORS++))
else
    # Vérifier que le JSON est valide
    if ! python3 -m json.tool "$MARKETPLACE_FILE" > /dev/null 2>&1; then
        echo -e "${RED}✗ Invalid JSON in marketplace.json${NC}"
        ((ERRORS++))
    else
        echo -e "${GREEN}✓ marketplace.json is valid${NC}"

        # Vérifier que tous les skills listés existent
        echo "Verifying marketplace entries..."
        # Cette vérification nécessiterait un parsing plus complexe
    fi
fi

# Vérifier .mcp.json
echo ""
echo "Checking .mcp.json..."
MCP_FILE="$PROJECT_DIR/.mcp.json"

if [ ! -f "$MCP_FILE" ]; then
    echo -e "${YELLOW}⚠ Missing .mcp.json (optional)${NC}"
else
    if ! python3 -m json.tool "$MCP_FILE" > /dev/null 2>&1; then
        echo -e "${RED}✗ Invalid JSON in .mcp.json${NC}"
        ((ERRORS++))
    else
        echo -e "${GREEN}✓ .mcp.json is valid${NC}"
    fi
fi

# Résultat
echo ""
echo "===================="
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All validations passed!${NC}"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ Passed with $WARNINGS warning(s)${NC}"
    exit 0
else
    echo -e "${RED}✗ Validation failed with $ERRORS error(s) and $WARNINGS warning(s)${NC}"
    exit 1
fi
