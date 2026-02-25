# Rust Backend avec Tauri

Guide pour créer des commands Rust et gérer la logique backend dans Tauri v2.

## Structure Rust

```
src-tauri/src/
├── main.rs           # Point d'entrée, fenêtre principale
├── lib.rs            # Commands publiques
├── commands/         # Modules de commands
│   ├── mod.rs
│   ├── app.rs        # Commands applicatifs
│   └── database.rs   # Commands base de données
├── models/           # Structures de données
│   ├── mod.rs
│   └── user.rs
├── services/         # Logique métier
│   ├── mod.rs
│   └── auth.rs
└── error.rs          # Gestion d'erreurs
```

## Commands Basiques

### Command Simple

```rust
// src-tauri/src/lib.rs
#[tauri::command]
fn greet(name: &str) -> String {
    format!("Hello, {}!", name)
}

#[tauri::command]
fn add(a: i64, b: i64) -> i64 {
    a + b
}
```

### Command avec Result

```rust
#[tauri::command]
fn divide(a: f64, b: f64) -> Result<f64, String> {
    if b == 0.0 {
        Err("Cannot divide by zero".to_string())
    } else {
        Ok(a / b)
    }
}
```

### Command Async

```rust
#[tauri::command]
async fn fetch_data(url: String) -> Result<String, String> {
    let response = reqwest::get(&url)
        .await
        .map_err(|e| e.to_string())?;

    let text = response
        .text()
        .await
        .map_err(|e| e.to_string())?;

    Ok(text)
}
```

### Command avec Window

```rust
#[tauri::command]
async fn save_file(
    window: tauri::Window,
    content: String,
    path: String,
) -> Result<(), String> {
    // Sauvegarder le fichier
    std::fs::write(&path, content)
        .map_err(|e| e.to_string())?;

    // Émettre un event de succès
    window.emit("file-saved", path).map_err(|e| e.to_string())?;

    Ok(())
}
```

### Command avec AppHandle

```rust
#[tauri::command]
fn get_app_version(app: tauri::AppHandle) -> String {
    app.package_info().version.to_string()
}

#[tauri::command]
fn restart_app(app: tauri::AppHandle) {
    app.restart();
}
```

## État Global (State)

### Définir l'État

```rust
// src-tauri/src/models/app_state.rs
use std::sync::Mutex;
use tauri::State;

pub struct AppState {
    pub counter: Mutex<i32>,
    pub user: Mutex<Option<User>>,
}

#[derive(Debug, Clone, serde::Serialize)]
pub struct User {
    pub id: String,
    pub name: String,
}
```

### Enregistrer l'État

```rust
// src-tauri/src/main.rs
mod models;
mod commands;

use models::app_state::AppState;

fn main() {
    let state = AppState {
        counter: Mutex::new(0),
        user: Mutex::new(None),
    };

    tauri::Builder::default()
        .manage(state)
        .invoke_handler(tauri::generate_handler![
            commands::get_counter,
            commands::increment_counter,
            commands::set_user
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
```

### Utiliser l'État dans Commands

```rust
// src-tauri/src/commands/mod.rs
use crate::models::app_state::{AppState, User};

#[tauri::command]
fn get_counter(state: State<AppState>) -> i32 {
    let counter = state.counter.lock().unwrap();
    *counter
}

#[tauri::command]
fn increment_counter(state: State<AppState>) -> i32 {
    let mut counter = state.counter.lock().unwrap();
    *counter += 1;
    *counter
}

#[tauri::command]
fn set_user(name: String, state: State<AppState>) {
    let mut user = state.user.lock().unwrap();
    *user = Some(User {
        id: uuid::Uuid::new_v4().to_string(),
        name,
    });
}

#[tauri::command]
fn get_user(state: State<AppState>) -> Option<User> {
    let user = state.user.lock().unwrap();
    user.clone()
}
```

## Gestion d'Erreurs

### Custom Error Type

