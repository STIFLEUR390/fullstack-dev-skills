# Tauri + Nuxt 4 Integration

Guide complet pour intégrer Tauri v2 avec Nuxt 4.

## nuxtor - Template Recommandé

Le template **nuxtor** est le point de départ idéal pour un projet Tauri + Nuxt.

```bash
git clone https://github.com/NicolaSpadari/nuxtor.git my-app
cd my-app
bun install  # ou npm install
bun run dev
```

**Caractéristiques de nuxtor:**
- Nuxt 4 + Tauri 2
- NuxtUI 4 (composants UI)
- TailwindCSS v4
- UnoCSS (optionnel)
- Configuration optimisée
- Exemples de commands et events

## Configuration Nuxt 4 pour Tauri

### nuxt.config.ts

```typescript
// nuxt.config.ts
export default defineNuxtConfig({
  // IMPORTANTE: Désactiver SSR pour Tauri
  ssr: false,

  // Dev server
  devServer: {
    port: 3000,
  },

  // Modules Tauri
  modules: ['@tauri-apps/sdk'],

  // Build configuration
  build: {
    // Output directory pour Tauri
    generate: {
      dir: '../dist',  // Relatif à src-tauri/
    },
  },

  // Vite config (Tauri utilise Vite)
  vite: {
    // Optimizations
    optimizeDeps: {
      include: ['@tauri-apps/api/core'],
    },
  },

  // Compatibility
  compatibilityDate: '2024-11-01',
})
```

### Configuration Importante

| Config | Valeur | Pourquoi |
|--------|--------|----------|
| `ssr` | `false` | Tauri ne supporte que SSG |
| `devServer.port` | `3000` | Par défaut pour nuxtor |
| `build.generate.dir` | `../dist` | Doit matcher `frontendDist` |

## tauri.conf.json

### Configuration Complète

```json
{
  "$schema": "https://schema.tauri.app/config/2",
  "productName": "My Nuxt App",
  "version": "1.0.0",
  "identifier": "com.example.mynuxtapp",
  "build": {
    "frontendDist": "../dist",
    "devUrl": "http://localhost:3000",
    "beforeDevCommand": "bun run dev",
    "beforeBuildCommand": "bun run generate"
  },
  "app": {
    "windows": [{
      "title": "My Nuxt App",
      "width": 1200,
      "height": 800,
      "resizable": true,
      "fullscreen": false,
      "transparent": false,
      " decorations": true
    }],
    "security": {
      "csp": null
    }
  },
  "bundle": {
    "active": true,
    "targets": ["dmg", "msi", "appimage"],
    "icon": [
      "icons/32x32.png",
      "icons/128x128.png",
      "icons/128x128@2x.png",
      "icons/icon.icns",
      "icons/icon.ico"
    ]
  },
  "plugins": {
    "shell": {
      "open": true
    },
    "dialog": {
      "scope": [
        {
          "allow": ["**"],
          "deny": []
        }
      ]
    },
    "fs": {
      "scope": ["**"]
    }
  }
}
```

### Structure avec Nuxt

```
my-app/
├── src/                        # Source Nuxt
│   ├── app.vue                # Composant racine
│   ├── pages/                 # Routes Nuxt
│   │   ├── index.vue
│   │   └── about.vue
│   ├── components/            # Composants Vue
│   └── composables/           # Composables Nuxt
│       └── useTauri.ts
├── src-tauri/                 # Rust + Config Tauri
│   ├── src/
│   │   ├── lib.rs             # Commands Rust
│   │   └── main.rs
│   ├── tauri.conf.json
│   └── capabilities/
│       └── default.json
├── nuxt.config.ts
├── package.json
└── tsconfig.json
```

## Composables Tauri pour Nuxt

### useTauri Composable

```typescript
// composables/useTauri.ts
import { invoke } from '@tauri-apps/api/core'
import { emit, listen } from '@tauri-apps/api/event'
import { getCurrentWindow } from '@tauri-apps/api/window'

export const useTauri = () => {
  const invokeCommand = async <T>(command: string, args?: Record<string, unknown>) => {
    try {
      return await invoke<T>(command, args)
    } catch (error) {
      console.error(`Tauri command error (${command}):`, error)
      throw error
    }
  }

  const emitEvent = (event: string, payload?: unknown) => {
    emit(event, payload)
  }

  const listenEvent = async <T>(event: string, callback: (payload: T) => void) => {
    return await listen<T>(event, (event) => {
      callback(event.payload)
    })
  }

  const window = getCurrentWindow()

  return {
    invokeCommand,
    emitEvent,
    listenEvent,
    window,
  }
}
```

### Utilisation dans les Pages

```vue
<!-- pages/index.vue -->
<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useTauri } from '~/composables/useTauri'

const { invokeCommand, listenEvent } = useTauri()

const greeting = ref('')

// Appeler une commande Rust
const greet = async (name: string) => {
  greeting.value = await invokeCommand('greet', { name })
}

// Écouter un event Rust
onMounted(async () => {
  const unlisten = await listenEvent('rust-event', (data: any) => {
    console.log('Event reçu:', data)
  })

  onUnmounted(() => {
    unlisten()
  })
})
</script>

<template>
  <div>
    <h1>{{ greeting || 'Hello from Nuxt!' }}</h1>
    <input v-model="name" placeholder="Your name" />
    <button @click="greet(name)">Greet</button>
  </div>
</template>
```

## Window Management

### Composable useWindow

