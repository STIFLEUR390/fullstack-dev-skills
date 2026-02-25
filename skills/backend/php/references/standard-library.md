# PHP Standard Library

Fonctions utiles de la bibliothèque standard PHP.

## String Functions

### Inspection

```php
strlen($string);          // Longueur de la string
strtolower($string);      // Minuscules
strtoupper($string);      // Majuscules
ucfirst($string);         // Première lettre majuscule
ucwords($string);         // Première lettre de chaque mot majuscule
substr($string, $start, $length); // Sous-chaîne
strstr($haystack, $needle);      // Trouve la première occurrence
stristr($haystack, $needle);     // Insensible à la casse
strrchr($haystack, $needle);     // Trouve la dernière occurrence
strpos($haystack, $needle);      // Position de la première occurrence
stripos($haystack, $needle);     // Insensible à la casse
strrpos($haystack, $needle);     // Position de la dernière occurrence
```

### Manipulation

```php
str_replace($search, $replace, $subject);      // Remplace toutes les occurrences
str_ireplace($search, $replace, $subject);     // Insensible à la casse
substr_replace($string, $replacement, $start); // Remplace une portion
trim($string);                    // Enlève les espaces au début et à la fin
ltrim($string);                   // Enlève les espaces au début
rtrim($string);                   // Enlève les espaces à la fin
chop($string);                    // Alias de rtrim
```

### Padding

```php
str_pad($string, $length);               // Pad avec espaces à droite
str_pad($string, $length, '0', STR_PAD_LEFT);  // Pad avec zéros à gauche
str_pad($string, $length, '-', STR_PAD_BOTH);  // Pad des deux côtés
```

### Split/Join

```php
explode(',', $string);        // Split en tableau
implode(',', $array);         // Join en string
str_split($string, $length);  // Split en morceaux
join(',', $array);            // Alias de implode
```

### Comparison

```php
strcmp($str1, $str2);         // < 0, 0, ou > 0
strcasecmp($str1, $str2);     // Insensible à la casse
strncmp($str1, $str2, $len);  // Compare les n premiers caractères
strnatcmp($str1, $str2);      // Ordre naturel (ex: img2 avant img10)
```

### Escape

```php
addslashes($string);      // Échappe ', ", \, et NUL
stripslashes($string);    // Annule addslashes
htmlspecialchars($string);          // Échappe HTML
htmlspecialchars_decode($string);  // Décode HTML
urlencode($string);       // Échappe pour URL
urldecode($string);       // Décode URL
```

### Format

```php
printf('%s: %d', $name, $count);     // Affiche formaté
sprintf('%s: %d', $name, $count);    // Retourne formaté
vsprintf('%s: %d', [$name, $count]); // Avec tableau
```

### Other

```php
md5($string);              // Hash MD5 (pas pour la sécurité)
sha1($string);             // Hash SHA1 (pas pour la sécurité)
hash('sha256', $string);   // Hash avec algo spécifié
nl2br($string);            // Newlines à <br>
wordwrap($string, $width); // Coupe en lignes
number_format($number);    // Formate un nombre
```

## Array Functions

### Basic Operations

```php
count($array);              // Nombre d'éléments
sizeof($array);             // Alias de count
array_push($array, $item);  // Ajoute à la fin
array_pop($array);          // Retire de la fin
array_unshift($array, $item); // Ajoute au début
array_shift($array);        // Retire du début
in_array($needle, $array);  // Vérifie la présence
array_key_exists($key, $array); // Vérifie la présence de la clé
isset($array[$key]);        // Vérifie + pas null
empty($array[$key]);        // Vérifie si vide
```

### Keys/Values

```php
array_keys($array);              // Toutes les clés
array_values($array);            // Toutes les valeurs
array_flip($array);              // Clés ↔ Valeurs
array_reverse($array);           // Inverse l'ordre
shuffle($array);                 // Mélange aléatoirement
```

### Filtering

```php
array_filter($array, $callback); // Filtre avec callback
array_unique($array);            // Déduplique
array_map($callback, $array);    // Applique callback
array_reduce($array, $callback); // Réduit à une valeur
array_walk($array, $callback);   // Applique callback (référence)
```

### Sorting

```php
sort($array);                // Tri ascendant
rsort($array);               // Tri descendant
asort($array);               // Tri ascendant (preserve keys)
arsort($array);              // Tri descendant (preserve keys)
ksort($array);               // Tri par clés
krsort($array);              // Tri par clés descendant
usort($array, $callback);    // Tri avec callback
uasort($array, $callback);   // Tri avec callback (preserve keys)
uksort($array, $callback);   // Tri par clés avec callback
natsort($array);             // Tri ordre naturel
natcasesort($array);         // Tri ordre naturel (insensible à la casse)
```

### Slicing

