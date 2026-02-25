# Rust Errors

Erreurs Rust courantes et solutions.

## Erreurs les Plus Fréquentes

### 1. `unwrap()` on None/Err

```
thread 'main' panicked at src/main.rs:42:5:
called `Option::unwrap()` on a `None` value
```

**Cause**: Appel de `.unwrap()` sur une valeur `None`

```rust
// ❌ Mauvais
let value = optional_value.unwrap();

// ✅ Bon - Option 1: Pattern matching
match optional_value {
    Some(v) => println!("Value: {}", v),
    None => return Err("No value"),
}

// ✅ Bon - Option 2: unwrap_or
let value = optional_value.unwrap_or(0);

// ✅ Bon - Option 3: ?
fn process(value: Option<i32>) -> Result<i32, String> {
    let v = value.ok_or("No value")?;
    Ok(v)
}
```

### 2. `cannot borrow X as mutable`

```
error[E0502]: cannot borrow `*self` as mutable more than once at a time
```

**Cause**: Plusieurs emprunts mutables simultanés

```rust
// ❌ Mauvais
fn process(&mut self) {
    let part1 = &mut self.data[0];
    let part2 = &mut self.data[1];  // Erreur!
}

// ✅ Bon - Option 1: Cloner
fn process(&mut self) {
    let data = self.data.clone();
    let part1 = &data[0];
    let part2 = &data[1];
}

// ✅ Bon - Option 2: Index splitting
fn process(&mut self) -> Result<(), ()> {
    let (first, rest) = self.data.split_first()
        .ok_or("Empty array")?;
    let (second, _) = rest.split_first()
        .ok_or("Only one element")?;
    Ok(())
}
```

### 3. `borrowed value does not live long enough`

```
error[E0597]: `x` does not live long enough
```

**Cause**: Lifetime trop court

```rust
// ❌ Mauvais
fn return_reference() -> &str {
    let x = String::from("hello");
    &x  // Error!
}

// ✅ Bon - Retourner owned type
fn return_string() -> String {
    let x = String::from("hello");
    x
}

// ✅ Bon - Passer et return lifetime
fn return_lifetime<'a>(s: &'a str) -> &'a str {
    s
}
```

### 4. `expected type, found type`

```
error[E0308]: mismatched types: expected i32, found i64
```

**Cause**: Type incorrect

```rust
// ❌ Mauvais
let x: i32 = 42i64;

// ✅ Bon - Cast explicite
let x: i32 = 42i64 as i32;

// ✅ Bon - Utiliser le bon type
let x: i64 = 42;
```

### 5 - `use of undeclared variable`

```
error[E0425]: cannot find value `variable_name` in this scope
```

**Cause**: Variable non déclarée ou hors scope

```rust
// ❌ Mauvais
fn main() {
    println!("{}", x);  // Error!
}

// ✅ Bon - Déclarer la variable
fn main() {
    let x = 42;
    println!("{}", x);
}
```

### 6 - `cannot find function in module`

```
error[E0599]: cannot find function `function_name` in `Module`
```

**Cause**: Fonction non importée

```rust
// ❌ Mauvais
use std::collections::HashMap;
let map = HashMap::new();  // OK
let map = HashMap::from([("key", "value")]);  // Error!

// ✅ Bon - Importer le trait
use std::collections::HashMap;
use std::iter::Iterator;

fn main() {
    let map = HashMap::from([("key", "value")]);
}
```

### 7 - `String doesn't implement Trait`

```
error[E0599]: the trait bound `String: MyTrait` is not satisfied
```

**Cause**: Trait non implémenté

```rust
// ✅ Implémenter le trait
trait MyTrait {
    fn do_something(&self) -> String;
}

impl MyTrait for String {
    fn do_something(&self) -> String {
        format!("String: {}", self)
    }
}
```

### 8 - `mismatched types`

```
error[E0308]: mismatched types: expected `String`, found `&str`
```

**Cause**: Type string vs &str

```rust
// ❌ Mauvais
let s: String = "hello";
let r: &str = &s;  // Possible mais dépend du contexte

// ✅ Bon - Convertir
let s: String = "hello".to_string();
let r: &str = &s;
// OU
let s: String = "hello".to_owned();
```

## Error Handling Patterns

### Avec Result

```rust
use std::io;

fn read_file(path: &str) -> io::Result<String> {
    std::fs::read_to_string(path)
        .map_err(|e| format!("Cannot read file: {}", e))
}
```

### Avec Option

```rust
fn find_user(id: u32) -> Option<User> {
    // Retourne None si pas trouvé
    None
}
```

### Combiner les deux

```rust
fn get_user(id: u32) -> Result<User, String> {
    find_user(id).ok_or_else(|| "User not found".to_string())
}
```

## Panic vs Error

```rust
// ❌ Panic - Arrête le programme
fn divide(a: i32, b: i32) -> i32 {
    if b == 0 {
        panic!("Division by zero!");  // Crash!
    }
    a / b
}

// ✅ Result - Gère l'erreur
fn divide(a: i32, b: i32) -> Result<i32, String> {
    if b == 0 {
        return Err("Division by zero".to_string());
    }
    Ok(a / b)
}
```

## Debug de Panics

```bash
# Backtrace complète
RUST_BACKTRACE=1 cargo run

# Logging des panics
RUST_BACKTRACE=1 cargo test

# Avec frame addresses
RUST_BACKTRACE=full cargo run
```

## Tauri Spécifiques

### Command Not Found

```
Error: Command not found
```

```rust
// ✅ Enregistrer le command
fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            my_command  // ← Ajouter ici!
        ])
        .run(...);
}
```

### Error Sending to Frontend

```
Error: Failed to send event
```

```rust
// ✅ Vérifier que le payload sérialise
#[derive(serde::Serialize)]
struct MyData {
    field: String,
}

window.emit("event", MyData { field: "value".to_string() })?;
```

## Checklist Debug

- [ ] Vérifier les types (annotations)
- [ ] Utiliser `match` au lieu de `unwrap()`
- [ ] Gérer les `Option` et `Result`
- [ ] Vérifier les lifetimes
- [ ] Utiliser `RUST_LOG=debug`
- [ ] Checker les imports
- [] Vérifier les Traits requis
