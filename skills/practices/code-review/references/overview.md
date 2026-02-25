# Code Review - Vue d'Ensemble

Guide pour des revues de code efficaces et constructives.

## Objectifs du Code Review

### Pourquoi faire des reviews ?

- **Qualité du code** - Trouver les bugs avant la production
- **Apprentissage** - Partager les connaissances dans l'équipe
- **Cohérence** - Maintenir un style uniforme
- **Documentation** - Comprendre les changements du système
- **Collaboration** - Renforcer la culture d'équipe

### Ce n'est pas...

- Une correction grammaticale
- Une critique personnelle
- Un examen de perfection
- Une compétition

## Processus de Review

### Avant la Review

```bash
# 1. Mettre à jour sa branche
git checkout feature-branch
git fetch origin
git rebase origin/main

# 2. Résoudre les conflits si nécessaire
git rebase --continue

# 3. Lancer les tests
pnpm test
pnpm lint

# 4. Créer la PR
git push origin feature-branch
```

### Pendant la Review

1. **Lire la description** - Comprendre le but de la PR
2. **Regarder les changements** - Voir les fichiers modifiés
3. **Tester localement** - Pousser et tester si possible
4. **Laisser des commentaires** - Être constructif et précis

### Après la Review

1. **Discuter** - Répondre aux questions et clarifications
2. **Modifier** - Faire les changements demandés
3. **Re-review** - Vérifier que les changements sont bons
4. **Approuver** - Donner le feu vert

## Ce qu'il faut vérifier

### Fonctionnalité

- [ ] La PR résout-elle le problème décrit ?
- [ ] Les cas limites (edge cases) sont-ils gérés ?
- [ ] Les erreurs sont-elles gérées correctement ?
- [ ] Les tests couvrent-ils le nouveau code ?

### Qualité du Code

- [ ] Le code est-il lisible et compréhensible ?
- [ ] Les noms de variables/fonctions sont-ils descriptifs ?
- [ ] Y a-t-il de la duplication de code ?
- [ ] Les fonctions sont-elles trop longues ?
- [ ] Les classes ont-elles une seule responsabilité ?

### Architecture

- [ ] Le code respecte-t-il l'architecture existante ?
- [ ] Les dépendances sont-elles bien gérées ?
- [ ] Les patterns sont-ils cohérents avec le reste du codebase ?
- [ ] Les abstractions sont-elles appropriées ?

### Sécurité

- [ ] Les entrées utilisateur sont-elles validées ?
- [ ] Les données sensibles sont-elles protégées ?
- [ ] Les permissions sont-elles vérifiées ?
- [ ] Les requêtes SQL sont-elles sécurisées ?

### Performance

- [ ] Y a-t-il des requêtes N+1 ?
- [ ] Les algorithmes sont-ils efficaces ?
- [ ] La mémoire est-elle bien gérée ?
- [ ] Les appels réseau sont-ils optimisés ?

### Tests

- [ ] Des tests sont-ils inclus ?
- [ ] Les tests couvrent-ils les cas importants ?
- [ ] Les tests sont-ils lisibles ?
- [ ] Les tests passent-ils ?

### Documentation

- [ ] Le code complexe est-il commenté ?
- [ ] Les APIs publiques sont-elles documentées ?
- [ ] les changements cassants sont-ils documentés ?
- [ ] Le README/CHANGELOG est-il mis à jour ?

## Comment donner du feedback

### Style de Feedback

#### ✅ Bon Feedback

```markdown
**Style**
- J'aime comment tu as extrait la logique de validation dans une classe séparée. Ça rend le contrôleur plus propre.
- Pour `calculateTotal()`, pourrais-tu renommer `$data` en `$orderData` pour plus de clarté ?
- La requête dans `getUsers()` pourrait causer un problème de performance avec beaucoup de données. Peut-être ajouter de la pagination ?
```

#### ❌ Mauvais Feedback

```markdown
- C'est mal codé.
- Faut changer ça.
- Ça va pas marcher.
```

