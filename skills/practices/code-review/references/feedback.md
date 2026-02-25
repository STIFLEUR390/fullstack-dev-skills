# Code Review - Feedback

Guide pour donner un feedback constructif et efficace.

## Principes du Feedback

### Etre Constructif

**❌ Mauvais**
```markdown
Ce code est nul. Réécris-le.
```

**✅ Bon**
```markdown
J'ai remarqué quelques points qui pourraient être améliorés pour rendre
ce code plus maintenable. Voulez-vous qu'on en discute ?
```

### Etre Spécifique

**❌ Mauvais**
```markdown
Il y a un problème ici.
```

**✅ Bon**
```markdown
Dans `createUser()`, la validation de l'email se fait après l'insertion
en base. Cela pourrait causer des problèmes de cohérence des données.
```

### Expliquer Pourquoi

**❌ Mauvais**
```markdown
Change ça.
```

**✅ Bon**
```markdown
Pourrais-tu renommer `$data` en `$userData` ? Ça rendrait le code plus
clair, surtout avec l'autre variable `$orderData` dans la même fonction.
```

## Exemples par Catégorie

### Fonctionnalité

```markdown
**[BUG] Missing validation**

**Pourquoi**: L'email n'est pas validé avant d'être inséré en base.
Cela pourrait causer des erreurs de duplication.

**Suggestion**:
\`\`\`php
// Ajouter dans le Form Request
'email' => ['required', 'email', 'unique:users,email'],
\`\`\`
```

### Qualité du Code

```markdown
**[NIT] Variable name**

**Pourquoi**: `$d` n'est pas très descriptif.

**Suggestion**: Renommer en `$daysRemaining` pour plus de clarté.
```

```markdown
**[STYLE] Function length**

**Pourquoi**: `processOrder()` fait 150 lignes et fait beaucoup de choses.
Cela rend le code difficile à tester et comprendre.

**Suggestion**: Pourrais-tu extraire la logique de calcul du total
dans une fonction séparée `calculateOrderTotal()` ?
```

### Performance

```markdown
**[PERF] N+1 Query**

**Pourquoi**: Dans la boucle, chaque itération fait une requête
pour récupérer l'utilisateur. Avec 100 commandes, ça fait 101 requêtes.

**Suggestion**:
\`\`\`php
// Avant
$orders = Order::all();
foreach ($orders as $order) {
    echo $order->user->name; // Requête à chaque fois
}

// Après
$orders = Order::with('user')->get(); // Une seule requête
foreach ($orders as $order) {
    echo $order->user->name;
}
\`\`\`
```

### Sécurité

```markdown
**[SECURITY] Mass Assignment**

**Pourquoi**: Le contrôleur utilise `$request->all()` ce qui
permettrait à un utilisateur de modifier des champs sensibles
comme `role_id` ou `is_admin`.

**Suggestion**: Utiliser `$request->validated()` ou
`$request->only(['name', 'email'])`.
```

### Architecture

```markdown
**[DESIGN] Logic in Controller**

**Pourquoi**: Le contrôleur contient la logique de calcul du prix.
Cela devrait être dans un Service ou une Action pour être réutilisable
et testable.

**Suggestion**: Créer `CalculatePriceAction` et déplacer la logique là.
Le contrôleur n'a qu'à l'appeler.
```

### Tests

```markdown
**[ISSUE] Missing Edge Case**

**Pourquoi**: Le test ne couvre pas le cas où l'email existe déjà.
C'est un cas qui devrait être testé.

**Suggestion**:
\`\`\`php
test('returns error when email already exists', function () {
    User::factory()->create(['email' => 'taken@example.com']);

    $response = $this->post('/register', [
        'email' => 'taken@example.com',
        // ...
    ]);

    $response->assertStatus(422);
});
\`\`\`
```

### Documentation

```markdown
**[NIT] Missing DocBlock**

**Pourquoi**: `calculatePrice()` est une fonction publique complexe
mais n'a pas de documentation. Les futurs développeurs auront du
mal à comprendre ce qu'elle fait.

**Suggestion**: Ajouter un DocBlock expliquant les paramètres,
la valeur de retour, et les cas d'utilisation.
```

## Répondre aux Feedbacks

### Accepter

```markdown
**Original**: "Pourrais-tu renommer `$data` en `$userData` ?"

**Réponse**: "Bonne idée ! Fait dans le commit suivant."
```

### Discuter

```markdown
**Original**: "Pourquoi ne pas utiliser un composable ici ?"

**Réponse**: "J'ai pensé à ça, mais j'ai choisi une fonction car
cette logique est spécifique à ce composant et ne sera pas réutilisée.
Qu'en penses-tu ?"
```

### Refuser Poliment

```markdown
**Original**: "Extraire ça dans un Service ?"

**Réponse**: "Je comprends la suggestion, mais dans ce cas précis,
la logique est spécifique à ce contrôleur et ne sera pas réutilisée.
Je pense que garder le code proche de l'utilisation rend plus facile
à comprendre. Si tu penses que c'est quand même nécessaire, on peut
en discuter plus."
```

### Reporter

```markdown
**Original**: "Ajouter des tests pour ce cas."

**Réponse**: "Bonne suggestion. Je vais créer une issue séparément
car les tests pour ce module nécessiteraient un refactor plus large
des fixtures. Issue #123 créée."
```

## Patterns de Feedback Courants

### Laravel

#### Fat Controller

```markdown
**[DESIGN] Thin Controller**

**Pourquoi**: `OrderController@store` contient toute la logique de
création de commande (validation, calcul du prix, création des items,
envoi d'email, etc.). Ça rend le contrôleur difficile à tester.

**Suggestion**: Extraire dans des Actions :
- `ValidateOrderRequest`
- `CalculateOrderPriceAction`
- `CreateOrderAction`
- `SendOrderConfirmationEmail`

Le contrôleur devient :
\`\`\`php
public function store(ValidateOrderRequest $request, CreateOrderAction $action)
{
    $order = $action->execute($request->validated());
    return new OrderResource($order);
}
\`\`\`
```

