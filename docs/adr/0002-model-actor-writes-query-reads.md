# ModelActor writes, Query reads

Date: 2026-09-14
Status: Accepted

## Context

Writes on the main context need a manual change publisher so views refresh; that is wiring the view layer must maintain, and every new write site has to remember to send on it. A manual change publisher after main-context writes was the rejected alternative.

## Decision

All writes go through one `@ModelActor` on a background context. Views read with `@Query` on the main context. SwiftData propagates saves to `@Query` on its own, so there is no change publisher.

## Consequences

Network decoding and database writes never block the main thread, and the view layer has no manual refresh wiring. The cost is that view models cannot hand SwiftData model objects across the actor boundary; they pass ids and value types.
