# Tauri - Vue d'Ensemble

Tauri est un framework pour créer des applications desktop légères, sécurisées et performantes avec un backend Rust et un frontend WebView.

## Caractéristiques

| Caractéristique | Description |
|-----------------|-------------|
| **Backend** | Rust (sûr, performant) |
| **Frontend** | WebView natif du système (WebKit, WebView2, webkitgtk) |
| **Taille bundle** | ~10MB vs ~100MB+ pour Electron |
| **Mémoire** | ~50MB vs ~200MB+ pour Electron |
| **Démarrage** | Sub-1 seconde |
| **Plateformes** | Windows, macOS, Linux (mobile en beta) |
| **Sécurité** | Capabilities system, audits de sécurité |

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Tauri Application                         │
├─────────────────────────────────────────────────────────────┤
│  Frontend (Nuxt, Vue, React, Svelte, etc.)                  │
│  └── WebView (WebKit, WebView2, webkitgtk)                  │
├─────────────────────────────────────────────────────────────┤
│  Tauri API (Invoke commands, Events, Window, Dialog, etc.)  │
├─────────────────────────────────────────────────────────────┤
│  Rust Backend (Commands, State, Business Logic)              │
├─────────────────────────────────────────────────────────────┤
│  Platform APIs (File System, Shell, HTTP, etc.)              │
├─────────────────────────────────────────────────────────────┤
│  Operating System (Windows, macOS, Linux)                   │
└─────────────────────────────────────────────────────────────┘
```

## Prérequis

### Outils requis

- **Rust 1.70+** : Pour le backend
- **Node.js 18+** : Pour le frontend
- **Package manager** : npm, pnpm, yarn, ou bun

### Windows

```powershell
# Installer Visual Studio C++ Build Tools
# https://visualstudio.microsoft.com/downloads/

# Installer Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Vérifier
rustc --version
cargo --version
```

### macOS

```bash
# Installer Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Installer Xcode Command Line Tools
xcode-select --install
```

### Linux

```bash
# Installer les dépendances
sudo apt update
sudo apt install libwebkit2gtk-4.1-dev \
    build-essential \
    curl \
    wget \
    file \
    libxdo-dev \
    libssl-dev \
    libayatana-appindicator3-dev \
    librsvg2-dev

# Installer Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

## Installation

### Via npm (recommandé)

```bash
# Créer un nouveau projet
npm create tauri-app@latest

# Sélectionner:
# - Frontend: Nuxt, Vue, React, etc.
# - Package manager: npm, pnpm, yarn, bun

# Ou ajouter à un projet existant
npm install -D @tauri-apps/cli
npm install @tauri-apps/api
npx tauri init
```

### Via Cargo

```bash
cargo install tauri-cli
cargo tauri init
```

### Avec nuxtor (Nuxt + Tauri)

```bash
git clone https://github.com/NicolaSpadari/nuxtor.git my-app
cd my-app
bun install  # ou npm install
bun run dev  # frontend :3000, tauri :3001
```

## Structure de Projet

```
my-app/
├── src/                    # Source frontend (Nuxt, Vue, etc.)
│   ├── components/
│   ├── pages/
│   ├── app.vue
│   └── ...
├── src-tauri/              # Source Rust et config Tauri
│   ├── src/
│   │   ├── lib.rs          # Commands Rust
│   │   ├── main.rs         # Point d'entrée
│   │   └── build.rs        # Build script
│   ├── tauri.conf.json     # Configuration principale
│   ├── capabilities/       # Permissions (Tauri v2)
│   │   └── default.json
│   ├── icons/              # Icônes de l'app
│   ├── Cargo.toml          # Dépendances Rust
│   ├── Cargo.lock
│   └── gen/                # Code généré
├── dist/                   # Build frontend (généré)
├── node_modules/
├── package.json
├── tsconfig.json
├── vite.config.ts / nuxt.config.ts
└── .gitignore
```

## Concepts Fondamentaux

### 1. Commands (Rust → Frontend)

Les commands sont des fonctions Rust exposées au frontend :

```rust
#[tauri::command]
fn my_command(arg: String) -> Result<String, String> {
    Ok(format!("Received: {}", arg))
}

// Enregistrer dans main.rs
tauri::Builder::default()
    .invoke_handler(tauri::generate_handler![my_command])
```

```typescript
// Appeler depuis le frontend
import { invoke } from '@tauri-apps/api/core'
const result = await invoke('my_command', { arg: 'hello' })
```

### 2. Events (Bidirectionnel)

Communication événementielle entre Rust et frontend :

```rust
// Émettre depuis Rust
app.emit("rust-event", "data from rust")?;
```

