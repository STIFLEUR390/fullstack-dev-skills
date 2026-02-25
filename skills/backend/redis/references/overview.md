# Redis Overview

Vue d'ensemble de Redis, ses data types et cas d'usage.

## Qu'est-ce que Redis?

**RE**mote **DI**ctionary **S**erver - Base de données en mémoire clé-valeur ultra-rapide.

**Caractéristiques**:
- In-memory (données en RAM)
- Single-threaded (pas de race conditions)
- Persistance optionnelle (RDB, AOF)
- Structures de données riches
- Pub/Sub pour messagerie
- Transactions
- Lua scripting

**Performance**: ~100,000 ops/sec sur une seule instance

## Data Types

### String

```bash
# Set
SET key value
SETEX key 3600 value  # avec TTL (secondes)

# Get
GET key

# Incrément
INCR counter
INCRBY counter 10
DECR counter

# MGET (multiple)
MGET key1 key2 key3

# EXISTS
EXISTS key
```

**Cas d'usage**: Compteurs, caches simples, locks

### Hash

```bash
# HSET
HSET user:1 name "John"
HSET user:1 email "john@example.com"
HMSET user:1 name "John" email "john@example.com"

# HGET
HGET user:1 name

# HGETALL (tous les champs)
HGETALL user:1

# HEXISTS
HEXISTS user:1 email

# HDEL
HDEL user:1 email

# HKEYS, HVALS
HKEYS user:1    # ["name", "email"]
HVALS user:1    # ["John", "john@example.com"]

# HINCRBY
HINCRBY user:1 score 10
```

**Cas d'usage**: Objects utilisateurs, sessions, profils

### List

```bash
# LPUSH (à gauche)
LPUSH tasks task1
LPUSH tasks task2

# RPUSH (à droite)
RPUSH tasks task3

# LPOP (à gauche)
LPOP tasks

# RPOP (à droite)
RPOP tasks

# LRANGE
LRANGE tasks 0 -1     # tous
LRANGE tasks 0 9      # 10 premiers

# LLEN
LLEN tasks

# LINDEX
LINDEX tasks 0        # premier élément
```

**Cas d'usage**: Queues, timelines, logs

### Set

```bash
# SADD
SADD tags php laravel redis

# SMEMBERS
SMEMBERS tags

# SISMEMBER
SISMEMBER tags php

# SREM
SREM tags php

# SCARD (count)
SCARD tags

# SINTER (intersection)
SINTER set1 set2

# SUNION (union)
SUNION set1 set2

# SRANDMEMBER (aléatoire)
SRANDMEMBER tags
```

**Cas d'usage**: Tags, uniques, relations many-to-many

### Sorted Set (ZSET)

```bash
# ZADD
ZADD leaderboard 100 player1
ZADD leaderboard 150 player2

# ZRANGE (asc)
ZRANGE leaderboard 0 -1

# ZREVRANGE (desc)
ZREVRANGE leaderboard 0 9  # top 10

# ZSCORE
ZSCORE leaderboard player1

# ZRANK (rang asc)
ZRANK leaderboard player1

# ZREVRANK (rang desc)
ZREVRANK leaderboard player1

# ZINCRBY
ZINCRBY leaderboard 10 player1

# ZCOUNT (dans un range)
ZCOUNT leaderboard 0 100
```

**Cas d'usage**: Leaderboards, rankings, priority queues

## Commandes Universelles

```bash
# TTL (Time To Live)
TTL key          # Secondes restantes
PTTL key         # Millisecondes

# EXPIRE
EXPIRE key 3600  # Expirer dans 1 heure

# EXISTS
EXISTS key

# TYPE
TYPE key         # string, hash, list, set, zset

# DEL
DEL key1 key2

# RENAME
RENAME oldkey newkey

# KEYS (attention: utilisez SCAN en prod)
KEYS pattern*

# SCAN (itération)
SCAN cursor MATCH pattern COUNT 100
```

## Persistance

### RDB (Snapshot)

