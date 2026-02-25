# Tauri Gotchas - Pièges Courants

## 1. SSR Activé avec Nuxt

**Symptôme** : Page blanche ou erreur "Cannot GET /"

**Cause** : Nuxt avec SSR actif ne fonctionne pas avec Tauri

**Solution** :

```typescript
// nuxt.config.ts
export default defineNuxtConfig({
  ssr: false,  // OBLIGATOIRE pour Tauri
})
```

## 2. frontendDist Incorrect

**Symptôme** : Tauri ne trouve pas les fichiers du frontend

**Cause** : `frontendDist` ne pointe pas vers le bon dossier

**Solution** :

```json
// tauri.conf.json
{
  "build": {
    "frontendDist": "../dist"  // Doit matcher le dossier de build Nuxt
  }
}
```

Avec Nuxt, vérifier que `build.generate.dir` correspond :

```typescript
// nuxt.config.ts
export default defineNuxtConfig({
  build: {
    generate: {
      dir: '../dist',  // Doit matcher frontendDist
    },
  },
})
```

## 3. Rust Non Installé

**Symptôme** : `cargo: command not found`

**Cause** : Rust toolchain n'est pas installé

**Solution** :

```bash
# Installer Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Recharger le PATH
source $HOME/.cargo/env

# Vérifier
rustc --version  # 1.70+ requis
cargo --version
```

## 4. Hot Reload Ne Fonctionne Pas

**Symptôme** : Les modifications ne s'affichent pas

**Cause** : Plusieurs causes possibles

**Solution** :

```bash
# 1. Vérifier que tauri dev tourne
npm run tauri:dev

# 2. Vérifier la config tauri.conf.json
{
  "build": {
    "beforeDevCommand": "npm run dev",  // Doit lancer le frontend
    "devUrl": "http://localhost:3000"
  }
}

# 3. Vérifier les logs
RUST_LOG=debug npm run tauri:dev

# 4. Clear et rebuild
rm -rf dist/
rm -rf src-tauri/target/
npm run tauri:dev
```

## 5. Command Non Trouvé

**Symptôme** : `command not found` dans la console frontend

**Cause** : Command n'est pas enregistré dans `invoke_handler`

**Solution** :

```rust
// src-tauri/src/main.rs
mod commands;

// ❌ Oublié d'ajouter le command
fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            commands::greet,
            // commands::my_command,  // ❌ Manquant!
        ])
        .run(tauri::generate_context!())
        .expect("error");
}

// ✅ Ajouter tous les commands
fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            commands::greet,
            commands::my_command,  // ✅ Ajouté
        ])
        .run(tauri::generate_context!())
        .expect("error");
}
```

## 6. Build Échoue sur Windows

**Symptôme** : Erreur de compilation C++

**Cause** : Microsoft C++ Build Tools manquant

**Solution** :

```powershell
# Installer Visual Studio Build Tools
# https://visualstudio.microsoft.com/downloads/

# Ou installer via winget
winget install Microsoft.VisualStudio.2022.BuildTools

# Pendant l'installation, sélectionner:
# - C++ build tools
# - Windows 10/11 SDK
```

## 7. Build Échoue sur macOS

**Symptôme** : `xcrun: error: invalid active developer path`

**Cause** : Xcode Command Line Tools manquant

**Solution** :

```bash
# Installer Xcode Command Line Tools
xcode-select --install

# Accepter la licence
sudo xcodebuild -license accept

# Vérifier
xcode-select -p
```

## 8. Build Échoue sur Linux

**Symptôme** : Erreurs de linking webkit2gtk

**Cause** : Dépendances manquantes

**Solution** :

```bash
# Ubuntu/Debian
sudo apt install libwebkit2gtk-4.1-dev \
    build-essential \
    curl \
    wget \
    file \
    libxdo-dev \
    libssl-dev \
    libayatana-appindicator3-dev \
    librsvg2-dev

# Fedora
sudo dnf install webkit2gtk4.1-devel \
    openssl-devel \
    curl \
    wget \
    file \
    libappindicator-gtk3-devel \
    librsvg2-devel
```

## 9. Error: Command Not Allowed

**Symptôme** : `Command not allowed` dans la console

**Cause** : Permission manquante dans capabilities

**Solution** :

```json
// src-tauri/capabilities/default.json
{
  "identifier": "default",
  "windows": ["main"],
  "permissions": [
    "core:default",
    "core:window:allow-maximize",  // Ajouter les permissions nécessaires
    "core:window:allow-minimize",
    "dialog:allow-open"  // Ajouter pour les dialogs
  ]
}
```

## 10. State Non Partagé

**Symptôme** : `State<T>` not found ou valeurs différentes entre commands