```php
array_slice($array, $offset, $length);        // Extrait une portion
array_splice($array, $offset, $length, $replacement); // Remplace une portion
array_chunk($array, $size);                   // Divise en morceaux
```

### Merging

```php
array_merge($array1, $array2);  // Fusion (écrase les clés string)
array_merge_recursive($array1, $array2); // Fusion récursive
array_combine($keys, $values);  // Crée un tableau [clé => valeur]
array_fill($start, $count, $value); // Remplit avec une valeur
array_pad($array, $size, $value);     // Pad à une taille
```

### Searching

```php
array_search($needle, $array);  // Retourne la clé
array_key_exists($key, $array); // Vérifie la clé
in_array($needle, $array);     // Vérifie la valeur
array_keys($array, $filter);   // Clés avec une valeur
array_column($array, $column); // Extrait une colonne
```

### Other

```php
implode(',', $array);           // Join
explode(',', $string);          // Split
range(0, 10);                  // Crée une range [0, 1, ..., 10]
range('a', 'z');               // Crée une range de lettres
count($array);                 // Nombre d'éléments
max($array);                   // Valeur max
min($array);                   // Valeur min
array_sum($array);             // Somme
array_product($array);         // Produit
array_rand($array, $count);    // Clés aléatoires
shuffle($array);               // Mélange
```

## Date/Time Functions

### Basic

```php
time();                          // Timestamp actuel
microtime(true);                 // Timestamp avec microsecondes
sleep($seconds);                 // Pause
usleep($microseconds);           // Pause (microsecondes)
time_sleep_until($timestamp);    // Dormir jusqu'à
```

### Formatting

```php
date('Y-m-d H:i:s');             // Date formatée
date('Y-m-d', $timestamp);       // Timestamp vers formaté
gmdate('Y-m-d H:i:s');           // Date GMT
strtotime('+1 day');              // String vers timestamp
strtotime('2024-01-01');         // String vers timestamp
```

### DateTime Class (Recommandé)

```php
// Création
$now = new DateTime();
$specific = new DateTime('2024-01-01');
$fromTimestamp = new DateTime('@' . time());
$fromFormat = DateTime::createFromFormat('Y-m-d', '2024-01-01');

// Manipulation
$now->modify('+1 day');
$now->add(new DateInterval('P1D'));
$now->sub(new DateInterval('P1M'));

// Formatage
echo $now->format('Y-m-d H:i:s');

// Différence
$diff = $date1->diff($date2);
echo $diff->days; // Jours de différence
echo $diff->format('%a days');

// Timezones
$now->setTimezone(new DateTimeZone('Europe/Paris'));

// Immutables
$immutable = new DateTimeImmutable();
$modified = $immutable->modify('+1 day'); // Retourne un nouveau
```

### Constants

```php
// Format characters
DATE_ATOM;     // "Y-m-d\TH:i:sP"
DATE_COOKIE;   // "l, d-M-Y H:i:s T"
DATE_ISO8601;  // "Y-m-d\TH:i:sO"
DATE_RFC822;   // "D, d M y H:i:s O"
DATE_RFC850;   // "l, d-M-y H:i:s T"
DATE_RFC1036;  // "D, d M y H:i:s O"
DATE_RFC1123;  // "D, d M Y H:i:s O"
DATE_RFC2822;  // "D, d M Y H:i:s O"
DATE_RFC3339;  // "Y-m-d\TH:i:sP"
DATE_RSS;      // "D, d M Y H:i:s O"
DATE_W3C;      // "Y-m-d\TH:i:sP"
```

## File System Functions

### Basic Operations

```php
file_exists($path);             // Vérifie l'existence
is_file($path);                 // Vérifie si c'est un fichier
is_dir($path);                  // Vérifie si c'est un dossier
is_readable($path);             // Vérifie la lisibilité
is_writable($path);             // Vérifie l'écriture
is_executable($path);           // Vérifie l'exécutabilité
filesize($path);                // Taille du fichier
filetype($path);                // Type (file, dir, link, etc.)
filemtime($path);               // Date de modification
fileatime($path);               // Date d'accès
filectime($path);               // Date de création (Unix)
touch($path);                   // Crée fichier ou update mtime
unlink($path);                  // Supprime un fichier
```

### Reading/Writing

```php
file_get_contents($path);                   // Lit tout le fichier
file_put_contents($path, $data);           // Écrit dans le fichier
file($path);                               // Lit ligne par ligne
readfile($path);                            // Lit et affiche
file_get_contents($url);                    // HTTP GET (si allow_url_fopen=1)
```

### Directories

```php
scandir($path);                   // Liste des fichiers
glob('*.txt');                    // Pattern matching
opendir($path);                   // Ouvre un dossier
readdir($handle);                 // Lit un dossier
closedir($handle);                // Ferme un dossier
mkdir($path);                     // Crée un dossier
rmdir($path);                     // Supprime un dossier vide
```

### Paths

