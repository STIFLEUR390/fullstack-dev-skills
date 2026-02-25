# Tauri Patterns

Patterns et anti-patterns pour les applications Tauri.

## Patterns Recommandés

### 1. Repository Pattern (Rust)

Séparer la logique d'accès aux données.

```rust
// src-tauri/src/repositories/user_repository.rs
use anyhow::Result;
use rusqlite::Connection;

pub struct UserRepository {
    conn: Connection,
}

impl UserRepository {
    pub fn new(db_path: &str) -> Result<Self> {
        Ok(Self {
            conn: Connection::open(db_path)?,
        })
    }

    pub fn create(&self, name: &str, email: &str) -> Result<User> {
        let id = uuid::Uuid::new_v4().to_string();
        self.conn.execute(
            "INSERT INTO users (id, name, email) VALUES (?1, ?2, ?3)",
            [&id, name, email],
        )?;

        Ok(User { id, name: name.to_string(), email: email.to_string() })
    }

    pub fn find_by_id(&self, id: &str) -> Result<Option<User>> {
        let mut stmt = self.conn.prepare("SELECT id, name, email FROM users WHERE id = ?1")?;
        let user = stmt.query_row([id], |row| {
            Ok(User {
                id: row.get(0)?,
                name: row.get(1)?,
                email: row.get(2)?,
            })
        }).optional()?;

        Ok(user)
    }
}

#[derive(Debug, Clone, serde::Serialize)]
pub struct User {
    pub id: String,
    pub name: String,
    pub email: String,
}
```

### 2. Service Pattern (Rust)

Encapsuler la logique métier.

```rust
// src-tauri/src/services/user_service.rs
use crate::repositories::UserRepository;
use crate::error::AppError;

pub struct UserService {
    repository: UserRepository,
}

impl UserService {
    pub fn new(repository: UserRepository) -> Self {
        Self { repository }
    }

    pub fn register_user(&self, name: String, email: String) -> Result<User, AppError> {
        // Validation
        if name.is_empty() {
            return Err(AppError::Validation("Name cannot be empty".into()));
        }

        if !email.contains('@') {
            return Err(AppError::Validation("Invalid email".into()));
        }

        // Créer l'utilisateur
        self.repository.create(&name, &email)
            .map_err(|e| AppError::Database(e.to_string()))
    }

    pub fn get_user(&self, id: &str) -> Result<User, AppError> {
        self.repository.find_by_id(id)
            .map_err(|e| AppError::Database(e.to_string()))?
            .ok_or(AppError::NotFound)
    }
}
```

### 3. Command Handler Pattern

Centraliser la gestion des commands.

```rust
// src-tauri/src/handlers/mod.rs
use crate::services::UserService;
use crate::error::Result;
use tauri::State;

pub struct Handlers {
    // Inject dependencies via State
}

// User handlers
#[tauri::command]
pub async fn create_user(
    name: String,
    email: String,
    service: State<UserService>,
) -> Result<User, AppError> {
    service.register_user(name, email)
}

#[tauri::command]
pub fn get_user(
    id: String,
    service: State<UserService>,
) -> Result<User, AppError> {
    service.get_user(&id)
}
```

### 4. Composable Pattern (Frontend)

Créer des composables réutilisables.

```typescript
// composables/useApi.ts
import { invoke } from '@tauri-apps/api/core'
import { ref, computed } from 'vue'

export const useApi = () => {
  const loading = ref(false)
  const error = ref<Error | null>(null)

  const execute = async <T>(
    command: string,
    args?: Record<string, unknown>
  ): Promise<T> => {
    loading.value = true
    error.value = null

    try {
      const result = await invoke<T>(command, args)
      return result
    } catch (e) {
      error.value = e as Error
      throw e
    } finally {
      loading.value = false
    }
  }

  const get = <T>(command: string, args?: Record<string, unknown>) =>
    execute<T>(command, args)

  const post = <T>(command: string, data?: Record<string, unknown>) =>
    execute<T>(command, data)

  return {
    loading: readonly(loading),
    error: readonly(error),
    isLoading: computed(() => loading.value),
    execute,
    get,
    post,
  }
}
```

