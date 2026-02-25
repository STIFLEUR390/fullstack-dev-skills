# Rust Debug

Techniques de débogage pour Rust et Tauri.

## Print Debugging

```rust
// Affichage simple
println!("Debug: value = {:?}", value);
println!("Debug: user = {:?}", user);
eprintln!("Error: {}", error);
```

## Logging

### env_logger

```toml
# Cargo.toml
[dependencies]
log = "0.4"
env_logger = "0.10"
```

```rust
use log::{debug, info, warn, error};

fn process_item(item: &Item) -> Result<()> {
    debug!("Processing item: {:?}", item);

    let result = do_work(item)?;

    info!("Item processed successfully");
    Ok(())
}
```

```bash
# Activer les logs
RUST_LOG=debug cargo run
RUST_LOG=my_crate=debug cargo run
```

## Tauri Debug

### Activer les logs Tauri

```json
// tauri.conf.json
{
  "build": {
    "beforeDevCommand": "RUST_LOG=debug cargo run"
  }
}
```

### Logs depuis le Frontend

```rust
#[tauri::command]
fn debug_action() -> Result<String, String> {
    log::info!("Debug action called");
    Ok("Success".to_string())
}
```

```typescript
// Voir les logs dans le terminal
await invoke('debug_action')
```

## Debug de Commands

```rust
#[tauri::command]
fn my_command(input: String) -> Result<String, String> {
    println!("Command called with input: {}", input);

    // Logger
    log::info!("Processing: {}", input);

    let result = process(&input)?;

    println!("Result: {:?}", result);
    Ok(result)
}
```

## Debug d'Events

```rust
// Dans main.rs
window.listen("some-event", |event| {
    println!("Event received: {:?}", event.payload());
});
```

## Debug de State

```rust
use std::sync::Mutex;

struct MyState {
    counter: Mutex<i32>,
}

impl MyState {
    fn increment(&self) -> i32 {
        let mut counter = self.counter.lock().unwrap();
        *counter += 1;
        println!("Counter is now: {}", *counter);
        *counter
    }
}
```

## Panic Debug

```rust
// Panic avec message
panic!("Something went wrong: {}", reason);

// Panic avec custom message
let user = match user_option {
    Some(u) => u,
    None => panic!("User not found for id: {}", user_id),
};
```

## Result et Error Handling

```rust
use thiserror::Error;

#[derive(Error, Debug)]
pub enum MyError {
    #[error("IO error: {0}")]
    Io(#[from] std::io::Error),

    #[error("Parse error: {0}")]
    Parse(String),
}

fn do_work() -> Result<(), MyError> {
    // Le logging aide à comprendre le flow
    log::info!("Starting work");

    let result = std::fs::read_to_string("file.txt")?;
    println!("File content: {:?}", result);

    log::info!("Work completed");
    Ok(())
}
```

## Borrow Checker Debug

```rust
// Utiliser .clone() pour déboguer
fn process(data: &[u8]) -> Vec<u8> {
    let owned = data.to_vec();  // Clone pour éviter borrow issues
    // ... traitement
    owned
}
```

## Async Debug

```rust
use tokio::time::{sleep, Duration};

async fn process_async() -> Result<()> {
    log::info!("Async task started");

    sleep(Duration::from_secs(1)).await;
    log::info!("Async task step 1 complete");

    sleep(Duration::from_secs(1)).await;
    log::info!("Async task step 2 complete");

    Ok(())
}
```

## Debug avec GDB

```bash
# Compiler avec symbols
cargo build

# Lancer avec GDB
rust-gdb ./target/debug/myapp

# Dans GDB
(gdb) break my_function
(gdb) run
(gdb) backtrace  # stack trace
(gdb) print variable
(gdb) continue
```

## Debug LLDB

```bash
# Sur macOS
lldb ./target/debug/myapp

# Dans LLDB
(lldb) breakpoint set --name my_function
(lldb) run
(lldb) bt  # backtrace
(lldb) frame variable 0
(lldb) continue
```

## Variables d'Environnement

```bash
# Pour des logs détaillés
RUST_LOG=debug

# Pour un module spécifique
RUST_LOG=my_crate=debug

# Pour plusieurs modules
RUST_LOG=my_crate=debug,another_crate=info

# Pour les traces de tokio
RUST_LOG=tokio=trace
```

## Outils

| Outil | Usage |
|-------|-------|
| `println!` | Print debugging rapide |
| `log::info!` | Logging structuré |
| `dbg!` | Macro Rust 1.70+ |
| `env_logger` | Logger flexible |
| `RUST_LOG` | Niveau de log |
| `gdb/lldb` | Debugger pas-à-pas |
