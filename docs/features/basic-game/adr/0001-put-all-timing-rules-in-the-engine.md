---
status: Accepted
owner: "Nadezhda Bovshis"
reviewers: []
updated_at: "2026-12-19"
feature_size: "M"
ticket: "roadmap step 2"
---

# 0001 — Put all timing rules in the engine

- **Status:** Accepted
- **Date:** 2026-12-19
- **Deciders:** Nadezhda Bovshis

## Context

Spec §5 has many rules about time: a fall step every 0.8 seconds, repeats while left or right is held, soft drop that never locks a piece, buttons held from before a piece appeared, and a pause that keeps the time left. It also fixes the order when several things happen at the same moment. These rules can live in the `GameEngine` package, in the app, or be split between them.

## Decision drivers

- Repeatable, testable rules are the first quality goal (SAD §1)
- The same piece order, moves and timing must give the same board in 100 of 100 runs (spec §6)
- All rule tests must finish in ≤ 10 s (spec §6)
- Everything due is handled in time order, and the Player's moves come before a fall at the same moment (spec §5)
- The engine has no clock (architecture map)

## Considered options

1. **All timing rules in the engine**: the app reports button presses, releases and elapsed time; the engine works out everything that is due.
2. **Button repeat in the app**: the engine keeps the fall clock, pause and game over; the view model repeats held buttons and sends plain moves.
3. **All timing in the app**: the engine only knows move, rotate, fall one row and lock.

## Decision outcome

**Chosen:** All timing rules in the engine. One place then decides the order of events, and almost every acceptance criterion can be tested in the package, without a simulator or real waiting.

- Every call to the engine says how much time has passed since the previous call.
- For a button press or release, the engine first handles everything due **before** that moment, then the button. Anything due **at** that exact moment is left for the next call, so the Player's move always comes first. A call that only reports time also handles what is due at its last moment.
- Pause and game over are part of the game state. While the game is paused or over, the engine ignores moves and elapsed time.

## Consequences

**Positive**
- Event order is defined once and tested once
- An interruption cannot cost time, even if the app reports the elapsed time wrongly
- Splitting the same time into smaller steps gives the same board, which is easy to test, as long as no step ends at the exact moment of a button press or release

**Negative**
- The engine is larger and has to track held buttons
- Changing how button repeat feels means changing the engine package

**Neutral**
- The engine uses Swift's `Duration` for lengths of time, but never reads a clock

## Links

- Spec: [spec.md](../spec.md) §5, AC-04, AC-05, AC-08, AC-09, AC-11, AC-14 to AC-16
- SAD: [sad.md](../sad.md) §4
- Related ADRs: [0002](0002-sleep-until-the-next-game-event.md), project [0002](../../../adr/0002-keep-game-rules-in-a-separate-swift-package.md), project [0005](../../../adr/0005-use-strict-concurrency-checking-everywhere.md)