```rust
// src-tauri/src/error.rs
#[derive(Debug, thiserror::Error)]
pub enum AppError {
    #[error("IO error: {0}")]
    Io(#[from] std::io::Error),

    #[error("Serialization error: {0}")]
    Serialization(#[from] serde_json::Error),

    #[error("Database error: {0}")]
    Database(String),

    #[error("Not found")]
    NotFound,

    #[error("Unauthorized")]
    Unauthorized,
}

// Implémenter serde::Serialize pour l'envoi au frontend
impl serde::Serialize for AppError {
    fn serialize<S>(&self, serializer: S) -> Result<S::Ok, S::Error>
    where
        S: serde::Serializer,
    {
        serializer.serialize_str(&self.to_string())
    }
}

pub type Result<T> = std::result::Result<T, AppError>;
```

### Utiliser les Erreurs

```rust
#[tauri::command]
async fn read_file(path: String) -> Result<String, AppError> {
    let content = std::fs::read_to_string(&path)?;
    Ok(content)
}

#[tauri::command]
fn get_user(id: String, state: State<AppState>) -> Result<User, AppError> {
    let db = state.db.lock().unwrap();

    db.get_user(&id)?
        .ok_or(AppError::NotFound)
}
```

## Base de Données (SQLite)

### Dépendances

```toml
# src-tauri/Cargo.toml
[dependencies]
rusqlite = { version = "0.32", features = ["bundled"] }
tokio = { version = "1", features = ["full"] }
serde = { version = "1", features = ["derive"] }
serde_json = "1"
```

### Database Service

```rust
// src-tauri/src/services/database.rs
use rusqlite::{Connection, Result as SqliteResult};
use std::sync::Mutex;
use tauri::State;

pub struct Database {
    conn: Mutex<Connection>,
}

impl Database {
    pub fn new(db_path: &str) -> SqliteResult<Self> {
        let conn = Connection::open(db_path)?;

        // Créer les tables
        conn.execute(
            "CREATE TABLE IF NOT EXISTS users (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                email TEXT NOT NULL,
                created_at TEXT NOT NULL
            )",
            [],
        )?;

        Ok(Self {
            conn: Mutex::new(conn),
        })
    }

    pub fn create_user(&self, name: &str, email: &str) -> SqliteResult<String> {
        let id = uuid::Uuid::new_v4().to_string();
        let created_at = chrono::Utc::now().to_rfc3339();

        let conn = self.conn.lock().unwrap();
        conn.execute(
            "INSERT INTO users (id, name, email, created_at) VALUES (?1, ?2, ?3, ?4)",
            [&id, name, email, &created_at],
        )?;

        Ok(id)
    }

    pub fn get_user(&self, id: &str) -> SqliteResult<Option<User>> {
        let conn = self.conn.lock().unwrap();
        let mut stmt = conn.prepare("SELECT id, name, email FROM users WHERE id = ?1")?;

        let user = stmt
            .query_row([id], |row| {
                Ok(User {
                    id: row.get(0)?,
                    name: row.get(1)?,
                    email: row.get(2)?,
                })
            })
            .optional()?;

        Ok(user)
    }

    pub fn list_users(&self) -> SqliteResult<Vec<User>> {
        let conn = self.conn.lock().unwrap();
        let mut stmt = conn.prepare("SELECT id, name, email FROM users")?;

        let users = stmt
            .query_map([], |row| {
                Ok(User {
                    id: row.get(0)?,
                    name: row.get(1)?,
                    email: row.get(2)?,
                })
            })?
            .collect::<SqliteResult<Vec<_>>>()?;

        Ok(users)
    }
}

#[derive(Debug, Clone, serde::Serialize)]
pub struct User {
    pub id: String,
    pub name: String,
    pub email: String,
}
```

### Commands Database