### 5. Plugin Pattern (Frontend)

Étendre les fonctionnalités Tauri.

```typescript
// plugins/tauriPlugins.ts
export default defineNuxtPlugin(() => {
  const app = useNuxtApp()

  // Window helpers
  app.provide('window', {
    minimize: () => invoke('plugin:window|minimize'),
    maximize: () => invoke('plugin:window|maximize'),
    close: () => invoke('plugin:window|close'),
  })

  // Dialog helpers
  app.provide('dialog', {
    confirm: (msg: string) => invoke('plugin:dialog|confirm', { message: msg }),
    alert: (msg: string) => invoke('plugin:dialog|alert', { message: msg }),
  })

  // File helpers
  app.provide('file', {
    read: (path: string) => invoke('plugin:fs|read_file', { path }),
    write: (path: string, content: string) =>
      invoke('plugin:fs|write_file', { path, content }),
  })
})

// Utilisation
const { $window, $dialog, $file } = useNuxtApp()
await $window.minimize()
```

### 6. Event Bus Pattern

Communication centralisée entre composants.

```typescript
// composables/useEventBus.ts
import { emit, listen } from '@tauri-apps/api/event'

type EventBusCallback = (data: unknown) => void

class EventBus {
  private listeners: Map<string, Set<EventBusCallback>> = new Map()

  emit(event: string, data?: unknown) {
    emit(event, data)

    const listeners = this.listeners.get(event)
    if (listeners) {
      listeners.forEach(cb => cb(data))
    }
  }

  on(event: string, callback: EventBusCallback) {
    if (!this.listeners.has(event)) {
      this.listeners.set(event, new Set())
    }
    this.listeners.get(event)!.add(callback)

    // Écouter aussi les events Tauri
    listen(event, (e) => callback(e.payload))

    return () => this.off(event, callback)
  }

  off(event: string, callback: EventBusCallback) {
    const listeners = this.listeners.get(event)
    if (listeners) {
      listeners.delete(callback)
    }
  }
}

export const eventBus = new EventBus()

// Composable
export const useEventBus = () => {
  return {
    emit: eventBus.emit.bind(eventBus),
    on: eventBus.on.bind(eventBus),
    off: eventBus.off.bind(eventBus),
  }
}
```

### 7. Async Command Pattern

Gérer les opérations longues avec progression.

```rust
use tauri::{Emitter, Window};

#[tauri::command]
async fn long_operation(
    window: Window,
    items: Vec<String>,
) -> Result<Vec<String>, String> {
    let mut results = Vec::new();

    for (index, item) in items.iter().enumerate() {
        // Émettre la progression
        window.emit("progress", serde_json::json!({
            "current": index + 1,
            "total": items.len(),
            "item": item,
            "percent": ((index + 1) as f64 / items.len() as f64) * 100.0
        }))?;

        // Simuler un travail
        tokio::time::sleep(tokio::time::Duration::from_millis(500)).await;

        results.push(format!("Processed: {}", item));
    }

    Ok(results)
}
```

```typescript
// Frontend avec composable
const useProgress = () => {
  const progress = ref({ current: 0, total: 0, percent: 0, item: '' })

  const withProgress = async <T>(
    operation: () => Promise<T>
  ): Promise<T> => {
    const unlisten = await listen('progress', (event) => {
      progress.value = event.payload
    })

    try {
      return await operation()
    } finally {
      unlisten()
    }
  }

  return { progress, withProgress }
}
```

### 8. Singleton State Pattern

État global partagé.

```rust
use std::sync::{Arc, Mutex};

pub struct AppState {
    pub settings: Mutex<Settings>,
    pub database: Arc<Mutex<Database>>,
}

impl AppState {
    pub fn new() -> Self {
        Self {
            settings: Mutex::new(Settings::default()),
            database: Arc::new(Mutex::new(Database::new().unwrap())),
        }
    }
}

// Dans main.rs
let state = AppState::new();
tauri::Builder::default()
    .manage(state)
    .invoke_handler(tauri::generate_handler![get_settings, update_settings])
```

### 9. Settings Persistence Pattern

