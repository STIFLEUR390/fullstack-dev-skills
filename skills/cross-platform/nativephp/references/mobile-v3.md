# NativePHP Mobile v3

Version pour applications mobiles iOS et Android avec PHP runtime embarqué.

## Nouveautés v3

- **PHP natif embarqué** : Pas de web server nécessaire
- **App iOS et Android natives** : Performance native
- **App Jump** : Testing instantané sur devices
- **Offline-first** : Support complet hors ligne
- **APIs natives** : Caméra, géolocalisation, fichiers, etc.

## Installation

```bash
composer require nativephp/mobile
php artisan native:mobile:install
```

L'installation crée :
- `config/nativephp.php` - Configuration mobile
- `nativephp/` - Dossier iOS et Android
- `resources/mobile-icons/` - Icônes apps

## Prérequis

### iOS
- macOS avec Xcode 15+
- Compte développeur Apple (pour production)
- CocoaPods installé

### Android
- Android Studio
- SDK Android 14+ (API 34)
- Java JDK 17+

## Configuration

### config/nativephp.php

```php
return [
    'app' => [
        'name' => 'My Mobile App',
        'id' => 'com.example.myapp',
        'version' => '1.0.0',
        'build' => '1',
    ],

    'mobile' => [
        'ios' => [
            'bundle_identifier' => 'com.example.myapp',
            'team_id' => env('IOS_TEAM_ID'),
            'provisioning_profile' => env('IOS_PROVISIONING_PROFILE'),
        ],
        'android' => [
            'package' => 'com.example.myapp',
        ],
    ],

    'services' => [
        // Services mobiles : window, menu, dialog, notification, filesystem
    ],
];
```

## Jump App - Testing Instantané

**Jump** est une application compagnon disponible sur App Store et Play Store qui permet de tester votre app NativePHP mobile sans build.

1. Télécharger Jump sur votre device
2. Dans votre projet : `php artisan native:mobile:serve`
3. Scanner le QR code affiché avec Jump
4. Votre app s'ouvre dans Jump avec hot reload

## Window Management

### Configuration de fenêtre mobile

```php
use Native\Laravel\Facades\Window;

// Mobile utilise une seule fenêtre
Window::default()
    ->title('My App')
    ->width(390)   // Largeur iPhone 14 Pro
    ->height(844)  // Hauteur iPhone 14 Pro
    ->resizable(false)
    ->fullscreen(true);
```

### Orientations

```php
// config/nativephp.php
'window' => [
    'orientation' => 'portrait', // portrait, landscape, auto
],
```

## Menus Mobile

Les menus mobiles sont différents du desktop :

```php
use Native\Laravel\Facades\Menu;

// iOS: Pas de menu application classique
// Utiliser les actions native dans l'UI

// Android: Menu options
Menu::new()
    ->append(Menu::item('Refresh')->event('refresh'))
    ->append(Menu::item('Settings')->event('settings'))
    ->append(Menu::separator())
    ->append(Menu::item('About')->event('about'))
    ->register();
```

## Dialogs

### Alertes iOS Style

```php
use Native\Laravel\Facades\Dialog;

// Alert simple
Dialog::new()
    ->title('Alert')
    ->message('This is an alert message')
    ->show();

// Alert avec boutons
Dialog::new()
    ->title('Confirm')
    ->message('Do you want to continue?')
    ->buttons(['Cancel', 'OK'])
    ->show();

// Sheet style (iOS)
Dialog::new()
    ->title('Options')
    ->message('Choose an option')
    ->type('sheet')
    ->buttons(['Option 1', 'Option 2', 'Option 3'])
    ->show();
```

## Notifications

### Push Notifications

```php
use Native\Laravel\Facades\Notifications;

// Notification locale
Notifications::new()
    ->title('New Message')
    ->body('You have a new message!')
    ->sound('default')
    ->badge(1)
    ->show();

// Notification avec action
Notifications::new()
    ->title('Download Complete')
    ->body('Tap to view')
    ->onClick(route('downloads.show', $id))
    ->show();

// Notification avec payload
Notifications::new()
    ->title('Event Update')
    ->body('Event details changed')
    ->data(['event_id' => $id])
    ->show();
```

### Configuration Push

```php
// config/nativephp.php
'mobile' => [
    'ios' => [
        'push' => [
            'certificate' => env('IOS_PUSH_CERT'),
            'password' => env('IOS_PUSH_PASSWORD'),
        ],
    ],
    'android' => [
        'push' => [
            'server_key' => env('ANDROID_FCM_SERVER_KEY'),
        ],
    ],
],
```

## File System

### Accès fichiers mobile

```php
use Native\Laravel\Facades\Storage;

// Documents directory
$documents = Storage::path('documents');

// Temporary directory
$temp = Storage::path('temp');

// Lire un fichier
$content = Storage::get('documents/file.txt');

// Écrire un fichier
Storage::put('documents/file.txt', 'Hello, World!');

// Supprimer
Storage::delete('documents/file.txt');
```

### File Picker

```php
// Sélectionner un fichier
$file = Dialog::new()
    ->title('Select a file')
    ->forFiles()
    ->asOpen()
    ->show();

// Prendre une photo
$file = Dialog::new()
    ->title('Take a photo')
    ->forFiles()
    ->source('camera')
    ->show();

// Sélectionner depuis la galerie
$file = Dialog::new()
    ->title('Select photo')
    ->forFiles()
    ->source('gallery')
    ->show();
```