```rust
// src-tauri/src/commands/database.rs
use crate::services::database::{Database, User};
use crate::error::{AppError, Result};
use tauri::State;

#[tauri::command]
async fn create_user(
    name: String,
    email: String,
    db: State<Database>,
) -> Result<String, AppError> {
    let id = db.create_user(&name, &email)
        .map_err(|e| AppError::Database(e.to_string()))?;
    Ok(id)
}

#[tauri::command]
fn get_user(id: String, db: State<Database>) -> Result<Option<User>, AppError> {
    db.get_user(&id)
        .map_err(|e| AppError::Database(e.to_string()))
}

#[tauri::command]
fn list_users(db: State<Database>) -> Result<Vec<User>, AppError> {
    db.list_users()
        .map_err(|e| AppError::Database(e.to_string()))
}
```

## HTTP Requests

### Dépendances

```toml
[dependencies]
reqwest = { version = "0.12", features = ["json"] }
```

### Commands HTTP

```rust
#[tauri::command]
async fn fetch_users() -> Result<Vec<User>, AppError> {
    let response = reqwest::get("https://api.example.com/users")
        .await
        .map_err(|e| AppError::Http(e.to_string()))?;

    let users: Vec<User> = response
        .json()
        .await
        .map_err(|e| AppError::Serialization(e.to_string()))?;

    Ok(users)
}

#[tauri::command]
async fn post_user(name: String, email: String) -> Result<User, AppError> {
    let client = reqwest::Client::new();
    let response = client
        .post("https://api.example.com/users")
        .json(&serde_json::json!({
            "name": name,
            "email": email
        }))
        .send()
        .await
        .map_err(|e| AppError::Http(e.to_string()))?;

    let user: User = response
        .json()
        .await
        .map_err(|e| AppError::Serialization(e.to_string()))?;

    Ok(user)
}
```

## File System

### Commands Fichier

```rust
#[tauri::command]
async fn read_file(path: String) -> Result<String, AppError> {
    std::fs::read_to_string(&path)
        .map_err(|e| AppError::Io(e))
}

#[tauri::command]
async fn write_file(path: String, content: String) -> Result<(), AppError> {
    std::fs::write(&path, content)
        .map_err(|e| AppError::Io(e))
}

#[tauri::command]
async fn list_files(dir: String) -> Result<Vec<String>, AppError> {
    let entries = std::fs::read_dir(&dir)
        .map_err(|e| AppError::Io(e))?;

    let mut files = Vec::new();
    for entry in entries {
        let entry = entry.map_err(|e| AppError::Io(e))?;
        let path = entry.path();
        if path.is_file() {
            if let Some(name) = path.file_name() {
                if let Some(name) = name.to_str() {
                    files.push(name.to_string());
                }
            }
        }
    }

    Ok(files)
}
```

## Enregistrement des Commands

```rust
// src-tauri/src/main.rs
mod commands;
mod error;
mod models;
mod services;

use commands::{app::*, database::*};

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            // App commands
            greet,
            get_app_version,
            // Database commands
            create_user,
            get_user,
            list_users,
            // File commands
            read_file,
            write_file,
            list_files,
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
```

## Configuration Cargo

```toml
# src-tauri/Cargo.toml complet
[package]
name = "my-app"
version = "1.0.0"
edition = "2021"

[build-dependencies]
tauri-build = { version = "2", features = [] }

[dependencies]
tauri = { version = "2", features = ["devtools"] }
tauri-plugin-shell = "2"
tauri-plugin-dialog = "2"
tauri-plugin-fs = "2"
serde = { version = "1", features = ["derive"] }
serde_json = "1"
thiserror = "1"
uuid = { version = "1", features = ["v4", "serde"] }
chrono = { version = "0.4", features = ["serde"] }
rusqlite = { version = "0.32", features = ["bundled"] }
reqwest = { version = "0.12", features = ["json"] }
tokio = { version = "1", features = ["full"] }

[features]
default = ["custom-protocol"]
custom-protocol = ["tauri/custom-protocol"]
```
