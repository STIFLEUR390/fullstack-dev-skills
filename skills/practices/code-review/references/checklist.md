# Code Review - Checklist

Liste complète de vérification pour les revues de code.

## Fonctionnalité

### Implémentation
- [ ] La fonctionnalité implémente-t-elle les requirements ?
- [ ] Les cas limites (edge cases) sont-ils gérés ?
- [ ] Les codes d'erreur sont-ils appropriés ?
- [ ] Les messages d'erreur sont-ils clairs et utiles ?
- [ ] La logique métier est-elle correcte ?

### Tests
- [ ] Des tests sont-ils inclus ?
- [ ] Les tests couvrent-ils le happy path ?
- [ ] Les tests couvrent-ils les edge cases ?
- [ ] Les tests sont-ils lisibles et maintenus ?
- [ ] Les tests passent-ils tous localement ?

## Qualité du Code

### Lisibilité
- [ ] Le code est-il auto-documenté (noms clairs) ?
- [ ] Les fonctions sont-elles courtes (< 50 lignes) ?
- [ ] Les classes sont-elles focalisées (single responsibility) ?
- [ ] La complexité cyclomatique est-elle raisonnable ?
- [ ] Les commentaires expliquent-ils le POURQUOI, pas le QUOI ?

### Conventions
- [ ] Le code suit-il les conventions du projet ?
- [ ] Le style est-il cohérent avec le reste de la codebase ?
- [ ] Les nommages sont-ils cohérents ?
- [ ] Les formats sont-ils respectés (PSR, ESLint, etc.) ?

### Duplication
- [ ] Y a-t-il de la duplication de code ?
- [ ] La duplication peut-elle être extraite ?
- [ ] Les patterns sont-ils cohérents avec le reste ?

## Architecture

### Structure
- [ ] Le code est-il au bon endroit (controller/model/service) ?
- [ ] Les dépendances sont-elles bien gérées ?
- [ ] L'architecture est-elle cohérente avec le reste ?
- [ ] Les couches sont-elles bien séparées ?

### Design Patterns
- [ ] Les patterns utilisés sont-ils appropriés ?
- [ ] Le code est-il testable ?
- [ ] Les dépendances sont-elles injectées ?
- [ ] Les interfaces sont-elles bien définies ?

## Sécurité

### Validation
- [ ] Toutes les entrées utilisateur sont-elles validées ?
- [ ] La validation est-elle au bon endroit (Form Request) ?
- [ ] Les types sont-ils vérifiés ?
- [ ] Les tailles/limites sont-elles vérifiées ?

### Autorisation
- [ ] Les permissions sont-elles vérifiées ?
- [ ] Les policies sont-elles utilisées ?
- [ ] L'authentification est-elle vérifiée ?
- [ ] Les scopes sont-ils respectés ?

### Données Sensibles
- [ ] Les mots de passe sont-ils hashés ?
- [ ] Les secrets sont-ils dans les env variables ?
- [ ] Les logs ne contiennent pas de données sensibles ?
- [ ] Les données sont-elles chiffrées si nécessaire ?

### SQL Injection & XSS
- [ ] Les requêtes utilisent-elles des paramètres ?
- [ ] Les sorties sont-elles échappées ?
- [ ] Les entrées utilisateur sont-elles sanitizées ?

## Performance

### Requêtes
- [ ] Y a-t-il des requêtes N+1 ?
- [ ] Les index sont-ils utilisés ?
- [ ] Les eager loading sont-ils utilisés ?
- [ ] Les requêtes sont-elles optimisées (limit, etc.) ?

### Algorithmes
- [ ] La complexité temporelle est-elle acceptable ?
- [ ] La complexité spatiale est-elle acceptable ?
- [ ] Les algorithmes sont-ils appropriés pour le volume ?

### Caching
- [ ] Le caching est-il utilisé si approprié ?
- [ ] Le cache est-il invalidé correctement ?
- [ ] Les clés de cache sont-elles cohérentes ?

### Ressources
- [ ] Les connexions sont-elles bien gérées ?
- [ ] Les fichiers sont-ils bien fermés ?
- [ ] La mémoire est-elle bien gérée ?

## Tests

### Couverture
- [ ] Le code nouveau est testé ?
- [ ] Les edge cases sont testés ?
- [ ] Les erreurs sont testées ?
- [ ] La couverture est-elle suffisante ?

### Qualité des Tests
- [ ] Les tests sont-ils indépendants ?
- [ ] Les tests sont-ils rapides ?
- [ ] Les tests sont-ils lisibles ?
- [ ] Les tests sont-ils maintenus ?

## Documentation

### Code
- [ ] Le code complexe est-il commenté ?
- [ ] Les fonctions publiques sont-elles documentées ?
- [ ] Les paramètres sont-ils documentés ?
- [ ] Les valeurs de retour sont-elles documentées ?

### API
- [ ] Les changements d'API sont-ils documentés ?
- [ ] Les breaking changes sont-ils documentés ?
- [ ] Les exemples d'utilisation sont-ils fournis ?