#### Missing Validation

```markdown
**[SECURITY] Missing Validation**

**Pourquoi**: Le contrôleur utilise `$request->all()` sans validation.
Un utilisateur pourrait envoyer n'importe quel champ.

**Suggestion**: Créer une `StoreOrderRequest` avec les règles de validation :
\`\`\`php
public function rules()
{
    return [
        'items' => ['required', 'array', 'min:1'],
        'items.*.product_id' => ['required', 'exists:products,id'],
        'items.*.quantity' => ['required', 'integer', 'min:1'],
    ];
}
\`\`\`
```

#### N+1 Query

```markdown
**[PERF] N+1 Query Problem**

**Pourquoi**: Dans `UserController@index`, chaque itération fait une
requête pour récupérer les posts de l'utilisateur. Avec 100 utilisateurs,
ça fait 101 requêtes !

**Suggestion**: Utiliser eager loading :
\`\`\`php
// Avant
$users = User::all();

// Après
$users = User::with('posts')->get();
\`\`\`

Ou pour la pagination :
\`\`\`php
User::with('posts')->paginate(20);
\`\`\`
```

### Vue/Nuxt

#### Missing Props Type

```markdown
**[ISSUE] Missing Props Type**

**Pourquoi**: Le composant utilise `defineProps` mais sans TypeScript.
Un utilisateur pourrait passer n'importe quoi.

**Suggestion**:
\`\`\`typescript
// Avant
const props = defineProps({
  title: String,
  count: Number,
})

// Après
interface Props {
  title: string
  count: number
}
const props = defineProps<Props>()
\`\`\`
```

#### Reactive Anti-Pattern

```markdown
**[DESIGN] Destructuring Reactive**

**Pourquoi**: `const { count } = props` perd la réactivité.
`count` ne se mettra pas à jour si `props.count` change.

**Suggestion**:
\`\`\`typescript
// ❌ Perd la réactivité
const { count } = toRefs(props)

// ✅ Préserve la réactivité
const count = toRef(() => props.count)

// Ou utiliser props.count directement
\`\`\`
```

#### Missing Key

```markdown
**[BUG] Missing Key in v-for**

**Pourquoi**: Dans la boucle `v-for`, il n'y a pas de `:key`. Ça peut
causer des problèmes de rendu et de performance.

**Suggestion**:
\`\`\`vue
<!-- Ajouter :key -->
<div v-for="item in items" :key="item.id">
  {{ item.name }}
</div>
\`\`\`
```

## Communication

### Ton à Utiliser

- **Respectueux** - Traiter les autres comme vous voudriez être traité
- **Humble** - Reconnaître que vous pouvez avoir tort
- **Curieux** - Demander "Pourquoi ?" plutôt que dire "C'est faux"
- **Positif** - Commencer par les points positifs

### Phrases Utiles

| Situation | Phrase |
|-----------|--------|
| D'accord | "Je suis d'accord avec ça." |
| Pas d'accord | "Je ne suis pas sûr que c'est la meilleure approche..." |
| Question | "Pourquoi avoir choisi cette approche ?" |
| Suggestion | "Avez-vous considéré d'utiliser X à la place ?" |
| Remerciement | "Merci pour cette contribution !" |
| Clarification | "Pourrais-tu m'expliquer ce code ?" |

## Quand Ne Pas Commenter

- **Style personnel** - Si ce n'est pas dans les standards du projet
- **Fautes de frappe** - Si elles ne causent pas de problèmes
- **Micro-optimisations** - Si ce n'est pas critique
- **Préférences personnelles** - Sauf si demandé

## Exemples Complets

### Review Positif

```markdown
## Review de PR #123

### Ce que j'aime
- Super travail sur la refactorisation de `OrderService` !
- Les tests sont très clairs et couvrent bien les cas
- J'aime beaucoup l'utilisation des Actions pour la logique métier

### Suggestions

**[NIT] Variable name**
Dans `calculateTotal()`, pourrais-tu renommer `$d` en `$duration` ?
C'est plus descriptif et ne coûte rien.

**[DESIGN] Singleton ?**
J'ai remarqué que `PaymentService` est un singleton. Est-ce nécessaire ?
Un simple injection dans le constructeur serait peut-être plus simple.

### Conclusion
Ça look bon ! Une fois les points ci-dessus adressés, on peut merger.
```

### Review avec Problèmes

```markdown
## Review de PR #124

### Bloquant
Malheureusement, je ne peux pas approuver cette PR en l'état.

**[SECURITY] SQL Injection**
Dans `UserSearch`, la recherche utilise la concaténation directe :
\`\`\`php
$sql = "SELECT * FROM users WHERE name LIKE '%$search%'";
\`\`\`
C'est vulnérable aux injections SQL. Il faut utiliser des paramètres :
\`\`\`php
User::where('name', 'like', "%$search%")->get();
\`\`\`

**[BUG] Null Pointer**
Si `getUser()` retourne null, la ligne suivante va planter :
\`\`\`php
$user->posts->count(); // Erreur si $user est null
\`\`\`
Il faut ajouter une vérification :
\`\`\`php
$user?->posts->count() ?? 0;
\`\`\`

### Suggestions
- [ ] Corriger les problèmes ci-dessus
- [ ] Ajouter des tests pour les edge cases

Je serai ravi de revoir une fois les corrections faites.
```

## Prochaines Étapes

- Voir [overview.md](overview.md) pour les principes de review
- Voir [checklist.md](checklist.md) pour la checklist complète
