---
name: tauri
description: This skill should be used when the user asks to "create a Tauri app", "Tauri window management", "Tauri Rust backend", "Tauri with Nuxt", "Tauri frontend integration", "Tauri commands", "Tauri events", "Tauri build", or works with Tauri v2. Covers Tauri 2 with Rust backend, WebView frontend, Nuxt/Nuxtor integration, commands, events, window management, dialogs, file system, and cross-platform builds for Windows/macOS/Linux.
version: 1.0.0
user-invocable: true
category: cross-platform
tags: [tauri, rust, desktop, nuxt, vue, webview, cross-platform]
related-skills: nuxt-ui, vue-js, laravel, nativephp
references: references/overview.md, references/rust-backend.md, references/nuxt-integration.md, references/commands-events.md, references/patterns.md, references/gotchas.md
versions:
  tauri: "2.0"
  rust: "1.70+"
  nuxt: "4.0"
license: MIT
---

# Tauri Skill

Framework pour créer des applications desktop légères avec Rust backend + WebView frontend.

## Quick Start

**Installation**: `npm install -D @tauri-apps/cli` ou `cargo install tauri-cli`

**Setup Nuxt + Tauri**: Utiliser le template **nuxtor** ou suivre le guide d'intégration officiel

```bash
# Avec nuxtor (recommandé)
git clone https://github.com/NicolaSpadari/nuxtor.git
cd nuxtor
bun install

# Ou setup manuel
npm create tauri-app@latest
# Choisir Nuxt comme frontend
```

## When to Use

Activez ce skill quand :
- Créer une application desktop avec Tauri
- Intégrer Tauri avec Nuxt/Vue
- Créer des commands Rust (backend)
- Gérer les events entre frontend et Rust
- Builder pour Windows/macOS/Linux
- Utiliser les APIs natives (filesystem, dialogs, etc.)

## Critical Rules

1. **SSG obligatoire avec Nuxt** : `ssr: false` dans `nuxt.config.ts`
2. **FrontendDist correct** : `../dist` dans `tauri.conf.json`
3. **Rust 1.70+ requis** : Pour Tauri 2
4. **Commands pour la logique backend** : Tout code métier lourd en Rust
5. **Capabilities pour la sécurité** : Définir les permissions dans `capabilities/`

## Reference Guide

| Concept | Reference | Quand consulter |
|---------|-----------|-----------------|
| Installation & Setup | [overview.md](references/overview.md) | Première installation |
| Rust Backend | [rust-backend.md](references/rust-backend.md) | Commands, state, logique |
| Nuxt Integration | [nuxt-integration.md](references/nuxt-integration.md) | Setup avec Nuxt/nuxtor |
| Commands & Events | [commands-events.md](references/commands-events.md) | Communication FE/BE |
| Patterns | [patterns.md](references/patterns.md) | Architecture et patterns |
| Pièges courants | [gotchas.md](references/gotchas.md) | Debugging et problèmes |

## Quick Reference

### Tauri CLI Commands

```bash
# Créer un nouveau projet
npm create tauri-app@latest

# Dev server
npm run tauri dev

# Build pour la plateforme actuelle
npm run tauri build

# Build pour toutes les plateformes
npm run tauri build -- --target universal
```

### nuxtor Setup

```bash
# Cloner le template
git clone https://github.com/NicolaSpadari/nuxtor.git my-app
cd my-app
bun install

# Dev (frontend sur :3000, tauri sur :3001)
bun run dev

# Build
bun run build
```

### Structure avec nuxtor

```
my-app/
├── src/                    # Rust backend
│   ├── lib.rs             # Commands Rust
│   └── main.rs            # Point d'entrée
├── src-tauri/             # Configuration Tauri
│   ├── tauri.conf.json    # Config principale
│   ├── capabilities/      # Permissions
│   └── icons/             # Icônes app
├── nuxt.config.ts         # Config Nuxt (ssr: false!)
├── app.vue                # Frontend Nuxt
└── package.json
```

### Rust Command (Backend)

```rust
// src-tauri/src/lib.rs
#[tauri::command]
fn greet(name: &str) -> String {
    format!("Hello, {}! You've been greeted from Rust!", name)
}

// Dans main.rs, enregistrer:
fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![greet])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
```

### Invoke depuis le Frontend

```typescript
// app.vue ou composant Nuxt
import { invoke } from '@tauri-apps/api/core'

const greeting = await invoke('greet', { name: 'World' })
console.log(greeting) // "Hello, World! You've been greeted from Rust!"
```

### Window Management

```typescript
import { getCurrentWindow } from '@tauri-apps/api/window'

const window = getCurrentWindow()

// Méthodes fenêtre
await window.setTitle('My App')
await window.setSize({ width: 800, height: 600 })
await window.minimize()
await window.maximize()
await window.close()
```

### Dialogs

```typescript
import { ask, message, save, open } from '@tauri-apps/plugin-dialog'

// Confirmation
const confirmed = await ask('Are you sure?', {
  title: 'Confirm Action',
  kind: 'warning'
})

// Message
await message('Operation completed!', {
  title: 'Success',
  kind: 'info'
})

// File dialog
const selected = await open({
  multiple: false,
  filters: [{
    name: 'Images',
    extensions: ['png', 'jpg', 'jpeg']
  }]
})
```

### Events

```typescript
import { emit, listen } from '@tauri-apps/api/event'

// Émettre un event (frontend -> Rust)
emit('frontend-event', { data: 'hello' })

// Écouter un event (Rust -> frontend)
const unlisten = await listen('rust-event', (event) => {
  console.log('Received:', event.payload)
})

// Clean up
unlisten()
```

## Configuration tauri.conf.json

```json
{
  "$schema": "https://schema.tauri.app/config/2",
  "productName": "My App",
  "version": "1.0.0",
  "identifier": "com.example.myapp",
  "build": {
    "frontendDist": "../dist",
    "devUrl": "http://localhost:3000"
  },
  "app": {
    "windows": [{
      "title": "My App",
      "width": 1200,
      "height": 800,
      "resizable": true,
      "fullscreen": false
    }]
  },
  "bundle": {
    "active": true,
    "targets": ["dmg", "msi", "appimage"]
  }
}
```

## Nuxt Configuration Importante

```typescript
// nuxt.config.ts
export default defineNuxtConfig({
  ssr: false,  // OBLIGATOIRE pour Tauri!
  devServer: {
    port: 3000  // Par défaut
  },
  // Pour Tauri v2 avec Nuxt Bridge
  modules: ['@tauri-apps/sdk']
})
```

## Capacities (Permissions)

```json
// src-tauri/capabilities/default.json
{
  "$schema": "https://tauri.app/schemas/2.0/capability.json",
  "identifier": "default",
  "description": "Default capabilities",
  "windows": ["main"],
  "permissions": [
    "core:default",
    "dialog:default",
    "fs:default",
    "path:default",
    "shell:default"
  ]
}
```

## Ressources

- [Tauri v2 Docs](https://v2.tauri.app/)
- [Nuxtor Template](https://github.com/NicolaSpadari/nuxtor)
- [Tauri + Nuxt Guide](https://v2.tauri.app/start/frontend/nuxt/)
- [Tauri Discord](https://tauri.app/discord)