```typescript
// composables/useWindow.ts
import { getCurrentWindow } from '@tauri-apps/api/window'

export const useWindow = () => {
  const window = getCurrentWindow()

  const minimize = async () => await window.minimize()
  const maximize = async () => await window.maximize()
  const close = async () => await window.close()
  const hide = async () => await window.hide()
  const show = async () => await window.show()
  const setTitle = async (title: string) => await window.setTitle(title)
  const setSize = async (width: number, height: number) =>
    await window.setSize({ width, height })
  const setFullscreen = async (fullscreen: boolean) =>
    await window.setFullscreen(fullscreen)

  return {
    window,
    minimize,
    maximize,
    close,
    hide,
    show,
    setTitle,
    setSize,
    setFullscreen,
  }
}
```

## Dialogs

### Composable useDialog

```typescript
// composables/useDialog.ts
import { ask, message, save, open } from '@tauri-apps/plugin-dialog'

export const useDialog = () => {
  const confirm = async (msg: string, title?: string) => {
    return await ask(msg, {
      title: title || 'Confirm',
      kind: 'warning',
    })
  }

  const alert = async (msg: string, title?: string, kind: 'info' | 'warning' | 'error' = 'info') => {
    await message(msg, {
      title: title || 'Alert',
      kind,
    })
  }

  const openFile = async (options?: {
    multiple?: boolean
    filters?: Array<{ name: string; extensions: string[] }>
  }) => {
    return await open({
      multiple: options?.multiple || false,
      filters: options?.filters,
    })
  }

  const saveFile = async (options?: {
    defaultPath?: string
    filters?: Array<{ name: string; extensions: string[] }>
  }) => {
    return await save({
      defaultPath: options?.defaultPath,
      filters: options?.filters,
    })
  }

  return {
    confirm,
    alert,
    openFile,
    saveFile,
  }
}
```

## State Management

### avec Pinia + Tauri

```typescript
// stores/user.ts
import { defineStore } from 'pinia'
import { useTauri } from '~/composables/useTauri'

export const useUserStore = defineStore('user', {
  state: () => ({
    user: null as any,
    users: [] as any[],
  }),

  actions: {
    async fetchUsers() {
      const { invokeCommand } = useTauri()
      this.users = await invokeCommand('list_users')
    },

    async createUser(name: string, email: string) {
      const { invokeCommand } = useTauri()
      const id = await invokeCommand('create_user', { name, email })
      await this.fetchUsers()
      return id
    },

    async getUser(id: string) {
      const { invokeCommand } = useTauri()
      this.user = await invokeCommand('get_user', { id })
    },
  },
})
```

## File System Access

### Composable useFileSystem

```typescript
// composables/useFileSystem.ts
import { invoke } from '@tauri-apps/api/core'
import { open, save } from '@tauri-apps/plugin-dialog'

export const useFileSystem = () => {
  const readFile = async (path: string) => {
    return await invoke('read_file', { path })
  }

  const writeFile = async (path: string, content: string) => {
    return await invoke('write_file', { path, content })
  }

  const openFileDialog = async () => {
    return await open({
      multiple: false,
    })
  }

  const saveFileDialog = async (defaultPath: string) => {
    return await save({
      defaultPath,
    })
  }

  return {
    readFile,
    writeFile,
    openFileDialog,
    saveFileDialog,
  }
}
```

## Scripts NPM

```json
{
  "scripts": {
    "dev": "nuxt dev",
    "build": "nuxt build",
    "generate": "nuxt generate",
    "tauri": "tauri",
    "tauri:dev": "tauri dev",
    "tauri:build": "tauri build",
    "tauri:build:debug": "tauri build -- --debug"
  }
}
```

## Hot Reload avec Nuxt 4

Le hot reload fonctionne automatiquement avec:
- Frontend Nuxt sur `http://localhost:3000`
- Tauri qui observe les changements

```bash
# Dev server avec hot reload
bun run tauri:dev

# Ou séparément
# Terminal 1
bun run dev

# Terminal 2
bun run tauri dev
```

## Plugins Nuxt

### Plugin Tauri Auto-import

```typescript
// plugins/tauri.ts
export default defineNuxtPlugin(() => {
  // Les composables Tauri sont auto-importés
  // Rien à faire ici si utilise useTauri()
})
```

## Exemple Complet

### Commande Rust (src-tauri/src/lib.rs)

```rust
#[tauri::command]
fn greet(name: &str) -> String {
    format!("Hello, {} from Rust + Nuxt!", name)
}

#[tauri::command]
async fn fetch_data() -> Result<Vec<User>, String> {
    // Simulation
    Ok(vec![
        User { id: "1".to_string(), name: "Alice".to_string() },
        User { id: "2".to_string(), name: "Bob".to_string() },
    ])
}

#[derive(serde::Serialize)]
struct User {
    id: String,
    name: String,
}
```

### Page Nuxt (pages/index.vue)

```vue
<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useTauri } from '~/composables/useTauri'

const { invokeCommand } = useTauri()

const greeting = ref('')
const users = ref([])

const greet = async () => {
  greeting.value = await invokeCommand('greet', { name: 'World' })
}

const loadData = async () => {
  users.value = await invokeCommand('fetch_data')
}

onMounted(() => {
  greet()
  loadData()
})
</script>

<template>
  <div class="p-8">
    <h1 class="text-2xl font-bold mb-4">Tauri + Nuxt 4</h1>
    <p class="mb-4">{{ greeting }}</p>
    <div class="space-y-2">
      <div v-for="user in users" :key="user.id" class="p-2 bg-gray-100 rounded">
        {{ user.name }}
      </div>
    </div>
  </div>
</template>
```

## Ressources

- [nuxtor GitHub](https://github.com/NicolaSpadari/nuxtor)
- [Tauri + Nuxt Guide](https://v2.tauri.app/start/frontend/nuxt/)
- [Nuxt 4 Docs](https://nuxt.com)
