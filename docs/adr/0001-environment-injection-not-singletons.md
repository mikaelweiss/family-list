# Environment injection, not singletons

Date: 2026-09-14
Status: Accepted

## Context

Services can be reached through static `shared` singletons, which is the simplest way to wire an app. It was rejected. Global state is shared by every test in the process, so tests cannot run in parallel, and mocking means swapping a global out and back.

## Decision

The app entry point is the composition root. It builds the `ModelContainer`, the API client, the portrait store, and the person store once, and injects them through the SwiftUI environment. No type exposes a static shared instance. View models receive dependencies through their initializers.

## Consequences

Every test constructs its own dependencies with an in-memory container and a mock API, so tests run in parallel with no test plan restrictions. The cost is a few extra initializer parameters.
