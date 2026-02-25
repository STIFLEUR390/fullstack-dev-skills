# Erreurs Courantes et Solutions

Référence rapide des erreurs fréquentes et leurs solutions.

## Laravel

### MassAssignmentException

```php
// Erreur
Illuminate\Database\Eloquent\MassAssignmentException

// Cause: $fillable non défini
// Solution: Définir $fillable ou $guarded
class User extends Model {
    protected $fillable = ['name', 'email', 'password'];
}
```

### Route Not Found

```php
// Erreur
404 Not Found

// Causes possibles:
// 1. Route non définie → php artisan route:list
// 2. Mauvaise méthode → Vérifier GET/POST/PUT/DELETE
// 3. Paramètre manquant → Route::get('users/{id}')

// Solution:
php artisan route:clear
php artisan config:clear
```

### Class Not Found

```php
// Erreur
Class 'App\Models\User' not found

// Solution:
composer dump-autoload
// OU
php artisan optimize:clear
```

### Connection refused

```php
// Erreur
SQLSTATE[HY000] [2002] Connection refused

// Solution: Vérifier .env
DB_HOST=db  # (pas localhost dans Docker)
DB_PORT=5432
```

## Nuxt/Vue

### Hydration Mismatch

```javascript
// Erreur
Hydration mismatch: Client vnode...

// Causes:
// - Date formatting différent
// - Math.random() utilisé
// - localStorage/sessionStorage côté serveur

// Solutions:
// Utiliser process.client
const data = process.client ? loadData() : null

// OU Nuxt 4 process.server
const safeData = process.server ? null : sensitiveData
```

### Cannot Read Property

```javascript
// Erreur
Cannot read properties of undefined (reading 'xxx')

// Solution: Optional chaining
const value = data?.user?.name

// OU default value
const value = data?.user?.name ?? 'Unknown'
```

### Module Not Found

```javascript
// Erreur
Module not found: Can't resolve '@/components/...'

// Solution: Vérifier nuxt.config.ts
export default defineNuxtConfig({
  alias: {
    '@': fileURL('./src/'),
  },
})
```

### UseFetch 404

```javascript
// Erreur
useFetch returns 404

// Solution: Gérer l'erreur
const { data, error } = await useFetch('/api/users', {
  onRequestError({ request, options }) {
    console.error('Request failed:', request)
  },
  onResponseError({ request, response }) {
    console.error('Response error:', response.status)
  },
})
```

## Rust/Tauri

### Borrow Checker Error

```rust
// Erreur
cannot borrow `*self` as mutable more than once at a time

// Solution: Cloner avant de modifier
let data = self.data.clone();
self.data.push(value);
```

### Missing ?

```rust
// Erreur
the `?` operator can only be used in a function that returns `Result`

// Solution: Ajouter -> Result
fn my_function() -> Result<(), MyError> {
    risky_function()?;
    Ok(())
}
```

### Lifetimes Error

```rust
// Erreur
missing lifetime specifier

// Solution: Ajouter lifetime annotation
fn longest<'a>(x: &'a str, y: &'a str) -> &'a str {
    if x.len() > y.len() { x } else { y }
}
```

### Command Not Found

```rust
// Erreur
Command not found

// Solution: Enregistrer le command
fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            my_command  // ← Ajouté ici
        ])
        .run(...)
}
```

## Docker

### Container Exit Code 1

```bash
# Erreur
Container exited with code 1

# Solution: Voir les logs
docker logs container-name

# Causes courantes:
# - Application error → Voir logs de l'app
# - Port déjà utilisé → docker-compose down puis up
# - Volume mounting error → Vérifier les chemins
```

### Permission Denied

```bash
# Erreur
Permission denied

# Solution: Fixer les permissions
# Dans Dockerfile
RUN chown -R www-data:www-data /var/www

# OU à la main
sudo chown -R $USER:$USER ./storage
```

### Network Issues

```bash
# Erreur
Container cannot reach another service

# Solution: Vérifier le network
docker network ls
docker network inspect project_network

# Services doivent être sur le même network
networks:
  - mynetwork
```

### Volume Mount Issues

```bash
# Erreur
Volume mount not found

# Solution: Créer les volumes nommés
docker volume create my_volume

# OU utiliser les volumes anonymes
volumes:
  - ./src:/app:cached
```

## PostgreSQL

### Relation Does Not Exist

```sql
-- Erreur
ERROR: relation "users" does not exist

-- Solution: Exécuter les migrations
php artisan migrate

-- OU vérifier
\dt  -- liste les tables
```

### Permission Denied

```sql
-- Erreur
ERROR: permission denied for table users

-- Solution: Donner les permissions
GRANT ALL PRIVILEGES ON DATABASE myapp TO myuser;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO myuser;
```

## Redis

### NOAUTH Authentication Required

```bash
# Erreur
NOAUTH Authentication required

# Solution: Ajouter le password
REDIS_PASSWORD=yourpassword
# OU ne pas mettre de mot de passe Redis
```

## Debug Général

### Checklist

Quand vous rencontrez une erreur:

1. **Lire le message complet** : Pas juste la première ligne
2. **Copier la stack trace** : Notez le fichier et la ligne
3. **Rechercher** : Copiez le message dans SearXNG
4. **Vérifier les versions** : Compatible avec votre version ?
5. **Logs** : `tail -f storage/logs/laravel.log` ou `docker logs`
6. **Cache** : `php artisan optimize:clear`
7. **Reboot** : `docker-compose down && docker-compose up`
