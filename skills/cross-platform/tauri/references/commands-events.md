# Tauri Commands & Events

Guide pour la communication bidirectionnelle entre le frontend (Nuxt/Vue) et le backend Rust.

## Commands (Frontend → Rust)

Les commands sont des fonctions Rust appelées depuis le frontend.

### Déclaration de Command

```rust
// src-tauri/src/lib.rs

// Command simple
#[tauri::command]
fn simple_command() {
    println!("Command executed!");
}

// Command avec paramètres
#[tauri::command]
fn greet(name: &str, age: u32) -> String {
    format!("Hello {}! You are {} years old.", name, age)
}

// Command avec return
#[tauri::command]
fn add(a: i64, b: i64) -> i64 {
    a + b
}

// Command avec Result
#[tauri::command]
fn divide(a: f64, b: f64) -> Result<f64, String> {
    if b == 0.0 {
        Err("Division by zero".to_string())
    } else {
        Ok(a / b)
    }
}
```

### Command avec Types Complexes

```rust
use serde::{Deserialize, Serialize};

#[derive(Debug, Deserialize)]
struct CreateUserRequest {
    name: String,
    email: String,
    age: Option<u32>,
}

#[derive(Debug, Serialize)]
struct UserResponse {
    id: String,
    name: String,
    email: String,
}

#[tauri::command]
fn create_user(request: CreateUserRequest) -> Result<UserResponse, String> {
    // Validation
    if request.name.is_empty() {
        return Err("Name cannot be empty".to_string());
    }

    // Créer l'utilisateur
    let user = UserResponse {
        id: uuid::Uuid::new_v4().to_string(),
        name: request.name,
        email: request.email,
    };

    Ok(user)
}
```

### Command Async

```rust
#[tauri::command]
async fn fetch_data(url: String) -> Result<String, String> {
    let response = reqwest::get(&url)
        .await
        .map_err(|e| format!("Request failed: {}", e))?;

    let text = response
        .text()
        .await
        .map_err(|e| format!("Failed to read response: {}", e))?;

    Ok(text)
}

#[tauri::command]
async fn long_running_task() -> Result<String, String> {
    tokio::time::sleep(tokio::time::Duration::from_secs(2)).await;
    Ok("Task completed!".to_string())
}
```

### Command avec Window

```rust
#[tauri::command]
async fn close_window(window: tauri::Window) {
    window.close().unwrap();
}

#[tauri::command]
fn set_window_title(window: tauri::Window, title: String) {
    window.set_title(&title).unwrap();
}

#[tauri::command]
fn open_new_window(app: tauri::AppHandle) {
    tauri::WindowBuilder::new(
        &app,
        "new-window",
        tauri::WindowUrl::App("settings".into())
    )
    .title("Settings")
    .inner_size(800.0, 600.0)
    .build()
    .unwrap();
}
```

### Command avec AppHandle

```rust
#[tauri::command]
fn get_app_info(app: tauri::AppHandle) -> AppInfo {
    let info = app.package_info();
    AppInfo {
        name: info.name.clone(),
        version: info.version.to_string(),
        authors: info.authors.clone(),
    }
}

#[derive(serde::Serialize)]
struct AppInfo {
    name: String,
    version: String,
    authors: String,
}

#[tauri::command]
fn restart_app(app: tauri::AppHandle) {
    app.restart();
}

#[tauri::command]
fn get_app_path(app: tauri::AppHandle) -> String {
    app.path().app_data_dir()
        .unwrap()
        .to_string_lossy()
        .to_string()
}
```

### Command avec State

```rust
use std::sync::Mutex;

struct AppState {
    counter: Mutex<i32>,
}

#[tauri::command]
fn increment_counter(state: tauri::State<AppState>) -> i32 {
    let mut counter = state.counter.lock().unwrap();
    *counter += 1;
    *counter
}

#[tauri::command]
fn get_counter(state: tauri::State<AppState>) -> i32 {
    *state.counter.lock().unwrap()
}
```

## Enregistrement des Commands

