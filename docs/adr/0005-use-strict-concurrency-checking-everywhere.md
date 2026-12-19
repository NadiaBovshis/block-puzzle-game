---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "n/a (repo foundation)"
ticket: "n/a"
---

# 0005 — Use strict concurrency checking everywhere

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

The game has a timed loop that changes state while the player is also sending moves. Swift can check at compile time that such code has no data races. The owner asked for strict concurrency.

## Decision drivers

- Data races should be build errors, not intermittent bugs
- The project should show current Swift practice
- Tests of timed behaviour should not wait for real time

## Considered options

1. **Swift 6 language mode in every target**: complete checking, with violations as errors.
2. **Swift 5 mode with complete checking**: the same checks, reported as warnings.

## Decision outcome

**Chosen:** Swift 6 language mode in every target, tests included. A new project has no old code to migrate, so there is no reason to settle for warnings.

- Engine types are `Sendable` value types and belong to no actor.
- View models are marked `@MainActor` explicitly.
- The game loop is a cancellable `Task` that uses an injected `Clock`. No `Timer` and no `DispatchQueue`.
- `@unchecked Sendable`, `nonisolated(unsafe)` and `@preconcurrency` are not used. An unavoidable exception needs a comment giving the reason.

## Consequences

**Positive**
- The compiler rejects code it finds at risk of data races
- Tests can control the clock, so timed behaviour is fast and repeatable to test

**Negative**
- Some simple code needs extra annotations
- Compiler errors about isolation can be hard to read

**Neutral**
- The game needs little real parallelism; the main benefit is checked isolation

## Links

- Brief: [idea-brief.md](../idea-brief.md)
- Architecture map: [architecture-map.md](../architecture-map.md)
- Related ADRs: [0001](0001-build-the-ui-with-swiftui-on-ios-18.md), [0004](0004-organize-the-code-in-clean-architecture-layers.md)
