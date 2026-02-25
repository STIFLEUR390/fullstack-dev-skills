# NativePHP Gotchas - Pièges Courants

## 1. PHP Version

**Symptôme** : `PHP version 8.3 or higher required`

**Cause** : NativePHP nécessite PHP 8.3+, Laravel 11+ (ou Laravel 12)

**Solution** :

```bash
# Vérifier la version PHP
php -v  # Doit être 8.3+

# Upgrader PHP
# macOS
brew upgrade php

# Ubuntu
sudo apt update && sudo apt install php8.3

# Vérifier Laravel
composer show laravel/framework
```

## 2. Node.js Manquant

**Symptôme** : `node: command not found` (desktop v2)

**Cause** : NativePHP Desktop utilise Electron qui nécessite Node.js

**Solution** :

```bash
# Installer Node.js
# macOS
brew install node

# Ubuntu
sudo apt install nodejs npm

# Vérifier
node -v  # 18+ recommandé
npm -v
```

## 3. Hot Reload Ne Fonctionne Pas

**Symptôme** : Les modifications ne s'affichent pas en temps réel

**Cause** : Plusieurs causes possibles

**Solution** :

```bash
# 1. S'assurer que native:serve tourne
php artisan native:serve

# 2. Vider le cache
php artisan native:clear
php artisan optimize:clear

# 3. Vérifier la configuration
# config/nativephp.php
'development' => env('NATIVE_DEV_MODE', true),

# 4. Redémarrer le serveur
# Ctrl+C puis php artisan native:serve
```

## 4. Fenêtre Blanche

**Symptôme** : La fenêtre s'ouvre mais affiche une page blanche

**Cause** : Route invalide, erreur Laravel, ou problème de frontend

**Solution** :

```php
// 1. Vérifier la route
php artisan route:list

// 2. Vérifier les logs
tail -f storage/logs/laravel.log

// 3. Activer le debug
APP_DEBUG=true

// 4. Ouvrir les DevTools
// F12 ou Cmd+Option+I

// 5. Vérifier la route par défaut
// config/nativephp.php
'window' => [
    'title' => 'My App',
    'route' => '/',  // Vérifier que cette route existe
],
```

## 5. Menu Non Affiché

**Symptôme** : Le menu ne s'affiche pas

**Cause** : Menu non enregistré ou mal configuré

**Solution** :

```php
// ❌ Problème: Menu créé mais pas enregistré
Menu::new()
    ->appMenu('My App', [
        Menu::item('Quit')->event('quit'),
    ]);

// ✅ Solution: Enregistrer le menu
Menu::new()
    ->appMenu('My App', [
        Menu::item('Quit')->event('quit'),
    ])
    ->register();

// ✅ Ou dans un ServiceProvider
public function boot(): void
{
    Menu::new()
        ->appMenu('My App', $this->appMenuItems())
        ->register();
}
```

## 6. Notification Non Affichée

**Symptôme** : Notifications ne s'affichent pas

**Cause** : Permissions refusées (surtout sur mobile)

**Solution** :

```php
// 1. Vérifier les permissions (iOS/Android)
// Info.plist (iOS) ou AndroidManifest.xml (Android)

// 2. Demander la permission
use Native\Laravel\Facades\Notifications;

// Desktop
Notifications::requestPermission();

// Mobile - automatique via config

// 3. Tester avec un timeout
Notifications::new()
    ->title('Test')
    ->body('Test notification')
    ->timeout(5000)
    ->show();
```

## 7. Build Échoue

**Symptôme** : `Build failed` ou erreurs de compilation

**Cause** : Dépendances manquantes ou mauvaise configuration

**Solution** :

```bash
# Desktop
# 1. Vérifier les dépendances
npm install
composer install

# 2. Nettoyer
rm -rf build/
rm -rf node_modules/
rm -rf vendor/

# 3. Réinstaller
npm install
composer install

# 4. Rebuild
php artisan native:build

# Mobile - iOS
# 1. Vérifier Xcode
xcode-select --install

# 2. Installer CocoaPods
sudo gem install cocoapods

# 3. Mettre à jour les pods
cd nativephp/ios
pod install
cd ../..

# 4. Build dans Xcode
open nativephp/ios/MyApp.xcworkspace

# Mobile - Android
# 1. Vérifier Android Studio
# 2. Configurer JAVA_HOME
export JAVA_HOME=/path/to/java17

# 3. Build Gradle
cd nativephp/android
./gradlew assembleDebug
cd ../..
```

## 8. Storage Path Incorrect

**Symptôme** : Fichiers non trouvés

**Cause** : Chemins relatifs vs absolus

**Solution** :