Persister les settings.

```rust
// src-tauri/src/services/settings.rs
use serde::{Deserialize, Serialize};
use std::fs;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Settings {
    pub theme: String,
    pub language: String,
    pub auto_save: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            theme: "dark".to_string(),
            language: "en".to_string(),
            auto_save: true,
        }
    }
}

pub struct SettingsService {
    path: String,
}

impl SettingsService {
    pub fn new(path: String) -> Self {
        Self { path }
    }

    pub fn load(&self) -> Result<Settings> {
        let content = fs::read_to_string(&self.path)?;
        Ok(serde_json::from_str(&content)?)
    }

    pub fn save(&self, settings: &Settings) -> Result<()> {
        let content = serde_json::to_string_pretty(settings)?;
        fs::write(&self.path, content)?;
        Ok(())
    }
}
```

### 10. Error Handling Pattern

Gestion centralisée des erreurs.

```rust
// src-tauri/src/error.rs
#[derive(Debug, thiserror::Error)]
pub enum AppError {
    #[error("Validation error: {0}")]
    Validation(String),

    #[error("Database error: {0}")]
    Database(String),

    #[error("IO error: {0}")]
    Io(#[from] std::io::Error),

    #[error("Not found")]
    NotFound,

    #[error("Unauthorized")]
    Unauthorized,

    #[error("Unknown error: {0}")]
    Unknown(String),
}

impl serde::Serialize for AppError {
    fn serialize<S>(&self, serializer: S) -> Result<S::Ok, S::Error>
    where S: serde::Serializer,
    {
        serializer.serialize_str(&self.to_string())
    }
}

pub type Result<T> = std::result::Result<T, AppError>;
```

## Anti-Patterns à Éviter

### 1. Blocking dans Commands

```rust
// ❌ Mauvais: Bloque l'UI
#[tauri::command]
fn heavy_computation() -> String {
    // Long calcul bloquant
    std::thread::sleep(std::time::Duration::from_secs(5));
    "Done".to_string()
}

// ✅ Bon: Async
#[tauri::command]
async fn heavy_computation() -> String {
    tokio::time::sleep(tokio::time::Duration::from_secs(5)).await;
    "Done".to_string()
}
```

### 2. Logique dans le Frontend

```rust
// ❌ Mauvais: Logique métier dans le frontend
// const result = users.filter(u => u.age >= 18)

// ✅ Bon: Logique métier dans Rust
#[tauri::command]
fn get_adults(service: State<UserService>) -> Result<Vec<User>, AppError> {
    service.get_adults()
}
```

### 3. Ignorer les Erreurs

```rust
// ❌ Mauvais
#[tauri::command]
fn save_file(path: String, content: String) {
    std::fs::write(&path, content).unwrap();
}

// ✅ Bon
#[tauri::command]
fn save_file(path: String, content: String) -> Result<(), AppError> {
    std::fs::write(&path, content)?;
    Ok(())
}
```

### 4. Memory Leaks dans Listeners

```typescript
// ❌ Mauvais: Pas de cleanup
await listen('event', callback)

// ✅ Bon: Cleanup
const unlisten = await listen('event', callback)

onUnmounted(() => {
  unlisten()
})
```

### 5. State Global Excessif

```rust
// ❌ Mauvais: Tout dans le state global
struct AppState {
    users: Mutex<Vec<User>>,
    posts: Mutex<Vec<Post>>,
    comments: Mutex<Vec<Comment>>,
    settings: Mutex<Settings>,
    // ...
}

// ✅ Bon: State ciblé
struct AppState {
    database: Arc<Mutex<Database>>,
    settings: Mutex<Settings>,
}
```

## Conventions de Nommage

| Type | Convention | Exemple |
|------|-----------|---------|
| Command | `snake_case` | `create_user`, `get_settings` |
| Repository | `*Repository` | `UserRepository`, `FileRepository` |
| Service | `*Service` | `UserService`, `AuthService` |
| Handler | `*_handler` | `user_handler`, `auth_handler` |
| Composable | `use*` | `useApi`, `useEventBus` |
| Error | `*Error` | `AppError`, `ValidationError` |