### Conventions de Commentaires

| Type de commentaire | Quand l'utiliser | Exemple |
|-------------------|------------------|---------|
| `Suggestion` | Amélioration optionnelle | `Pourrais-tu extraire ça dans une fonction ?` |
| `Question` | Besoin de clarification | `Pourquoi utiliser `array_merge` ici ?` |
| `Issue` | Problème à corriger | `Cette variable n'est pas définie.` |
| `Task` | Action requise | `Ajouter des tests pour ce cas.` |
| `Praise` | Reconnaître le bon travail | `Excellente solution pour le problème N+1 !` |

### Labels de Priorité

```markdown
[TYPO] Faute de frappe, mineur
[STYLE] Style de code, préférence
[NIT] Petit détail, pas bloquant
[DESIGN] Question de design/architecture
[PERF] Problème de performance
[SECURITY] Problème de sécurité (bloquant)
[BUG] Bug potentiel (bloquant)
```

## Répondre aux Feedbacks

### En tant qu'auteur

```markdown
**Feedback :** "Pourrais-tu renommer `$data` en `$userData` ?"

**Réponses possibles :**

1. **Accepter :**
> Bonne idée ! Fait dans le commit suivant.

2. **Discuter :**
> J'ai utilisé `$data` car c'est cohérent avec les autres méthodes du service.
> Préfères-tu que je renomme partout pour la cohérence ?

3. **Refuser poliment :**
> Je pense que `$data` est plus générique et approprié ici car la
> méthode gère différents types de données. Mais je peux documenter
> la structure si nécessaire.

4. **Reporter :**
> Bonne suggestion. Je vais créer une issue séparément car ça
> demanderait un refactor plus large.
```

## Patterns Courants

### Laravel

```php
// ❌ À signaler
public function store(Request $request)
{
    // Validation dans le contrôleur
    $validated = $request->validate([...]);

    // Logique métier dans le contrôleur
    if ($validated['type'] === 'premium') {
        // 50 lignes de logique complexe
    }

    return User::create($validated);
}

// ✅ À suggérer
public function store(StoreUserRequest $request, CreateUserAction $action)
{
    $user = $action->execute($request->validated());
    return new UserResource($user);
}
```

### Vue/Nuxt

```typescript
// ❌ À signaler
const data = ref<any>(null)  // any
const fetch = async () => {
  data.value = await api.getData()
}

// ✅ À suggérer
interface User {
  id: number
  name: string
}
const data = ref<User | null>(null)
const fetchData = async () => {
  data.value = await api.getData()
}
```

## Outils

### Extensions VS Code

- **GitHub Pull Requests** - Review directement dans VS Code
- **GitLens** - Historique des changements par ligne
- **Code Spell Checker** - Vérifier l'orthographe

### Intégrations CI

```yaml
# .github/workflows/pr.yml
name: PR Checks
on: pull_request

jobs:
  review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run linter
        run: pnpm lint
      - name: Run tests
        run: pnpm test
      - name: Check coverage
        run: pnpm test:coverage
```

## Template de Review

```markdown
## Résumé
[Bref résumé des changements]

## Ce que j'aime
- [Points positifs spécifiques]

## Questions
- [Questions ou clarifications]

## Suggestions
- [Suggestions d'amélioration]

## Points à corriger
- [ ] [Point 1]
- [ ] [Point 2]

## Décision
- [ ] Approve
- [ ] Request changes
- [ ] Comment only
```

## Best Practices

1. **Temps de réponse** - Répondre dans les 24h
2. **Taille des PRs** - Viser < 400 lignes de changements
3. **Une PR = une feature** - Garder les PRs focalisées
4. **Tests requis** - Pas de merge sans tests
5. **Auto-review** - Se relire avant de demander une review
6. **Docs mis à jour** - README, CHANGELOG, etc.

## Prochaines Étapes

- Voir [checklist.md](checklist.md) pour une checklist complète
- Voir [feedback.md](feedback.md) pour les exemples de feedback
