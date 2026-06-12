# w26 Assignment 4

<!-- All prose in this file MUST be authored by the team. Do not generate prose via LLMs. -->
<!-- Section structure follows guidelines/assignment4.md "Required Files/Documentation > README.md". -->

## Dependencies

Bun
No dependencies for the hash function, implemented by ourselves.

## How new nodes catch up

When a new View is sent, we apply the new view on each node to update their views.
From the View, each node will discover their peers and call `pullState(peer, shardId)` which GETs the state from the peer FOR the specified shard (since nodes can be members of multiple shards).

## How keys map to shards

For each non-empty shard in View, we generate 128 virtual nodes on the hash ring sized 2^32.
The virtual nodes are placed using a FNV-1a hash, and collisions are tiebroken so each vnode has a distinct position on the ring.
Incoming keys are hashed the same way, and a position is found on the ring.
We then use binary search to find the next virtual node clockwise from that key's position, which will return which shard that key belongs to.

## Consistent hashing

TODO (team): if you implemented consistent hashing, describe the implementation (hash function, virtual nodes, ring layout, key lookup).
Explained above^ 
Hash Function: FNV-1a (fast, not cryptographically secure)
vnodes: 128 per shard
Ring Layout: 32-bit space (~4 billion positions, 1.16% collision at 10,000 keys)
Key Lookup: Binary Search across 32-bit space, worst case 32 comparisons.

## Server architecture

```
src/server.ts : Bun HTTP Server — routes requests to handlers, owns the shared ViewState / ShardedStore / Mutex instances
src/models/
    - store.ts: KVStore (Map<string,string> with extra methods)
    - view.ts: ViewState, holds current + prior views, monotonic version,
    - ring.ts: Ring — consistent-hash ring with 128 vnodes/shard, FNV-1a hash, lower-bound binary search.
    - mutex.ts: Mutex
src/handlers/
    - view.ts: PUT /view
    - data.ts: GET/PUT /data/:key
    - internal.ts: POST /internal/write        (chain replication step)
                   POST /internal/migrate      (inter-shard key move)
                   GET  /internal/state/:shard (snapshot for pullState)
src/utils/
    - config.ts
    - peer.ts
    - redirect.ts
    - types.ts
```

## Testing strategy

The bun tests at tests/\*.test.ts cover the units tests (e.g KVStore, etc that verify small functional pieces), handler tests at tests/handlers/\*.tests.ts that tests the handlers just like the unit tests, and the integration tests at tests/integration/\*.test.ts for multi node tests that actually test strong consistency, and spec functionality. There's also the python tests at tests/python/\*.py, which are docker based end to end tests that attempt to match the grader and what the grader wants. They build the hw's container image, spin up containers on docker networks, and use provided_tests ClusterConductor to manipulate networking. Basically, everything that bun's tests can't cover.

## Group member contributions

- tvallesc@ucsc.edu: implementation/design/testing, e.g mutex implementation and fixes for race conditions
- piloo@ucsc.edu: implementation/testing/fixes, consistent hashing implemnetation and design
- aimknigh@ucsc.edu: implementation/design, e.g chain replication high level structure and overall design with messaging, etc

Pointing to exact traces in the codebase would be inaccurate since it's not reflective of conversations that were had, collaborative thinking that happened on discord that led to the designs/patterns, etc. We all did well imo - Tony.


## LLM usage

- LLMs were used
- scaffolding tests, code review, debugging, implementation after a tight human generated design/spec
- Readme was written by humans
