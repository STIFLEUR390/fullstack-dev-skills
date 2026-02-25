# Template de Skill Claude Code

Ce template définit la structure standard pour créer des skills dans ce projet.

## Structure d'un Skill

```
skills/<category>/<skill-name>/
├── SKILL.md                    # Point d'entrée (frontmatter + markdown)
├── references/                 # Documentation détaillée (chargée à la demande)
│   ├── overview.md             # Vue d'ensemble (max 200 lignes)
│   ├── patterns.md             # Patterns et anti-patterns
│   ├── gotchas.md              # Pièges courants
│   └── templates/              # Templates de code (taille illimitée)
│       ├── basic.md
│       ├── advanced.md
│       └── examples.md
└── assets/                     # Assets optionnels (diagrammes, images)
```

## Format du Frontmatter YAML

```yaml
---
name: skill-name                # Identifiant unique (lowercase-with-hyphens, max 64 chars)
description: This skill should be used when the user asks to "specific phrase 1", "specific phrase 2", "specific phrase 3". Include concrete trigger phrases. Covers [main topics].
version: 1.0.0                  # Version du skill
user-invocable: true            # Si l'utilisateur peut invoquer manuellement
category: frontend|backend|database|practices|design|devops
tags: [tag1, tag2, tag3]        # Mots-clés pour recherche sémantique
related-skills: skill-a, skill-b # Skills connexes pour délégation
references: references/overview.md, references/patterns.md # Fichiers de référence
versions:                       # Versions des bibliothèques couvertes (optionnel)
  library: X.Y.Z
  php: 8.3
license: MIT                    # Licence (par défaut: MIT)
---
```

### Champs Requis

| Champ | Type | Description |
|-------|------|-------------|
| `name` | string | Identifiant unique du skill (lowercase-with-hyphens) |
| `description` | string | Description avec trigger phrases concrètes |

### Champs Optionnels

| Champ | Type | Description |
|-------|------|-------------|
| `version` | string | Version du skill |
| `user-invocable` | boolean | Si l'utilisateur peut invoquer le skill (défaut: true) |
| `category` | enum | Catégorie: frontend, backend, database, practices, design, devops |
| `tags` | array | Mots-clés pour la recherche |
| `related-skills` | array | Skills connexes |
| `references` | array | Fichiers de référence à charger |
| `versions` | object | Versions des bibliothèques |
| `license` | string | Licence (défaut: MIT) |

## Structure du Markdown

### Section 1: Quick Start
2-3 phrases pour démarrer rapidement avec un exemple de code.

### Section 2: When to Use
Listez les situations où ce skill doit être activé :
- Types de fichiers créés/édités
- Fonctionnalités spécifiques
- Mots-clés mentionnés par l'utilisateur

### Section 3: Critical Rules
3-5 règles critiques à respecter. Format : `**Règle** - Description`

### Section 4: Reference Guide
Tableau des références avec colonnes :
- Concept/Sujet
- Lien vers le fichier de référence
- Quand le consulter

### Section 5: Quick Reference
Extraits de code pour les tâches courantes.

## Template SKILL.md Complet

```markdown
---
name: skill-name
description: This skill should be used when the user asks to "create a feature", "implement a pattern", or works with .ext files. Covers [topics].
version: 1.0.0
user-invocable: true
category: backend
tags: [tag1, tag2, tag3]
related-skills: related-skill
references: references/overview.md, references/patterns.md
---

# Skill Name

## Quick Start

[Brief description with code example]

```language
// Quick start example
example code here
```

## When to Use

Activate this skill when:
- Creating or editing [specific file types]
- Working with [specific features]
- User mentions [keywords]
- Encountering [specific errors]

## Critical Rules

1. **Rule 1** - Brief description of the rule
2. **Rule 2** - Brief description of the rule
3. **Rule 3** - Brief description of the rule

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Concept 1** | [overview.md](references/overview.md) | When starting |
| **Concept 2** | [patterns.md](references/patterns.md) | When implementing |
| **Concept 3** | [gotchas.md](references/gotchas.md) | When debugging |

### Templates

| Template | Purpose |
|----------|---------|
| [basic.md](references/templates/basic.md) | Basic usage |
| [advanced.md](references/templates/advanced.md) | Advanced patterns |

## Quick Reference

### Common Task 1

```language
// Code example for task 1
```

### Common Task 2

```language
// Code example for task 2
```

## Related Skills

- **related-skill**: Description of how it relates
```

## Guidelines pour les Description

**MAUVAIS** (trop vague) :
```yaml
description: Use this skill when working with hooks. Provides hook guidance.
```

**BON** (trigger phrases concrètes) :
```yaml
description: This skill should be used when the user asks to "create a hook", "add a PreToolUse hook", "validate tool use", "implement prompt-based hooks", or mentions hook events (PreToolUse, PostToolUse, Stop).
```

**Pattern à suivre** :
- Utiliser la troisième personne : "This skill should be used when..."
- Inclure des phrases exactes que l'utilisateur dirait
- Être spécifique et concret
- Couvrir à la fois les actions et les mentions de concepts

## Guidelines pour les Références

### overview.md
Vue d'ensemble de la technologie/ bibliothèque.
- Historique et contexte
- Concepts fondamentaux
- Cas d'usage principaux
- Max 200 lignes

### patterns.md
Patterns et anti-patterns.
- Design patterns courants
- Meilleures pratiques
- Anti-patterns à éviter
- Exemples de code

### gotchas.md
Pièges courants et erreurs fréquentes.
- Symptômes
- Causes
- Solutions
- Exemples de code incorrect/correct

### templates/
Templates de code réutilisables.
- Fichiers avec extension .md pour documentation
- Code complet et prêt à copier
- Commentaires explicatifs

## Intégration Context7

Les skills peuvent utiliser Context7 pour vérifier la documentation à jour :

```markdown
## Context7 Integration

Before implementing, verify documentation via Context7:

1. **Resolve library ID**:
   - Use `mcp__context7__resolve-library-id`
   - Example: `/laravel/framework`

2. **Query documentation**:
   - Use `mcp__context7__query-docs`
   - Example query: "How to create a controller with Form Request validation"

## Context7 is used for:
- Verifying official patterns
- Getting up-to-date API signatures
- Resolving library-specific questions

## Context7 is NOT used for:
- Web searches
- External URL fetching
- Sending code to external services
```

## Token Efficiency

- **SKILL.md**: ~300 tokens (chargement initial)
- **Chaque référence**: ~800-1500 tokens
- **Charger uniquement** les références pertinentes pour la tâche

## Checklist Avant Publication

- [ ] Frontmatter YAML valide (avec `---` délimiteurs)
- [ ] Champs `name` et `description` présents
- [ ] Description avec trigger phrases concrètes
- [ ] `name` en lowercase-with-hyphens
- [ ] Références listées existent
- [ ] Skills connexes listés existent
- [ ] Catégorie et tags appropriés
- [ ] Fichiers references/ créés si listés
- [ ] `.claude-plugin/marketplace.json` mis à jour
- [ ] `README.md` mis à jour si nécessaire
