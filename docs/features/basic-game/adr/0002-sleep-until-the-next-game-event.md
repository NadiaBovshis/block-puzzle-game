---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "M"
ticket: "roadmap step 2"
---

# 0002 — Sleep until the next game event

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

The engine has no clock ([ADR 0001](0001-put-all-timing-rules-in-the-engine.md)), so the app must tell it when time has passed. Project ADR 0005 already fixes a cancellable `Task` with an injected `Clock`. What is still open is when that task wakes up.

## Decision drivers

- The board changes ≤ 100 ms after a press (spec §6)
- On an empty board, an untouched piece other than I locks 15.2 s ± 0.3 s after it appears (spec §6)
- Tests of timed behaviour should not wait for real time (project ADR 0005)

## Considered options

1. **Sleep until the next event**: the engine reports how long it is until something is due, and the task sleeps that long.
2. **Wake up 60 times a second**: the task wakes about every 16 ms and reports the time that has passed.

## Decision outcome

**Chosen:** Sleep until the next event. The timing is exact, nothing runs while nothing is due, and a test can jump from one event to the next.

- After every call to the engine, the app cancels the sleeping task and starts a new one with the new waiting time.
- When the game is paused or over, the engine reports no next event and no task runs.
- The time passed to the engine is the difference between two clock readings, never the length of the sleep that was asked for, so late wake-ups do not add up.

## Consequences

**Positive**
- No steady background work, and none at all while paused
- Short tests with a fake clock

**Negative**
- Every button press must cancel and restart the task; forgetting it once would make the game react late
- The engine has one more public property, the time until the next event

**Neutral**
- Moving to a fixed rate later only changes the app, because the engine handles whatever is due

## Links

- Spec: [spec.md](../spec.md) §5 and §6
- SAD: [sad.md](../sad.md) §4
- Related ADRs: [0001](0001-put-all-timing-rules-in-the-engine.md), project [0005](../../../adr/0005-use-strict-concurrency-checking-everywhere.md)