```rust
// src-tauri/src/main.rs
mod lib;

fn main() {
    let state = AppState {
        counter: Mutex::new(0),
    };

    tauri::Builder::default()
        .manage(state)
        .invoke_handler(tauri::generate_handler![
            lib::simple_command,
            lib::greet,
            lib::add,
            lib::divide,
            lib::create_user,
            lib::fetch_data,
            lib::increment_counter,
            lib::get_counter,
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
```

## Invocation depuis le Frontend

### Basic Invocation

```typescript
import { invoke } from '@tauri-apps/api/core'

// Sans paramètres
await invoke('simple_command')

// Avec paramètres
const message = await invoke('greet', { name: 'Alice', age: 30 })

// Avec return value
const sum = await invoke<number>('add', { a: 5, b: 3 })

// Avec Result (gère l'erreur)
try {
  const result = await invoke('divide', { a: 10, b: 2 })
  console.log(result)
} catch (error) {
  console.error('Command error:', error)
}
```

### avec Typage TypeScript

```typescript
// types/commands.ts
interface CreateUserRequest {
  name: string
  email: string
  age?: number
}

interface UserResponse {
  id: string
  name: string
  email: string
}

// Utilisation typée
const user = await invoke<UserResponse>('create_user', {
  name: 'Alice',
  email: 'alice@example.com'
})
```

### Composable Nuxt/Vue

```typescript
// composables/useCommands.ts
import { invoke } from '@tauri-apps/api/core'
import type { Ref } from 'vue'

export const useCommands = () => {
  const loading = ref(false)
  const error = ref<string | null>(null)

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
      error.value = e as string
      throw e
    } finally {
      loading.value = false
    }
  }

  return {
    loading,
    error,
    execute,
  }
}
```

## Events (Bidirectionnel)

Les events permettent une communication événementielle entre Rust et le frontend.

### Émettre depuis Rust vers Frontend

```rust
// Dans un command
use tauri::Emitter;

#[tauri::command]
fn trigger_event(window: tauri::Window) -> Result<(), String> {
    window.emit("frontend-event", "Hello from Rust!")?;
    Ok(())
}

#[tauri::command]
fn send_data(window: tauri::Window) -> Result<(), String> {
    let data = serde_json::json!({
        "id": 123,
        "name": "Test",
        "timestamp": chrono::Utc::now().to_rfc3339()
    });
    window.emit("data-update", data)?;
    Ok(())
}
```

### Émettre depuis Frontend vers Rust

```typescript
import { emit } from '@tauri-apps/api/event'

// Envoyer un event à Rust
emit('frontend-event', { data: 'hello' })

// Event sans payload
emit('ping')
```

### Écouter les Events dans Frontend

```typescript
import { listen } from '@tauri-apps/api/event'

// Écouter un event Rust
const unlisten = await listen('data-update', (event) => {
  console.log('Received data:', event.payload)
})

// Clean up
onUnmounted(() => {
  unlisten()
})
```

### Écouter dans Rust

```rust
use tauri::{Listener, Manager};

// Dans main.rs, setup les listeners
fn main() {
    tauri::Builder::default()
        .setup(|app| {
            // Écouter les events du frontend
            let window = app.get_webview_window("main").unwrap();

            window.listen("frontend-event", |event| {
                println!("Received from frontend: {:?}", event.payload());
            });

            Ok(())
        })
        .invoke_handler(tauri::generate_handler![greet])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
```

### Event avec Payload Typé

```rust
// Rust - Définir le payload
#[derive(Debug, Clone, serde::Serialize)]
struct ProgressUpdate {
    current: usize,
    total: usize,
    message: String,
}

#[tauri::command]
async fn process_with_progress(
    window: tauri::Window
) -> Result<(), String> {
    let total = 100;

    for i in 0..=total {
        // Simuler un travail
        tokio::time::sleep(tokio::time::Duration::from_millis(50)).await;

        // Émettre la progression
        window.emit("progress", ProgressUpdate {
            current: i,
            total,
            message: format!("Processing item {}", i),
        })?;
    }

    Ok(())
}
```

```typescript
// TypeScript - Interface du payload
interface ProgressUpdate {
  current: number
  total: number
  message: string
}

// Écouter avec typage
await listen<ProgressUpdate>('progress', (event) => {
  const { current, total, message } = event.payload
  console.log(`${current}/${total}: ${message}`)
})
```

### Composable useEvents

