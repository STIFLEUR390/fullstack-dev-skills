# Stratégies de Debug

Méthodologie générale pour déboguer efficacement.

## Processus de Debug

```
┌─────────────────────────────────────────────────────────────┐
│                     1. Comprendre le problème                │
│  - Quel est le comportement attendu ?                       │
│  - Quel est le comportement observé ?                        │
│  - Quels sont les messages d'erreur ?                        │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                     2. Reproduire le bug                      │
│  - Étapes précises pour reproduire                           │
│  - Est-ce reproductible à 100% ?                             │
│  - Quelles sont les conditions préalables ?                  │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                     3. Isoler la cause                        │
│  - Binaire search (commenter du code)                        │
│  - Logging aux points clés                                   │
│  - Vérifier les données d'entrée/sortie                      │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                     4. Formuler une hypothèse                 │
│  - Quelle pourrait être la cause ?                           │
│  - Tester l'hypothèse                                        │
│  - Affiner ou reformuler                                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                     5. Corriger et vérifier                   │
│  - Implémenter la correction                                 │
│  - Tester que le bug est résolu                              │
│  - Vérifier que rien d'autre n'est cassé                     │
└─────────────────────────────────────────────────────────────┘
```

## Techniques de Debug

### 1. Binary Search

Diviser le code en deux pour isoler le problème :

```php
// Commenter la moitié du code
function processUser($user) {
    // Partie 1
    /*
    $validated = $this->validate($user);
    $normalized = $this->normalize($validated);
    */

    // Partie 2
    $result = $this->save($user);
    return $result;
}

// Si Partie 2 fonctionne, le bug est dans la Partie 1
```

### 2. Rubber Duck Debugging

Expliquer le code à haute voix (ou à quelqu'un d'autre) :
- Force à structurer sa pensée
- Souvent révèle la solution pendant l'explication

### 3. Minimial Reproducible Example

Créer le plus petit exemple qui reproduit le bug :

```php
// Au lieu de l'application entière
function test() {
    $arr = [1, 2, 3];
    echo $arr[5];  // Bug reproduit
}
```

### 4. Logging Stratégique

Ajouter des logs aux points critiques :

```php
Log::debug('Step 1: Data received', ['data' => $data]);
$result = process($data);
Log::debug('Step 2: Process result', ['result' => $result]);
```

### 5. Differential Debugging

Comparer ce qui marche vs ce qui ne marche pas :

```php
// Fonctionne
$user1 = User::find(1);

// Ne fonctionne pas
$user2 = User::find($unknownId);

// Quelle est la différence ?
```

## Debug par Type de Problème

### Performance

```php
$start = microtime(true);
$result = slowOperation();
$duration = microtime(true) - $start;
Log::info("Operation took {$duration}s");
```

### Race Condition

```php
// Ajouter des délais pour révéler la condition
sleep(1);
// ou vérifier l'ordre chronologique
Log::info('Process A started');
Log::info('Process B started');
```

### Memory Leak

```php
Log::info('Memory: ' . memory_get_usage(true));
// Au début et à la fin des opérations
```

### State Issues

```php
// Log l'état complet
Log::debug('Current state', [
    'user' => $user->toArray(),
    'session' => session()->all(),
    'request' => request()->all()
]);
```

## Outils

| Outil | Type | Usage |
|-------|------|-------|
| **Xdebug** | PHP | Step debugging, profiling |
| **Telescope** | Laravel | Live debug des requêtes |
| **Clockwork** | Laravel | Timeline des requêtes |
| **Laravel Debugbar** | Laravel | Barre de debug |
| **Vue DevTools** | Vue | Inspector composants |
| **Chrome DevTools** | Web | Console, Network, Performance |
| **strace/dtrace** | Système | Appels système |
