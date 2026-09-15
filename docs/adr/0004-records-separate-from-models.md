# Records separate from models

Date: 2026-09-14
Status: Accepted

## Context

The API's JSON shape and the persisted shape serve different masters. Conforming the SwiftData model to `Decodable` collapses them into one type, and was rejected: a change on either side then forces a change on the other. A `Decodable` record per model plus a mapper keeps upsert simple.

## Decision

Plain `Decodable` structs mirror the API. The SwiftData model is a separate type. A mapper applies a decoded record to a stored model. The model never conforms to `Decodable`, and the record is never persisted.

## Consequences

The API can change without touching the schema, and the schema can change without touching decoding. Decoding is tested against the real fixture JSON with no database involved. The cost is one mapping function that must list every field.