```typescript
// Écouter dans le frontend
import { listen } from '@tauri-apps/api/event'
const unlisten = await listen('rust-event', (event) => {
  console.log(event.payload)
})
```

### 3. Window Management

Contrôle des fenêtres de l'application :

```typescript
import { getCurrentWindow } from '@tauri-apps/api/window'

const window = getCurrentWindow()
await window.setTitle('My App')
await window.setSize({ width: 800, height: 600 })
```

### 4. Plugins

Tauri utilise un système de plugins pour les fonctionnalités :

| Plugin | Description |
|--------|-------------|
| `dialog` | Boîtes de dialogue (open, save, confirm) |
| `fs` | Système de fichiers |
| `shell` | Exécuter des commandes système |
| `http` | Requêtes HTTP |
| `notification` | Notifications système |
| `global-shortcut` | Raccourcis clavier globaux |
| `os` | Informations système |
| `path` | Manipulation de chemins |

### 5. Capabilities (Tauri v2)

Système de permissions pour la sécurité :

```json
{
  "identifier": "main",
  "windows": ["main"],
  "permissions": [
    "core:window:allow-maximize",
    "core:window:allow-minimize",
    "dialog:allow-open",
    "fs:allow-read-file"
  ]
}
```

## Workflow de Développement

```
1. Créer le projet (npm create tauri-app)
   ↓
2. Configurer le frontend (Nuxt, Vue, etc.)
   ↓
3. Configurer tauri.conf.json
   ↓
4. Créer des commands Rust (src-tauri/src/lib.rs)
   ↓
5. Appeler les commands depuis le frontend
   ↓
6. npm run tauri dev (hot reload)
   ↓
7. npm run tauri build (production)
```

## Frontend Support

Tauri supporte tous les frameworks frontend modernes :

| Framework | Support | Guide |
|-----------|---------|-------|
| **Nuxt** | ✅ Officiel | [v2.tauri.app/start/frontend/nuxt](https://v2.tauri.app/start/frontend/nuxt) |
| **Vue** | ✅ Officiel | [v2.tauri.app/start/frontend/vue](https://v2.tauri.app/start/frontend/vue) |
| **React** | ✅ Officiel | [v2.tauri.app/start/frontend/react](https://v2.tauri.app/start/frontend/react) |
| **Svelte** | ✅ Officiel | [v2.tauri.app/start/frontend/svelte](https://v2.tauri.app/start/frontend/svelte) |
| **Solid** | ✅ Communauté | - |
| **Vanilla JS** | ✅ Officiel | - |

## Commandes CLI Utiles

```bash
# Dev server avec hot reload
npm run tauri dev

# Build pour la plateforme actuelle
npm run tauri build

# Build avec debug info
npm run tauri build -- --debug

# Builder pour une cible spécifique
npm run tauri build -- --target x86_64-pc-windows-msvc

# Info sur la configuration
npm run tauri info

# Générer les icons
npm run tauri icon path/to/icon.png
```

## Build Targets

| Plateforme | Format | Command |
|------------|--------|---------|
| **Windows** | `.exe`, `.msi` | `npm run tauri build` |
| **macOS** | `.app`, `.dmg` | `npm run tauri build` |
| **Linux** | `.AppImage`, `.deb` | `npm run tauri build` |

## Tauri vs Electron vs NativePHP

| Caractéristique | Tauri | Electron | NativePHP |
|-----------------|-------|----------|-----------|
| **Backend** | Rust | Node.js | PHP/Laravel |
| **Frontend** | WebView | Chromium | Chromium/WebView |
| **Taille** | ~10MB | ~100MB+ | ~100MB+ |
| **Mémoire** | ~50MB | ~200MB+ | ~200MB+ |
| **Langage** | Rust | JavaScript/TS | PHP |
| **Learning** | Rust | JS facile | PHP facile |
| **Mobile** | Beta | Non | Oui (v3) |

## Bonnes Pratiques

1. **SSG pour Nuxt** : `ssr: false` dans `nuxt.config.ts`
2. **Commands pour logique** : Code métier lourd en Rust
3. **Capabilities** : Limiter les permissions
4. **Error handling** : Gérer les Result<T, E>
5. **Async commands** : Utiliser `async fn` pour les opérations longues
6. **State management** : Utiliser `tauri::State` pour partager l'état

## Ressources

- [Documentation Tauri v2](https://v2.tauri.app/)
- [GitHub Tauri](https://github.com/tauri-apps/tauri)
- [Awesome Tauri](https://github.com/tauri-apps/awesome-tauri)
- [Discord Tauri](https://tauri.app/discord)