### Readme/Changelog
- [ ] Le README est-il mis à jour ?
- [ ] Le CHANGELOG est-il mis à jour ?
- [ ] Les nouvelles features sont-elles documentées ?

## Laravel Spécifique

### Contrôleurs
- [ ] Le contrôleur est-il fin (thin controller) ?
- [ ] La logique métier est-elle déléguée ?
- [ ] Les Form Requests sont-elles utilisées ?
- [ ] Les API Resources sont-elles utilisées ?

### Modèles
- [ ] Les attributs sont-ils définis (fillable/guarded) ?
- [ ] Les casts sont-ils définis ?
- [ ] Les relations sont-elles définies ?
- [ ] Les scopes sont-ils utilisés ?

### Migrations
- [ ] Les migrations sont-elles réversibles ?
- [ ] Les index sont-ils définis ?
- [ ] Les types sont-ils appropriés ?
- [ ] Les clés étrangères sont-elles définies ?

### Routes
- [ ] Les routes sont-elles nommées ?
- [ ] Les middlewares sont-ils appropriés ?
- [ ] Le regroupement est-il cohérent ?

## Vue/Nuxt Spécifique

### Composants
- [ ] Le composant est-il petit et focalisé ?
- [ ] Les props sont-elles typées ?
- [ ] Les emits sont-ils définis ?
- [ ] Les composables sont-ils utilisés ?

### Réactivité
- [ ] Les refs sont utilisées correctement ?
- [ ] Le .value est utilisé correctement ?
- [ ] Les computed sont utilisés pour les valeurs dérivées ?
- [ ] Les watchs ont-ils des immediate si nécessaire ?

### Performance
- [ ] Les composants sont-ils chargés paresseusement ?
- [ ] v-if vs v-show est-il approprié ?
- [ ] :key est-il utilisé correctement dans v-for ?
- [ ] Les gros listes utilisent-elles virtualization ?

## Conformité

### Git
- [ ] Les commits suivent-ils les conventional commits ?
- [ ] Les messages sont-ils clairs ?
- [ ] La branche est-elle à jour avec main ?
- [ ] Les conflits sont-ils résolus ?

### CI/CD
- [ ] Les tests passent-ils dans CI ?
- [ ] La build passe-t-elle ?
- [ ] Le linting passe-t-il ?
- [ ] La couverture est-elle suffisante ?

### Legal
- [ ] Les licences sont-elles respectées ?
- [ ] Les dépendances sont-elles autorisées ?
- [ ] Les données personnelles sont-elles gérées correctement ?

## Comment Laisser un Feedback

### Structure du Commentaire

```
**[Type]** Description du problème.

**Pourquoi**: Explication de pourquoi c'est un problème.

**Suggestion**: Proposition d'amélioration (optionnel).

**Exemple**:
\`\`\`
// Code corrigé
\`\`\`
```

### Types de Commentaires

| Type | Quand | Exemple |
|------|-------|---------|
| `[STYLE]` | Préférence de style | `Style: Renommer pour cohérence` |
| `[NIT]` | Petit détail | `Nit: Espace manquant` |
| `[DESIGN]` | Question de design | `Design: Pourquoi pas composable ?` |
| `[PERF]` | Performance | `Perf: Requête N+1 détectée` |
| `[SECURITY]` | Sécurité (bloquant) | `Security: Validation manquante` |
| `[BUG]` | Bug potentiel (bloquant) | `Bug: Off-by-one error` |
| `[ISSUE]` | Problème à corriger | `Issue: Variable non définie` |

## Priorité

### Bloquant (Must Fix)
- Failles de sécurité
- Bugs qui cassent la fonctionnalité
- Problèmes de performance majeurs
- Violations des normes légales

### Important (Should Fix)
- Bugs mineurs
- Problèmes de performance modérés
- Manque de tests critiques

### Optionnel (Nice to Have)
- Suggestions de style
- Optimisations mineures
- Améliorations de documentation

## Après la Review

### Pour l'Auteur
- [ ] Répondre à tous les commentaires
- [ ] Faire les changements demandés
- [ ] Pousser les corrections
- [ ] Demander une re-review si nécessaire

### Pour le Reviewer
- [ ] Vérifier que les changements sont faits
- [ ] Approuver si tout est bon
- [ ] Clarifier si nécessaire
- [ ] Merci pour le travail !

## Template de Commentaire de Review

```markdown
## Résumé
[Bref résumé de la PR]

## Points Positifs
- [Points spécifiques que vous avez aimés]

## Points à Améliorer

### Bloquant (Must Fix)
- [ ] [Point 1]
- [ ] [Point 2]

### Important (Should Fix)
- [ ] [Point 1]

### Optionnel (Nice to Have)
- [ ] [Point 1]

## Questions
- [Questions sur le code ou les décisions]

## Décision
- [ ] **Approve** - Prêt à merger
- [ ] **Request Changes** - Corrections nécessaires
- [ ] **Comment** - Questions seulement
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de review
- Voir [feedback.md](feedback.md) pour les exemples de feedback
