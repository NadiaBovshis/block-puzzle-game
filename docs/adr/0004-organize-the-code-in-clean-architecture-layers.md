---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "n/a (repo foundation)"
ticket: "n/a"
---

# 0004 — Organize the code in Clean Architecture layers

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

ADR [0002](0002-keep-game-rules-in-a-separate-swift-package.md) puts the game rules in their own package but does not say how the app target is organized. The owner asked for Clean Architecture, where source code dependencies point inward, from UI and storage towards the rules.

## Decision drivers

- Sound architecture is the first thing the repo should show
- Each layer should be testable with fakes
- The structure should match the size of a small game

## Considered options

1. **Clean Architecture layers within the two existing modules**: the GameEngine package is the domain; the app has application, presentation and infrastructure folders.
2. **View models that call the engine and storage directly**: fewer types, but no clear place for app logic or storage interfaces.

## Decision outcome

**Chosen:** Clean Architecture layers within the two existing modules.

| Layer | Path | Contains | May depend on |
|---|---|---|---|
| Domain | `Packages/GameEngine` | rules and state | nothing else in the project |
| Application | `App/Application` | use cases, and the protocols they need, such as high score storage | Domain |
| Presentation | `App/Presentation` | SwiftUI views and view models | Application, Domain |
| Infrastructure | `App/Infrastructure` | UserDefaults storage | Application, Domain |
| Composition root | `App/Composition` | the `@main` type, which creates and connects everything | all layers |

A use case is added only when it coordinates something, such as saving a new high score when a game ends. Simple moves go from the view model straight to the engine, with no pass-through type.

## Consequences

**Positive**
- Storage can be replaced without touching use cases or views
- Reviewers can see where each kind of code belongs

**Negative**
- More types and folders than the smallest working design
- Inside the app target the compiler does not enforce the layers; lint rules and review do

**Neutral**
- Layers can become separate packages later if the app grows

## Links

- Brief: [idea-brief.md](../idea-brief.md)
- Architecture map: [architecture-map.md](../architecture-map.md)
- Related ADRs: [0002](0002-keep-game-rules-in-a-separate-swift-package.md), [0003](0003-store-the-high-score-in-userdefaults.md), [0005](0005-use-strict-concurrency-checking-everywhere.md)