```typescript
// composables/useEvents.ts
import { emit, listen } from '@tauri-apps/api/event'
import { tryOnUnmounted } from '@vueuse/core'

export const useEvents = () => {
  const emitEvent = <T = unknown>(event: string, payload?: T) => {
    emit(event, payload)
  }

  const listenEvent = <T = unknown>(
    event: string,
    callback: (payload: T) => void
  ) => {
    let unlisten: (() => void) | null = null

    listen<T>(event, (e) => {
      callback(e.payload)
    }).then((fn) => {
      unlisten = fn
    })

    // Auto cleanup on unmount
    tryOnUnmounted(() => {
      unlisten?.()
    })
  }

  return {
    emitEvent,
    listenEvent,
  }
}
```

### Channels (Communication Bidirectionnelle)

```rust
use tauri::{Emitter, Listener};

// Rust - Créer un channel
#[tauri::command]
async fn setup_channel(window: tauri::Window) -> Result<(), String> {
    // Écouter les requêtes du frontend
    let window_clone = window.clone();
    window.listen("channel-request", move |event| {
        // Traiter la requête
        if let Ok(request) = serde_json::from_str::<serde_json::Value>(&event.payload()) {
            // Répondre
            let response = serde_json::json!({
                "id": request["id"],
                "result": "success"
            });
            window_clone.emit("channel-response", response).unwrap();
        }
    });

    Ok(())
}
```

```typescript
// Frontend - Channel pattern
import { invoke } from '@tauri-apps/api/core'
import { listen } from '@tauri-apps/api/event'

// Setup
await invoke('setup_channel')

// Envoyer une requête
const requestId = Date.now()
emit('channel-request', { id: requestId, action: 'getData' })

// Écouter la réponse
const unlisten = await listen('channel-response', (event) => {
  if (event.payload.id === requestId) {
    console.log('Response:', event.payload.result)
  }
})
```

## Exemples d'Utilisation

### Upload de Fichier avec Progression

```rust
#[tauri::command]
async fn upload_file(
    window: tauri::Window,
    path: String,
) -> Result<String, String> {
    let file_size = std::fs::metadata(&path)
        .map_err(|e| e.to_string())?
        .len();

    let chunk_size = 1024 * 100; // 100KB
    let mut uploaded = 0;

    // Simuler upload
    while uploaded < file_size {
        tokio::time::sleep(tokio::time::Duration::from_millis(100)).await;

        uploaded = std::cmp::min(uploaded + chunk_size, file_size);

        window.emit("upload-progress", serde_json::json!({
            "uploaded": uploaded,
            "total": file_size,
            "percent": (uploaded as f64 / file_size as f64) * 100.0
        }))?;
    }

    Ok("Upload complete!".to_string())
}
```

```typescript
// Frontend upload
const uploadFile = async (path: string) => {
  // Écouter la progression
  const unlisten = await listen('upload-progress', (event) => {
    const { uploaded, total, percent } = event.payload
    progress.value = percent
    console.log(`${uploaded}/${total} bytes (${percent.toFixed(1)}%)`)
  })

  // Lancer l'upload
  const result = await invoke('upload_file', { path })

  // Clean up
  unlisten()
  return result
}
```

### Requête HTTP avec Events

```rust
#[tauri::command]
async fn fetch_with_events(
    window: tauri::Window,
    url: String,
) -> Result<(), String> {
    // Event de début
    window.emit("fetch-start", ())?;

    // Fetch
    let response = reqwest::get(&url).await
        .map_err(|e| e.to_string())?;

    let status = response.status();
    window.emit("fetch-status", status.as_u16())?;

    let body = response.text().await
        .map_err(|e| e.to_string())?;

    // Event de fin
    window.emit("fetch-complete", body)?;

    Ok(())
}
```

## Best Practices

1. **Error Handling**: Toujours utiliser `Result<T, String>` pour les commands
2. **Async pour les opérations longues**: Utiliser `async fn` pour ne pas bloquer l'UI
3. **Cleanup**: Toujours appeler `unlisten()` pour éviter les memory leaks
4. **Typage**: Utiliser TypeScript pour le type safety des commands et events
5. **Channels**: Pour des communications complexes, préférer les channels aux events simples