```php
// ❌ Problème: Chemin relatif
$path = 'assets/image.png';

// ✅ Solution: Chemin absolu
use Illuminate\Support\Facades\Storage;

$path = resource_path('assets/image.png');
// ou
$path = Storage::path('assets/image.png');
```

## 9. Event Non Déclenché

**Symptôme** : Event Listener ne s'exécute pas

**Cause** : Event non dispatché ou listener non enregistré

**Solution** :

```php
// 1. Dispatcher l'événement
use App\Events\NativeEvent;
use Illuminate\Support\Facades\Event;

Event::dispatch(new NativeEvent('app.ready'));

// 2. Enregistrer le listener
// app/Providers/EventServiceProvider.php
protected $listen = [
    \App\Events\NativeEvent::class => [
        \App\Listeners\NativeEventListener::class,
    ],
];

// 3. Vérifier que le listener implémente handle
class NativeEventListener
{
    public function handle(NativeEvent $event): void
    {
        Log::info('Event: ' . $event->event);
    }
}
```

## 10. Problème de Signature (iOS)

**Symptôme** : `Code signing error`

**Cause** : Certificats ou provisioning profiles manquants

**Solution** :

```bash
# 1. Créer un développeur Apple account
# https://developer.apple.com

# 2. Créer un App ID
# Bundler Identifier: com.example.myapp

# 3. Créer un Provisioning Profile
# Development ou Distribution

# 4. Télécharger et installer le profile

# 5. Configurer dans Xcode
# Project > Signing & Capabilities
# - Team
# - Provisioning Profile

# 6. Build
Product > Archive
```

## 11. Permission Android Refusée

**Symptôme** : App crash ou permission denied

**Cause** : Permissions non déclarées ou non accordées

**Solution** :

```xml
<!-- nativephp/android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />

<!-- Demander la permission au runtime -->
use Native\Laravel\Facades\Permissions;

if (Permissions::request('camera')) {
    // Permission accordée
} else {
    // Permission refusée
}
```

## 12. Jump App Ne Se Connecte Pas

**Symptôme** : Jump ne peut pas se connecter au serveur

**Cause** : Réseau, pare-feu, ou serveur non lancé

**Solution** :

```bash
# 1. Vérifier que le serveur tourne
php artisan native:mobile:serve

# 2. Vérifier le réseau
# - Same WiFi pour device et dev machine
# - Pas de VPN actif

# 3. Vérifier le pare-feu
# macOS
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# 4. Scanner le QR code
# Le QR code affiche l'URL de connexion

# 5. Vérifier les logs
tail -f storage/logs/laravel.log
```

## 13. Base de Données Offline Ne Fonctionne Pas

**Symptôme** : SQLite queries ne marchent pas

**Cause** : Database non configurée pour SQLite

**Solution** :

```php
// config/database.php
'connections' => [
    'sqlite' => [
        'driver' => 'sqlite',
        'url' => env('DATABASE_URL'),
        'database' => env('DB_DATABASE', database_path('database.sqlite')),
        'prefix' => '',
        'foreign_key_constraints' => env('DB_FOREIGN_KEYS', true),
    ],
],

// .env
DB_CONNECTION=sqlite
DB_DATABASE=/path/to/database.sqlite

// Créer la base
touch database/database.sqlite
php artisan migrate
```

## 14. Memory Leak

**Symptôme** : App devient lente avec le temps

**Cause** : Données non nettoyées, listeners non supprimés

**Solution** :

```php
// 1. Nettoyer les listeners
Network::stopWatching();

// 2. Fermer les fenêtres inutilisées
Window::close('unused-window');

// 3. Vider le cache régulièrement
if (app()->runningInConsole()) {
    Artisan::call('cache:clear');
}

// 4. Utiliser des jobs pour les tâches lourdes
use App\Jobs\HeavyTask;

HeavyTask::dispatch();
```

## Debug Checklist

Quand quelque chose ne marche pas :

1. **Vérifier PHP** : `php -v` (8.3+)
2. **Vérifier Laravel** : `composer show laravel/framework` (11+)
3. **Vérifier Node** : `node -v` (18+ pour desktop)
4. **Vider les caches** : `php artisan optimize:clear`
5. **Vérifier les logs** : `tail -f storage/logs/laravel.log`
6. **Activer le debug** : `APP_DEBUG=true`
7. **Ouvrir DevTools** : F12 (desktop) ou Xcode/Android Studio (mobile)
8. **Vérifier les permissions** : Certificats iOS, permissions Android
9. **Tester en local** : `php artisan native:serve` ou `native:mobile:serve`
10. **Rebuild** : `php artisan native:build` ou `native:mobile:build`
