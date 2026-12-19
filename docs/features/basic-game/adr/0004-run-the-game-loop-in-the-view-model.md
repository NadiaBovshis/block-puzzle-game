---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "M"
ticket: "roadmap step 2"
---

# 0004 — Run the game loop in the view model

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

The game loop sleeps until the engine's next event and then reports the elapsed time ([ADR 0002](0002-sleep-until-the-next-game-event.md)). It needs a home in the app. Project ADR 0004 adds a use case only when it coordinates several parts, and here the loop joins just the engine and a clock.

## Decision drivers

- Simple moves go from the view model straight to the engine (project ADR 0004)
- A use case is added only when it coordinates something (project ADR 0004)
- Timed behaviour is tested with an injected clock (project ADR 0005)

## Considered options

1. **In the view model**: `GameViewModel` holds the game, runs the loop and forwards the Player's actions.
2. **In a session type**: a `GameSession` in `App/Application` holds the game and runs the loop, and the view model passes calls on.

## Decision outcome

**Chosen:** In the view model. A session type would mostly pass calls through, which project ADR 0004 warns against. All timing rules are in the engine, so the loop itself stays small.

## Consequences

**Positive**
- The fewest types, and a short path from a button to the engine
- Each call to the engine and the restart of the sleep happen in one place

**Negative**
- The view model has two jobs: holding the screen's state and running the loop
- `App/Application` stays empty in this step, so the layer is not visible to a reviewer yet

**Neutral**
- Saving the high score at game over (roadmap step 6) coordinates the engine and storage, so it will be a use case that the view model calls

## Links

- Spec: [spec.md](../spec.md) US-01, US-05 and US-06
- SAD: [sad.md](../sad.md) §5
- Related ADRs: [0001](0001-put-all-timing-rules-in-the-engine.md), [0002](0002-sleep-until-the-next-game-event.md), project [0004](../../../adr/0004-organize-the-code-in-clean-architecture-layers.md)
