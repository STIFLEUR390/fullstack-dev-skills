# Error Resolution - Vue d'Ensemble

Résolution d'erreurs avec analyse contextuelle et capacité de poser des questions.

## Processus de Résolution

```
┌─────────────────────────────────────────────────────────────┐
│                  1. Analyser l'erreur                        │
│  - Message d'erreur complet                                 │
│  - Stack trace                                             │
│  - Contexte (code, versions)                               │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                  2. Poser des questions (si nécessaire)      │
│  - Quelles actions ont été effectuées ?                   │
│  - Est-ce reproductible ?                                  │
│  - Quels sont les derniers changements ?                   │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                  3. Identifier la cause racine              │
│  - Analyser la stack trace                                 │
│  - Chercher dans les logs                                  │
│  - Vérifier les données                                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                  4. Proposer des solutions                  │
│  - Correction immédiate                                    │
│  - Solutions alternatives                                  │
│  - Prévention pour le futur                                │
└─────────────────────────────────────────────────────────────┘
```

## Types d'Erreurs

### Erreurs de Syntaxe

```
PHP: Parse error: syntax error
JS: SyntaxError: Unexpected token
Rust: expected identifier, found ...
```

**Solution**: Corriger la syntaxe indiquée par le message.

### Erreurs de Type

```
PHP: TypeError: Argument X must be of type Y
JS: TypeError: X is not a function
Rust: expected Type, found OtherType
```

**Solution**: Vérifier les types, utiliser le bon type.

### Erreurs de Référence

```
PHP: Error: Class 'X' not found
JS: ReferenceError: X is not defined
Rust: use of undeclared variable
```

**Solution**: Importer ou définir la référence manquante.

### Erreurs de Logique

```
Unexpected behavior without error message
```

**Solution**: Debugging avec logs pour suivre l'exécution.

### Erreurs d'Environnement

```
Connection refused
File not found
Permission denied
```

**Solution**: Vérifier la configuration, les permissions.

## Questions Fréquentes

Le skill peut poser :

- **Quel est le message d'erreur complet ?**
- **Quelle action avez-vous effectuée ?**
- **Quelle est votre configuration (versions) ?**
- **Est-ce reproductible ? Comment ?**
- **Quels sont les derniers changements ?**
- **Que vous attendiez-vous vs qu'avez-vous obtenu ?**

## Ressources

- **Common Errors** : [common-errors.md](common-errors.md) - Erreurs fréquentes et solutions
- **Debug Skill** : Pour des techniques de debugging approfondies