## APIs Mobiles

### Géolocalisation

```php
use Native\Laravel\Facades\Geolocation;

// Position actuelle
$position = Geolocation::current();

$position->latitude;   // 48.8566
$position->longitude;  // 2.3522
$position->accuracy;   // 10.0

// Watch position (mise à jour continue)
Geolocation::watch(function ($position) {
    Log::info("Location: {$position->latitude}, {$position->longitude}");
});

// Arrêter watch
Geolocation::stopWatching();
```

### Caméra

```php
use Native\Laravel\Facades\Camera;

// Prendre une photo
$photo = Camera::capture()
    ->quality(0.9)
    ->take();

$photo->path;     // Chemin de l'image
$photo->width;    // Largeur
$photo->height;   // Hauteur
$photo->size;     // Taille en bytes
```

### Partage

```php
use Native\Laravel\Facades\Share;

// Partager du texte
Share::text('Check out this app!')
    ->share();

// Partager un fichier
Share::file(Storage::path('documents/file.pdf'))
    ->share();

// Partager une URL
Share::url('https://example.com')
    ->share();
```

### Vibration

```php
use Native\Laravel\Facades\Haptics;

// Vibrer
Haptics::vibrate();

// Vibrer avec pattern
Haptics::vibrate([0, 100, 50, 100]); // [delay, vibrate, delay, vibrate]
```

### Contacts

```php
use Native\Laravel\Facades\Contacts;

// Lister les contacts
$contacts = Contacts::all();

// Rechercher un contact
$contact = Contacts::find('John Doe');

// Créer un contact
Contacts::create([
    'name' => 'Jane Doe',
    'phone' => '+1234567890',
    'email' => 'jane@example.com',
]);
```

## Commandes Artisan

```bash
# Lancer le serveur mobile (avec Jump)
php artisan native:mobile:serve

# Build iOS
php artisan native:mobile:build --target ios

# Build Android
php artisan native:mobile:build --target android

# Build les deux
php artisan native:mobile:build --all
```

## Build iOS

```bash
# 1. Générer le projet Xcode
php artisan native:mobile:build --target ios

# 2. Ouvrir dans Xcode
open nativephp/ios/MyApp.xcworkspace

# 3. Configurer le signing dans Xcode
# - Team ID
# - Provisioning Profile
# - Bundle Identifier

# 4. Build dans Xcode (Product > Archive)

# 5. Exporter pour distribution
```

## Build Android

```bash
# 1. Générer le projet Android
php artisan native:mobile:build --target android

# 2. Ouvrir dans Android Studio
open nativephp/android

# 3. Configurer build.gradle
# - applicationId
# - versionCode
# - versionName

# 4. Build APK (pour testing)
./gradlew assembleDebug

# 5. Build AAB (pour Play Store)
./gradlew bundleRelease
```

## Déploiement

### iOS App Store

1. Créer l'app sur App Store Connect
2. Configurer les certificats et provisioning profiles
3. Build l'archive dans Xcode
4. Valider et uploader
5. Soumettre pour review

### Google Play Store

1. Créer l'app sur Google Play Console
2. Générer la clé de signature
3. Build le signed AAB
4. Uploader sur Play Console
5. Remplir la fiche store
6. Soumettre pour review

## Offline Storage

### SQLite

```php
// NativePHP embarque SQLite
use Illuminate\Support\Facades\DB;

// La base est stockée localement
DB::connection('sqlite')->table('users')->insert([
    'name' => 'John',
    'email' => 'john@example.com',
]);

// Query
$users = DB::connection('sqlite')->table('users')->get();
```

### Synchronisation

```php
use App\Jobs\SyncData;

// Sync en arrière-plan quand online
SyncData::dispatch();

// Écouter le statut réseau
Network::onConnected(function () {
    SyncData::dispatch();
});

Network::onDisconnected(function () {
    // Passer en mode offline
});
```

## Permissions

### iOS Info.plist

```php
// Dans le build iOS, configurer les permissions
'mobile' => [
    'ios' => [
        'permissions' => [
            'NSCameraUsageDescription' => 'Need camera to take photos',
            'NSPhotoLibraryUsageDescription' => 'Need photo library access',
            'NSLocationWhenInUseUsageDescription' => 'Need location for features',
            'NSMicrophoneUsageDescription' => 'Need microphone for recording',
        ],
    ],
],
```

### Android AndroidManifest.xml

Les permissions Android sont ajoutées automatiquement selon les APIs utilisées :
- `CAMERA` - Pour l'appareil photo
- `ACCESS_FINE_LOCATION` - Pour la géolocalisation
- `READ_EXTERNAL_STORAGE` - Pour les fichiers
- `WRITE_EXTERNAL_STORAGE` - Pour écrire des fichiers

## Bonnes Pratiques Mobile

1. **Responsive design** : UI adaptée aux tailles d'écran mobiles
2. **Touch targets** : Min 44x44 points pour les boutons
3. **Performance** : Optimiser les images et lazy loading
4. **Offline-first** : Cacher les données et gérer le offline
5. **Gestes natifs** : Swipe, pinch, long press
6. **Sécurité** : Chiffrer les données sensibles
7. **Batterie** : Minimiser les opérations en arrière-plan

## Ressources

- [Documentation Mobile v3](https://nativephp.com/docs/mobile/3)
- [App Jump](https://nativephp.com/jump)
- [GitHub Mobile](https://github.com/nativephp/mobile)