```bash
# Sauvegarde périodique
save 900 1      # 1 write en 15 min
save 300 10     # 10 writes en 5 min
save 60 10000   # 10000 writes en 1 min

# Manuel
BGSAVE          # Background
SAVE            # Blocking
```

**Avantages**: Compact, restore rapide
**Inconvénients**: Perte de données depuis dernier snapshot

### AOF (Append Only File)

```bash
# Configuration
appendonly yes
appendfsync everysec  # always, everysec, no
```

**Avantages**: Durabilité maximale
**Inconvénients**: Fichier plus gros, restore plus lent

### Hybrid

```bash
# Les deux
appendonly yes
save 900 1
```

## Mémoire Management

### Eviction Policies

```bash
# maxmemory-policy
volatile-lru      # Evict LRU avec TTL
allkeys-lru       # Evict LRU toutes clés
volatile-lfu      # Evict LFU avec TTL
allkeys-lfu       # Evict LFU toutes clés
volatile-random   # Random avec TTL
allkeys-random    # Random toutes clés
volatile-ttl      # Evict TTL court
noeviction        # Erreur si mémoire pleine
```

### Configuration

```bash
# Limite mémoire
maxmemory 256mb

# Samples pour LRU/LFU
maxmemory-samples 5
```

## Transactions

```bash
MULTI
SET key1 value1
SET key2 value2
EXEC

# Annuler
DISCARD

# Optimistic lock
WATCH key
# ... checks ...
MULTI
SET key newvalue
EXEC
# Si key modifié entre WATCH et EXEC, EXEC échoue
```

## Pipelining

```php
// Laravel
Redis::pipeline(function ($pipe) {
    for ($i = 0; $i < 1000; $i++) {
        $pipe->set("key:$i", "value:$i");
    }
});

// Au lieu de
for ($i = 0; $i < 1000; $i++) {
    Redis::set("key:$i", "value:$i");
}
```

**Gain**: ~10x plus rapide pour les opérations multiples

## Lua Scripting

```php
Redis::eval('
    local current = redis.call("GET", KEYS[1])
    local value = tonumber(current) + tonumber(ARGV[1])
    redis.call("SET", KEYS[1], value)
    return value
', 1, 'counter', 10);
```

**Avantages**: Atomicité, performances

## Clustering

### Master-Slave (Replication)

```bash
# Slave
replicaof master_host master_port
```

### Sentinel (HA)

```bash
# sentinel.conf
sentinel monitor mymaster 127.0.0.1 6379 2
sentinel down-after-milliseconds mymaster 5000
sentinel failover-timeout mymaster 10000
```

### Redis Cluster (Sharding)

```bash
# Chaque shard gère une partie des clés
cluster-enabled yes
cluster-config-file nodes.conf
```

## Cas d'Usage

| Cas d'Usage | Data Type | Pattern |
|-------------|-----------|---------|
| Cache | String | Cache-Aside |
| Sessions | Hash | Direct storage |
| Queue | List | LPUSH/RPOP |
| Rate Limit | String | INCR + EXPIRE |
| Leaderboard | Sorted Set | ZADD + ZREVRANGE |
| Tags | Set | SADD + SINTER |
| Notifications | List + Pub/Sub | LPUSH + SUBSCRIBE |
| Counters | String | INCR/DECR |
| Locks | String | SET NX EX |
| Search Index | Sorted Set | ZADD + ZRANGEBYSCORE |

## Performance Tips

1. **Utiliser SCAN au lieu de KEYS**
2. **Pipelining pour les opérations multiples**
3. **Lua scripts pour l'atomicité**
4. **Compression pour les grandes valeurs**
5. **Toujours définir un TTL**
6. **Monitorer la mémoire utilisée**
7. **Utiliser les bons data types**

## Outils

| Outil | Usage |
|-------|-------|
| `redis-cli` | CLI native |
| Redis Insight | GUI officielle |
| phpRedisAdmin | Web UI PHP |
| RedMonitor | Monitoring |
| redis-commander | Web UI simple |