```php
basename($path);                  // Nom du fichier
dirname($path);                   // Dossier parent
pathinfo($path);                  // Info sur le chemin
realpath($path);                  // Chemin absolu
```

### Other

```php
copy($source, $dest);             // Copie un fichier
rename($old, $new);               // Renomme/déplace
chmod($path, $mode);              // Change les permissions
chown($path, $user);              // Change le propriétaire
chgrp($path, $group);             // Change le groupe
```

## Mathematical Functions

### Basic

```php
abs($number);                     // Valeur absolue
round($number);                   // Arrondi
ceil($number);                    // Arrondi supérieur
floor($number);                   // Arrondi inférieur
min($a, $b, $c);                  // Minimum
max($a, $b, $c);                  // Maximum
rand($min, $max);                 // Aléatoire
mt_rand($min, $max);              // Aléatoire (meilleur algo)
```

### Trigonometry

```php
sin($angle);                      // Sinus
cos($angle);                      // Cosinus
tan($angle);                      // Tangente
asin($value);                     // Arc sinus
acos($value);                     // Arc cosinus
atan($value);                     // Arc tangente
atan2($y, $x);                    // Arc tangente de y/x
deg2rad($degrees);                // Degrés vers radians
rad2deg($radians);                // Radians vers degrés
```

### Other

```php
pi();                             // π (3.14159...)
exp($number);                     // e^x
log($number);                     // Log naturel
log10($number);                   // Log base 10
sqrt($number);                    // Racine carrée
pow($base, $exp);                 // Puissance
fmod($x, $y);                     // Modulo float
```

## JSON Functions

```php
// Encoding
json_encode($value);                       // Vers JSON
json_encode($value, JSON_PRETTY_PRINT);    // Pretty print
json_encode($value, JSON_UNESCAPED_SLASHES); // Pas d'échappement /
json_encode($value, JSON_UNESCAPED_UNICODE); // Pas d'échappement Unicode

// Decoding
json_decode($json);                        // Vers object
json_decode($json, true);                  // Vers array associatif
json_decode($json, true, 512, JSON_THROW_ON_ERROR); // Throw on error

// Errors
json_last_error();                         // Dernière erreur
json_last_error_msg();                     // Message d'erreur
```

## URL Functions

```php
parse_url($url);                   // Parse une URL
http_build_query($array);          // Construit une query string
urlencode($string);                // Encode pour URL
urldecode($string);                // Décode URL
rawurlencode($string);             // Encode RFC 3986
rawurldecode($string);             // Décode RFC 3986
```

## Variable Functions

```php
isset($var);                       // Vérifie si définie et pas null
empty($var);                       // Vérifie si vide
unset($var);                       // Détruit une variable
gettype($var);                     // Type de la variable
is_int($var);                      // Vérifie le type
is_string($var);                   // Vérifie le type
is_array($var);                    // Vérifie le type
is_object($var);                   // Vérifie le type
is_callable($var);                 // Vérifie si callable
var_dump($var);                    // Affiche les infos
print_r($var);                     // Affiche lisible (array)
var_export($var);                  // Retourne l'export PHP
```

## Other Useful Functions

```php
// Debugging
var_dump($var);
print_r($var);
debug_zval_dump($var);            // Avec refcount

// Output
echo $string;                      // Affiche
print $string;                     // Affiche (retourne 1)
die($message);                     // Termine le script
exit($message);                    // Alias de die

// Type Conversion
intval($value);                    // Vers int
floatval($value);                  // Vers float
strval($value);                    // Vers string
boolval($value);                   // Vers bool

// Constants
PHP_VERSION;                       // Version PHP
PHP_OS;                            // OS
PHP_INT_MAX;                       // Max int
PHP_INT_MIN;                       // Min int
DIRECTORY_SEPARATOR;               // Séparateur de dossier (/ ou \)
PATH_SEPARATOR;                    // Séparateur de PATH (: ou ;)

// Other
phpinfo();                         // Info PHP configuration
phpversion($extension);            // Version d'une extension
function_exists($name);            // Vérifie si une fonction existe
class_exists($name);               // Vérifie si une classe existe
interface_exists($name);           // Vérifie si une interface existe
trait_exists($name);               // Vérifie si un trait existe
extension_loaded($name);           // Vérifie si une extension est chargée
```

## Performance Tips

1. **Utilisez `isset`** plutôt que `array_key_exists` pour la performance
2. **Utilisez `json_encode`** plutôt que `serialize` pour le stockage
3. **Utilisez `str_contains`** (PHP 8) plutôt que `strpos`
4. **Utilisez `str_starts_with`/`str_ends_with`** (PHP 8)
5. **Utilisez `DateTimeImmutable`** pour éviter les effets de bord
6. **Préférez `foreach`** à `for/while` pour itérer des arrays
7. **Utilisez `array_key_exists`** si vous voulez vérifier null aussi
