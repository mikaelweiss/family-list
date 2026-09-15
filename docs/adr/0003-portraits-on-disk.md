# Portraits on disk

Date: 2026-09-14
Status: Accepted

## Context

Portraits must be available offline. Three options were weighed: image bytes in SwiftData with external storage, the URL cache behind an asynchronously loaded image view, or files on disk. The first two were rejected: stored bytes grow the database, and the system can purge a URL cache.

## Decision

One actor-isolated store writes each portrait to a per-person file under Application Support and reads it back. The stored model keeps only the relative portrait path from the API. Downloads happen during list refresh, one task per person in a task group, each failure logged and skipped.

## Consequences

Images survive offline and are not purged the way a caches directory or a URL cache can be. The database stays small, and the store stays testable against a temporary directory. The cost is one more actor and one more file per person.