**Cause** : State non enregistré avec `.manage()`

**Solution** :

```rust
// ❌ Oublié de manage le state
fn main() {
    let state = MyState::new();
    tauri::Builder::default()
        // .manage(state)  // ❌ Manquant!
        .invoke_handler(tauri::generate_handler![get_value])
}

// ✅ Ajouter manage
fn main() {
    let state = MyState::new();
    tauri::Builder::default()
        .manage(state)  // ✅ Ajouté
        .invoke_handler(tauri::generate_handler![get_value])
}
```

## 11. Memory Leak avec Listeners

**Symptôme** : Mémoire qui augmente avec le temps

**Cause** : Listeners non supprimés

**Solution** :

```typescript
// ❌ Mauvais: Pas de cleanup
await listen('my-event', callback)

// ✅ Bon: Cleanup
const unlisten = await listen('my-event', callback)

// Dans onUnmounted (Vue) ou cleanup (composables)
onUnmounted(() => {
  unlisten()
})
```

## 12. Async/Await Incorrect

**Symptôme** : Command se termine immédiatement sans résultat

**Cause** : Oublier `await` sur les commands async

**Solution** :

```typescript
// ❌ Mauvais
const result = invoke('long_operation')  // Renvoie une Promise

// ✅ Bon
const result = await invoke('long_operation')
```

## 13. Package Manager Conflit

**Symptôme** : Erreur avec bun vs npm

**Cause** : nuxtor utilise bun mais vous utilisez npm

**Solution** :

```bash
# Avec nuxtor, utiliser bun
bun install
bun run dev

# Ou changer package.json pour npm
{
  "scripts": {
    "dev": "nuxt dev",  # Pas bun run dev
  }
}
```

## 14. Dépendances Rust Compilent Lentement

**Symptôme** : Premier build très long

**Cause** : Compilation des dépendances Rust

**Solution** :

```bash
# Utiliser le cache Cargo
# ~/.cargo/config
[build]
# Utiliser le cache

# Pour accélérer les rebuilds
# Seul le code modifié est recompilé

# Pour le build de release
cargo build --release  # Plus lent mais optimisé
```

## 15. Error Handling Incorrect

**Symptôme** : Erreurs non gérées dans le frontend

**Cause** : Ne pas catcher les erreurs Tauri

**Solution** :

```typescript
// ❌ Mauvais
const result = await invoke('might_fail')

// ✅ Bon
try {
  const result = await invoke('might_fail')
} catch (error) {
  console.error('Command failed:', error)
  // Afficher l'erreur à l'utilisateur
}
```

## 16. Icons Incorrects

**Symptôme** : L'app utilise l'icône par défaut Tauri

**Cause** : Icônes non générées ou incorrectes

**Solution** :

```bash
# Générer les icônes depuis une image source
npm run tauri icon path/to/source-icon.png

# Vérifier que les icônes existent
ls src-tauri/icons/
# 32x32.png, 128x128.png, icon.icns, icon.ico

# Vérifier la config
{
  "bundle": {
    "icon": [
      "icons/32x32.png",
      "icons/128x128.png",
      "icons/icon.icns",
      "icons/icon.ico"
    ]
  }
}
```

## 17. Portable vs MSI sur Windows

**Symptôme** : Installation demandée à chaque lancement

**Cause** : Build en mode portable au lieu de MSI

**Solution** :

```json
{
  "bundle": {
    "targets": ["msi", "nsis"]  // Pour installer
    // ou
    // "targets": ["exe"]  // Pour portable
  }
}
```

## 18. Cross-Compilation

**Symptôme** : Ne peut pas build pour une autre plateforme

**Cause** : Cross-compilation Rust complexe

**Solution** :

```bash
# Utiliser GitHub Actions pour cross-compiler
# .github/workflows/build.yml

name: Build
on: [push]

jobs:
  build:
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@v4
      - uses: dtolnay/rust-toolchain@stable
      - uses: actions/setup-node@v4
      - run: npm install
      - run: npm run tauri build
```

## Debug Checklist

Quand quelque chose ne marche pas :

1. **Logs Rust** : `RUST_LOG=debug npm run tauri dev`
2. **Logs Frontend** : Ouvrir DevTools (F12)
3. **Vérifier tauri.conf.json** : Chemins et commandes corrects
4. **Vérifier capabilities** : Permissions accordées
5. **Clean rebuild** : `rm -rf dist/ src-tauri/target/`
6. **Vérifier Rust** : `rustc --version` (1.70+)
7. **Vérifier Node** : `node -v` (18+)
8. **Logs système** : `/var/log/syslog` (Linux), Console.app (macOS)
9. **Tauri docs** : https://v2.tauri.app/
10. **Discord** : https://tauri.app/discord
